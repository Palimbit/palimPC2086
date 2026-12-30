# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
"""Run WD E4/ECC and original-option-ROM INT13 on prepared PC2086 RTL.

Adapted from the retained PC2086 WD laboratory. No historical D: RTL, firmware
patches, CPU state import, original ROS shortcut or hardware access is used.
"""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import time

ROOT = Path(__file__).resolve().parents[3]
TEST = ROOT / 'tests/wd'
FAULTS = {
    'rom': ('control_store[ri]=0;', "control_store[ri]=(ri==170)?64'h1:64'h0;", 49),
    'ram': ('control_ram[control_write_address]<=control_write_data;', "control_ram[control_write_address]<=control_write_data&8'hfe;", 48),
    'command': ('command[control_write_address[2:0]]<=control_write_data;', "command[control_write_address[2:0]]<=state==RAM_WRITE?(control_write_data&8'hfe):control_write_data;", 48),
    'register': ('sector<=~pattern(test_phase);', "sector<=(~pattern(test_phase))&8'hfe;", 48),
    'buffer': ('buffer[offset]<=buffer_data;', "buffer[offset]<=buffer_data&8'hfe;", 48),
    'ecc': ("?56'h140a0445000101:56'h0", "?56'h140a0445000103:56'h0", 50),
}


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--prepared', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--mode', choices=('all', 'e4', 'native'), default='all')
    parser.add_argument('--faults', default='none,ecc', help='E4 faults; none,ecc is the normal/negative gate')
    parser.add_argument('--cycles', type=int, default=1300000000)
    parser.add_argument('--library', type=Path, default=Path('library'))
    args = parser.parse_args()
    out, prepared = args.output.resolve(), args.prepared.resolve()
    if out.exists() or not out.is_relative_to((ROOT / 'build').resolve()):
        parser.error('output must be NEW under the configured project G: build')
    pin_path = prepared / 'prepared.json'
    pins = json.loads(pin_path.read_text())
    config = json.loads((ROOT / 'config/build-inputs.json').read_text())
    declared = {item['destination']: item['compiled_sha256'] for item in config['boards'][pins['board']]['inputs']}
    assert pins['matches_declared_inputs'] and pins['compiler_inputs'] == declared, 'Prepared configuration is stale'
    for name, digest in pins['compiler_inputs'].items():
        assert sha(prepared / name) == digest, 'Changed prepared input: ' + name
    out.mkdir(parents=True)
    (out / 'input-prepared.json').write_bytes(pin_path.read_bytes())
    faults = args.faults.split(',')
    assert faults and all(f == 'none' or f in FAULTS for f in faults)
    rom_path = rom = scan = None
    library = args.library.resolve()
    if args.mode in ('all', 'native'):
        shared = library / 'western-digital/_shared'
        manifest = json.loads((shared / 'manifest.json').read_text())
        rom = next(row for row in manifest['assets'] if row['id'] == 'western-digital-wd1004a-27x-rom-19880624')
        rom_path = shared / rom['path']
        assert rom['security'] == 'clean' and sha(rom_path) == rom['sha256']
        scan = next(row for row in manifest['assets'] if row['id'] == rom['security_scan_evidence'])
        assert sha(shared / scan['path']) == scan['sha256'], 'Changed clean-scan evidence'
    if 'PALIM_VERILATOR_HOME' not in os.environ:
        raise SystemExit('Set PALIM_VERILATOR_HOME to the Verilator installation (the directory with bin/ and share/)')
    vlhome = Path(os.environ['PALIM_VERILATOR_HOME'])
    toolbin = Path(os.environ.get('PALIM_TOOLCHAIN_BIN', 'C:/msys64/ucrt64/bin'))
    vl = vlhome / ('bin/verilator_bin.exe' if os.name == 'nt' else 'bin/verilator')
    make = os.environ.get('PALIM_MAKE', str(toolbin / ('mingw32-make.exe' if os.name == 'nt' else 'make')))
    env = dict(os.environ)
    env['PATH'] = os.pathsep.join([str(toolbin), str(toolbin.parent.parent / 'usr/bin'), env.get('PATH', '')])
    env['VERILATOR_ROOT'] = (vlhome / 'share/verilator').as_posix()
    flags = '-std=c++20 -O3 -DVL_TIME_CONTEXT' + (' -D_GLIBCXX_USE_CXX11_ABI=0' if os.name == 'nt' else '')
    result = {'schema': 'pc2086-wd-prepared-regression-v1', 'passed': False,
              'prepared_sha256': sha(pin_path), 'prepared_board': pins['board'],
              'profile': pins['profile'], 'all_prepared_inputs_verified': len(declared),
              'runner_sha256': sha(Path(__file__)),
              'fixture_sha256': {path.name: sha(path) for path in TEST.glob('*') if path.is_file()},
              'ROM_asset_id': rom['id'] if rom else None, 'ROM_sha256': rom['sha256'] if rom else None,
              'ROM_clean_scan_sha256': scan['sha256'] if scan else None,
              'ROM_patched': False, 'CPU_state_load': False, 'original_ROS_executed': False,
              'HD_boot_validated': False, 'physical_tested': False,
              'scope': 'E4 model diagnostics and original WD option ROM/INT13 from an authored reset BIOS. Native CPU/8237 DMA3/8259 IRQ5/parity and sector handshake. Not original ROS POST, ARM/SD transport or SDRAM pins.',
              'tests': {}}

    def save():
        (out / 'result.json').write_text(json.dumps(result, indent=2) + '\n')

    def execute(folder, name, command, timeout=1200):
        start = time.monotonic()
        with (folder / (name + '.log')).open('wb') as stream:
            process = subprocess.run(list(map(str, command)), cwd=folder, env=env,
                                     stdout=stream, stderr=subprocess.STDOUT, timeout=timeout)
        step = {'name': name, 'exit_code': process.returncode, 'seconds': round(time.monotonic() - start, 3),
                'log_sha256': sha(folder / (name + '.log')), 'command': list(map(str, command))}
        print(folder.name, name, process.returncode, flush=True)
        return step

    qsf = (prepared / 'pc2086.qsf').read_text()
    names = re.findall(r'set_global_assignment -name (?:SYSTEMVERILOG|VERILOG)_FILE\s+"?([^"\r\n]+?)"?\s*$', qsf, re.M)
    names = [name for name in names if name.startswith('source/') and not name.startswith(('source/boards/', 'source/platform/'))]
    assert names and all(name in declared for name in names)
    modes = [('e4-' + fault, False, fault) for fault in faults] if args.mode in ('all', 'e4') else []
    if args.mode in ('all', 'native'):
        modes.append(('native-original-ROM', True, 'none'))
    for label, native, fault in modes:
        folder = out / label
        folder.mkdir()
        selected = names if native else ['source/rtl/pc2086_wd1004a.sv']
        rtl = []
        for name in selected:
            dst = folder / name
            dst.parent.mkdir(parents=True, exist_ok=True)
            dst.write_bytes((prepared / name).read_bytes())
            rtl.append(dst)
        expected = 0
        if fault != 'none':
            old, new, expected = FAULTS[fault]
            path = folder / 'source/rtl/pc2086_wd1004a.sv'
            code = path.read_text()
            assert code.count(old) == 1, 'Fault preimage changed'
            path.write_bytes(code.replace(old, new).encode())
        fixture = folder / ('wd_native_cpu_test.cpp' if native else 'wd_e4_test.cpp')
        fixture.write_bytes((TEST / fixture.name).read_bytes())
        top = 'pc2086_wd_cpu_tb' if native else 'pc2086_wd1004a'
        if native:
            tb = folder / 'pc2086_wd_cpu_tb.sv'
            tb.write_bytes((TEST / tb.name).read_bytes())
            rtl.append(tb)
        model = {'passed': False, 'fault': fault, 'expected_sense': expected,
                 'RTL_sha256': {str(path.relative_to(folder)): sha(path) for path in rtl}, 'steps': []}
        result['tests'][label] = model
        save()
        command = [vl, '--cc', '--exe', '--assert', '-Wno-fatal', '--top-module', top,
                   '--Mdir', 'obj', '-O3', '--output-split', '15000', '--output-split-cfuncs', '100',
                   '-CFLAGS', flags]
        command += ['-GHD_ENABLED=1', '-GDUMMY_PORTS=1'] if native else ['-GHOST_TIMEOUT=4096']
        command += [*rtl, fixture]
        step = execute(folder, 'verilate', command)
        model['steps'].append(step)
        save()
        assert step['exit_code'] == 0, (label, 'verilate; inspect log')
        (folder / 'obj/nopch.mk').write_text('%.o: %.cpp\n\t$(CXX) $(OPT_FAST) $(CXXFLAGS) $(CPPFLAGS) -c -o $@ $<\n')
        step = execute(folder, 'compile', [make, '-C', 'obj', '-f', 'V' + top + '.mk',
                       '-f', 'nopch.mk', 'VM_DEFAULT_RULES=0', '-j2', 'OPT_FAST=-O3', 'OPT_SLOW=-O3'])
        model['steps'].append(step)
        save()
        assert step['exit_code'] == 0, (label, 'compile; inspect log')
        exe = folder / 'obj' / ('V' + top + ('.exe' if os.name == 'nt' else ''))
        command = [exe, rom_path, str(args.cycles)] if native else [exe, str(expected)]
        step = execute(folder, 'run', command, timeout=7200)
        model['steps'].append(step)
        model['executable_sha256'] = sha(exe)
        save()
        assert step['exit_code'] == 0, (label, 'run; inspect log')
        log = (folder / 'run.log').read_text()
        needle = 'PASS original WD ROM INT13 read/write/readback' if native else f'PASS E4 diagnostic expected_sense={expected} '
        assert needle in log, (label, 'missing semantic PASS')
        model['passed'] = True
        model['observation'] = log.splitlines()[-1]
        save()
        print(model['observation'], flush=True)
    if rom:
        assert sha(rom_path) == rom['sha256'], 'Original ROM file changed'
    result['passed'] = True
    result['optionROM_initialization_accepted'] = args.mode in ('all', 'native')
    save()
    print('PASS', out / 'result.json', flush=True)


if __name__ == '__main__':
    main()
