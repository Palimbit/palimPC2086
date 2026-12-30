# WD diagnostic and original option ROM laboratory

Run `tools/wd_test.py` from this directory or use
`python tests/wd/tools/wd_test.py` from the repository root, after loading the
workspace storage helper. Supply a SiDi directory produced by `tools/prepare.py`:

```powershell
python tests/wd/tools/wd_test.py --prepared <prepared-sidi-project> --output <new-project-build-directory>
```

The default gate runs the real E4 diagnostic on the model, an ECC fault control,
and the original WD option ROM from an authored reset BIOS. All prepared compiler
inputs must match their declared hashes before any compilation. RTL comes from
that prepared project. No historical D: RTL is used. `ORIGIN.json` records the
retained host/fixture recipes and their adaptations.

The E4 oracle checks actual busy/completion state, sense result, absence of
spurious disk traffic, final buffer patterns, diagnostic cancellation/reset and
restart. The negative control changes only the copied model's ECC polynomial
test constant; it must produce sense 32h. The original firmware is not edited.

The native fixture starts the 8086 at its reset vector. Its own short BIOS
initializes interrupts/timer and calls the unmodified WD option ROM. The ROM must
complete E4, discover one drive and install its INT13 handler. The test then asks
the ROM for geometry, reads a sector using DMA3/IRQ5, writes a different sector
and reads it back. A deterministic external sector oracle checks all 512 data
bytes, carry flags, the guest's changed byte, zero parity errors and every
original option-ROM byte. The second drive remains absent.

The external backing oracle implements the production packed 16-bit data/parity
slots and 128-bit cache-fill response. The cache/CPU/motherboard RTL executes
normally at the retained 8 MHz profile. CPU state is never imported. VGA and
AdLib are outside this WD-only fixture; keyboard pins are inactive. An unused
optional MCU reference was omitted rather than added as a dependency.

The 8 KiB WD ROM stays outside Git. The runner resolves the recorded
`western-digital-wd1004a-27x-rom-19880624` asset in the canonical library, requires
its `clean` status, and verifies both its SHA-256 and the scan-evidence SHA-256.
It checks the original file hash again after execution. The ROM's attribution
does not establish that this is the exact factory revision of every PC2086.

`--mode e4` runs only controller diagnostics; `--faults` selects retained model
fault controls. `--mode native` runs the original-ROM fixture. The default
deadline is bounded at 1,300,000,000 service cycles. Logs, executable hashes,
selected RTL hashes, prepared profile and exact commands are saved under the
new output directory. A process exit without the expected semantic PASS fails.

This is an authored BIOS fixture, not original Amstrad ROS POST or HD boot.
It checks the logical sector handshake, not ARM/SD transport, SDRAM electrical
timing, physical media, magnetic ECC fidelity or a real board.

Validation on 16 November 2026: all three default cases PASS against the 143
verified prepared SiDi inputs. E4 normal: 5,901 checks and 188,399 cycles, with
no media traffic. ECC control: sense 32h, 132 checks and 4,605 cycles. The
original-ROM fixture completed at 235,148,013 service cycles with one drive,
1,536 DMA bytes, zero parity errors and all original ROM bytes unchanged.
`validation-20261116.json` retains the input/fixture/executable/log hashes.
