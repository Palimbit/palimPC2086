# palimPC2086

An FPGA recreation of the Amstrad PC2086, the PC-compatible from 1989 with an
8086 at 8 MHz and VGA graphics on the main board. It runs on the SiDi board
and on MiSTer, and is written in SystemVerilog.

**License: [GPL-3.0-or-later](LICENSE).** It is free software, and anything
built from it has to be distributed with its source under the same terms.
Some parts come from other authors and keep their own licenses and credits;
see [License](#license).

Core by rtzor, [palimbit.com](https://palimbit.com). This project is not
affiliated with or endorsed by Amstrad.

## Status

The core starts the original Amstrad BIOS and MS-DOS 3.20 and 3.30 from a
floppy disk or from the hard disk. You can format disks, copy files, keep your
settings and use the VGA modes up to 640x400 with 256 colours. It is still an
experimental first version, so keep a copy of any disk image you care about
before you let the PC write to it.

You supply the BIOS, the ROM of the graphics adapter, the program of the
keyboard and the ROM of the hard disk controller yourself. [First
start](#first-start) says where each file goes.

Both bitstreams build from this repository and pass their timing checks, with
one exception on the SiDi that is explained under [Building](#building).

## What has been tried

The bitstreams of version 0.1.0 were built on 30 December 2026, and
[RELEASE.json](RELEASE.json) gives their SHA-256. They differ from the builds
of 28 December in these things:

- Changing or removing the image of C: restarts the PC.
- After you change a floppy image the drive stays empty for 4 seconds instead
  of 4.5.
- On the MiSTer the HDMI clock is tied to the PLL output that the framework
  reprograms. Before, it could come out at twice the right frequency.
- Port 64h reads 00h, which Windows 2.03 needs to start.
- After a shift the CPU leaves the auxiliary carry flag as the chip does.
- A CRT controller index with a reserved bit set no longer selects a register.

Most of the longer tests below were made with earlier builds.

**0.1.0 on the MiSTer.** This build started from the hard disk, opened Windows
2.03 with the pointer following the mouse, and went back to DOS. `CHKDSK C:`
found no errors, a game ran as far as the start of play, and the
About page showed `Version 0.1.0` and `Build 261230`. The PC restarted by itself
when the image in C: was changed, and when an image was mounted with C: empty it
started from it. A 720 KiB floppy disk was formatted in A:, and `CHKDSK A:`
found no errors. Each check was made once and judged from screenshots.

**Changing disks during a copy, build with 3 seconds.** The image in B: was
changed 12 times in the middle of a copy. DOS gave an error in 11 of them,
although the last three were made with a disk that was already damaged. The
other change went unnoticed: DOS reported the copy as good, but the second half
of the file was on the new disk, whose directory had been overwritten. The
likely reason is that DOS was reading drive A: and did not look at B: while it
was empty. A real PC2086 would presumably do the same, but this has not been
measured on one.

**Earlier builds on the MiSTer, 25 to 27 December.** A floppy disk was
formatted and the PC started from it, and copies were made on the hard disk.
The PC kept its settings in a file and took the date and the time from the
MiSTer. The text modes, mode 13h, panning and the Paradise mode 5Eh, 640x400
in 256 colours, were shown correctly. Reset and Ctrl+Alt+Del worked while the
hard disk was being read, and also while a note of the AdLib was sounding. The
speed of the video memory was compared with a real PC2086 by means of
TOPBENCH.

The disk images were also changed at bad moments. The image of B: was swapped
12 times in the middle of a copy: DOS gave an error every time, and once the
old disk was back in the drive, Retry finished the copy. After the image of C:
was changed, DOS gave errors until the PC was restarted; now the core restarts
it. In another test the
SD card stopped answering. The image of C: was removed while DOS was copying
to it, four times, and each time both Reset and Ctrl+Alt+Del started the PC
from A: afterwards. With the MiSTer program stopped for three seconds, the
BIOS gave one error and the reads after it were good, on A: and on C:. On the
SiDi the card that stops answering has only been simulated, and without the
BIOS.

**On the SiDi.** The author has tried the bitstream of version 0.1.0 on their own
SiDi, and it works well. There is no list of the individual checks, so none is
given here.
Earlier revisions started the original BIOS and MS-DOS in simulation and were
loaded on the board. Mode 5Eh was seen correctly with a build earlier than
this one.

## Version

Version 0.1.0, experimental. [RELEASE.json](RELEASE.json) lists the version
and commit of each Palimbit component the core is built from, and the pinned
revisions of the parts by other authors. The menus show the
build date (the `v` line and the last line of the About page), and the About
page also shows the version number.

## How it was made

This core's own code was written with the help of generative AI, through
coding agents directed by the author. The author decides the design, supplies
the documentation and tests the core on the boards. The third-party components
are the work of their authors.

The tests in this repository and in its components are the evidence that it
works.

## Experimental, no warranty

Treat this as an experimental project for retrocomputing and learning. It is
not ready for production use and is not meant for commercial, industrial or
safety-related designs.

As the GPL says, it comes with no warranty of any kind. If you use it, you do
so at your own risk, and the author accepts no responsibility for the results.

## What it emulates

- 8086 CPU at 8 MHz.
- 640 KiB of RAM with parity. Both boards keep it in SDRAM behind a line
  cache: 8 KiB on the SiDi; 128 KiB on the MiSTer, which also keeps written
  bytes in it.
- The internal graphics adapter of the PC2086 (the Paradise PVGA1A chip):
  VGA with 256 KiB of video memory, on a VGA monitor or, on the SiDi, as 15 kHz RGB.
- Two 720 KiB floppy drives. On MiSTer the Machine page selects the model:
  PC2086/30 (the default: one floppy drive and the 30 MB hard disk with its
  WD1004A controller), PC2086/D (two floppy drives) or PC2086/S (one floppy
  drive).
- Optional hard disk on a Western Digital WD1004A controller, which runs its
  original option ROM.
- Amstrad keyboard, whose 8049 microcontroller runs its original program, and
  Amstrad mouse.
- Real-time clock with CMOS memory, and the PC speaker. The CMOS starts with
  the values that the BIOS loads after a battery change (1 January 1980, 720K
  drives), and a settings file keeps it when the core is loaded again.
- Optional AdLib-compatible sound card. On MiSTer the sound card is AdLib,
  None or a Sound Blaster 2.0 (its DSP needs a firmware image you supply);
  the FM chip is one OPL2 for both. An optional MPU-401 MIDI interface in
  UART mode at 330h, IRQ 3, sends MIDI through the MiSTer UART (MidiLink).
  The default map has no conflict with the machine's own lines (IRQ 2 clock,
  4 serial, 5 hard disk, 6 floppy, 7 printer; DMA 0 refresh, 2 floppy, 3
  hard disk): Sound Blaster 220h, IRQ 7, DMA 1 (fixed); MPU-401 330h, IRQ 3.
  IRQ 7 is free because the printer port interrupts only on an acknowledge
  with its interrupt enabled, and nothing is connected to it.
- Optional sounds of the 3.5-inch floppy drives and of the hard disk, from
  recordings of other drives.
- Optional 2 MB EMS memory board.

The serial and parallel ports answer at their addresses but are not connected
to anything. On the MiSTer the 8087 socket of the main board can hold an
8087 (menu Machine, 8087: No or Yes; No, an empty socket, is the default;
changing it restarts the PC).
It is the `palim8087` component, wired as the service manual's schematic
shows: BUSY to TEST, RQ/GT0 to the 8086's RQ/GT1, INT to the memory gate
array that drives NMI; the core passes it through the NMI mask at port A0h.
It is not a complete 8087. A build of 24 December 2026 was tried briefly on a
MiSTer: with the option on, the BIOS reported the 8087, its control word read
03FFh, and pi, the square root of 2 and 355/113 came out right to six
decimals; with it off, the BIOS reported none. The SiDi has no 8087.

The menu option "Video memory speed" chooses between "Original", which adds
wait states to CPU access to video memory to come close to the speed of the
real machine, and "Fast". [docs/SETUP.md](docs/SETUP.md) describes the menu,
which is the same on both boards, and the video outputs.

The reference for those wait states is the VidMem test of TOPBENCH: 1711 us for
the PC2086 in its `DATABASE.INI`. It is one measurement of one machine, sent by
a user of the VCF forum, without the version of the program. The MiSTer board,
at 8 MHz and "Original", gave 1649 to 1655 us with seven added T states and the
video memory in SDRAM, and 1804 us with nine and the video memory in block RAM,
about 77 us for each T state. The MiSTer build adds eight, and the board gives
1726 to 1728 us. The SiDi board, with seven, gives 1650 us (29 December 2026);
with none it gave 1063 us and with one 1141 us. The number of wait states was
chosen with this same test, so its agreement with the real machine is not an
independent proof of fidelity. In 256
colours there is no measurement of a real PC2086; the MiSTer
build adds half a T state more there. `tools/dos/rate13.asm`, on the board and
against the build with SDRAM and seven T states, gives -2.9 % for blocks from
RAM, -3.3 % for writes, -1.0 % for reads and -0.7 % for a scroll; the build
before it, with the same wait states, gave -4.1, -4.7, -1.2 and -1.5 %. The
simulation gave no more than 1.2 % for the four, so it was wrong for the writes;
the reason is not known. That earlier build was 3.5 % quicker than the real machine in
VidMem.

## What you need to supply

The BIOS, the ROM of the graphics adapter, the program of the keyboard
microcontroller and any disk images belong to their owners and are not in
this repository, nor inside the bitstreams. You load them when the core
starts:

- the 16 KiB system BIOS, the 32 KiB graphics adapter ROM and the 2 KiB
  keyboard microcontroller ROM, as one file,
- optionally the ROM of the hard disk controller, and your disk images,
- on MiSTer, for the Sound Blaster, the 4096-byte firmware image of its DSP.

[docs/SETUP.md](docs/SETUP.md) gives the file names each board expects.

## First start

- SiDi: put `PC2086.ROM` and the other ROM files in the root of the SD card.
  The firmware also mounts `PC2086.HD0` (A:), `PC2086.HD1` (B:),
  `PC2086.HD2` (C:) and `PC2086.HD3` (settings) from the root by itself.
- MiSTer: put the core in `_Computer` and `boot.rom` and the other ROM files
  in `games/PC2086`. Choose the disk images from the menu.
- With a floppy in A:, the PC starts from A:, not from the hard disk.
- A blank hard disk image does not start until it has been prepared with
  `FDISK` and `FORMAT C: /S`.

The file names, and what to check if the PC does not start, are in
[docs/SETUP.md](docs/SETUP.md).

## Components

The core uses eight Palimbit components as Git submodules under `vendor/`:

<!-- component table: tools/component_table.py -->
| Component | What it provides | Version | Commit | Boards | License |
| --- | --- | --- | --- | --- | --- |
| `palim8086` | The 8086 CPU | 0.1.0 | [`afc9178`](https://github.com/Palimbit/palim8086/commit/afc9178a5bd7d0e6b453bccfd64c6071e28b2ca4) | both | GPL-3.0-or-later |
| `palim8087` | The 8087 numeric coprocessor in the optional socket | 0.1.0 | [`77f7bfb`](https://github.com/Palimbit/palim8087/commit/77f7bfb6dd7917fd8ece4e2d34d33ac4489cb193) | MiSTer | GPL-3.0-or-later |
| `palimPCPeripherals` | Interrupt, DMA, timer and floppy controller chips; clock divider; Amstrad keyboard receiver and mouse; the MPU-401 in UART mode (MiSTer only) | 0.1.0 | [`6cfdd3c`](https://github.com/Palimbit/palimPCPeripherals/commit/6cfdd3c5e23a7458c8e527e6a772bb90eeedb6b1) | both | GPL-3.0-or-later |
| `palimPVGA1A` | The graphics chip | 0.1.0 | [`8f95497`](https://github.com/Palimbit/palimPVGA1A/commit/8f95497fb125aaa74dee7224a3f079d6825b56c6) | both | GPL-3.0-or-later |
| `palimEMS` | The EMS memory board | 0.1.0 | [`4c299a7`](https://github.com/Palimbit/palimEMS/commit/4c299a706e89db40f6e3a275a9992d652771229a) | both | GPL-3.0-or-later |
| `palim8049` | The 8049 microcontroller of the keyboard | 0.1.0 | [`64e825c`](https://github.com/Palimbit/palim8049/commit/64e825c0fc1c56d54610f5a04d548cd4ccbca7f2) | both | GPL-3.0-or-later |
| `palimDriveSound` | The drive sounds | 0.1.0 | [`aec9dc4`](https://github.com/Palimbit/palimDriveSound/commit/aec9dc4f02ed7804a20afb3c1e27d2898df11af4) | both | GPL-3.0-or-later |
| `palimSoundBlaster` | The Sound Blaster DSP microcontroller wiring and its image store | 0.1.0 | [`af4c8fe`](https://github.com/Palimbit/palimSoundBlaster/commit/af4c8fecbf0b654da15167659b2f675abcc5afd9) | MiSTer | GPL-3.0-or-later |

Parts by other authors:

| Part | Author | Revision | Boards | License |
| --- | --- | --- | --- | --- |
| JTOPL2 | Jose Tejada Gomez | [`7ac0c81`](https://github.com/jotego/jtopl/commit/7ac0c819ad274e208206f2acccbbde80aa06ed1a) | both | GPL-3.0-or-later |
| JT8051 | Jose Tejada Gomez | [`f64dbe2`](https://github.com/jotego/jtcores/commit/f64dbe2fd4a93df954d74248bf65b4abe8d97a57) | MiSTer | GPL-3.0-or-later |
| RetroDriveSounds, the floppy drive sounds | Andres del Campo | [`88a3fd4`](https://github.com/andresdelcampo/RetroDriveSounds/commit/88a3fd41050bc7c0f8f9c3240f3a97146d786e4a) | both | CC-BY-4.0 |
| IBMulator, the hard disk sound | Marco Bortolin | [`48b5bb7`](https://github.com/barotto/IBMulator/commit/48b5bb7a4733672e6fbc5c8b0e3b945ed5659e27) | both | GPL-3.0-or-later |
| MiSTer framework | Alexey Melnikov (Sorgelig) and the other authors named in each file | [`5dda373`](https://github.com/MiSTer-devel/Template_MiSTer/commit/5dda37366d02b04b8448da7b322235c1831af811) | MiSTer | GPL, [per file](docs/MISTER-LICENSES.md) |
<!-- end of component table -->

Fetch them with:

```sh
git submodule update --init
```

The components are compiled unchanged. On the SiDi the CPU is built with
`COMPACT_EXECUTION_UNIT=1`, the smaller implementation of the execution unit
that `palim8086` provides with the same behaviour, which leaves room for the
machine's options; the MiSTer builds the standard one.

In the release repository the submodules point to the released components;
in the development repository, to their `-dev` repositories.

The real-time clock, the hard disk controller, the keyboard matrix around the
8049, the parallel port, the system control ports, the disk change port and the
video glue are those of the PC2086 and live in this repository.

## Building

Everything that is compiled is listed in `config/build-inputs.json` and comes
from this repository or its submodules. No other file is needed, and no ROM
is read during the build.

You need Python 3.10 or later and Intel Quartus Prime Lite 21.1.

```sh
python tools/prepare.py sidi --output build/sidi
python tools/build.py build/sidi --quartus-bin /path/to/quartus/bin64
python tools/prepare.py mister --output build/mister
python tools/build.py build/mister --quartus-bin /path/to/quartus/bin64
```

The menu shows the date of the build. To repeat an earlier one, add its date to
`tools/build.py`, for example `--date 261230`.

`prepare.py` checks every source against its recorded hash and copies it into
a new directory. `build.py` runs synthesis, fitting and timing analysis there
and, only if timing is accepted, writes the bitstream. Next to it, it writes
`PC2086_README.txt`, the user notes from `dist/README.txt` for that board,
with the build date and the full third-party credits; ship it with the
bitstream. Nothing is written to a board or to an SD card.

`python tools/prepare.py sidi --verify-only` checks the sources without
building.

On the SiDi one timing path is covered by an exception instead of being
closed: the SPI data output towards the microcontroller of the board. The
timing script reports it and accepts the build only if that path stays within
its recorded bound and every other path passes.
[config/boards/sidi/README.md](config/boards/sidi/README.md) explains the
bound.

On the MiSTer the build also checks that the PLL output the core reprograms
to change the pixel clock is the one the fitter placed.

If you want to change the core, read [CONTRIBUTING.md](CONTRIBUTING.md) first.

## Testing

`python tools/check_lint.py` elaborates the RTL of both boards with Verilator
as each one is synthesized, and checks that no module instance leaves an
input unconnected. The core's own RTL is clean under `-Wall`; the waivers
that remain are written with their reason, in `tools/lint.vlt` or next to the
line they apply to. Code by other authors and the components are not linted
here. `verification/lint-20261121.json` is the record.

`python sim/sidi/test_gate.py` tests the check of the SiDi SPI exception.

`python tools/test_mister_sound.py --output build/<new> --verilator <dir>`
runs the MiSTer sound cards in the expansion slot
(`sim/mister/pc2086_mister_sound_tb.sv`): the port decode of the AdLib, the
Sound Blaster and the MPU-401, the DSP image loader and store, and the DSP
microcontroller running a small test program written by the tool (not the
DSP firmware) through the reset answer, one DMA byte, the DAC and the
interrupt; the MPU-401's UART mode and a MIDI byte at 31,250 baud. It needs
no ROM.

`python tools/test_slow_card.py --output build/<new> --verilator <dir>`
runs
the disk module of each board with a card that takes 1.15 s to give a sector,
and takes C: out during a read and during a write while the host stops for one
second, as the MiSTer menu does. The request has to wait for its sector or for
the change of its image, and the images of the other drives have to stay in. A
transfer that breaks the protocol fails its request, and a restart of the PC or
a mounted image clears the fault. On the SiDi, 48 more cases move a sector after
the disk controller has given it up, or after its image has changed: no other
request may take it. The same benches have to fail on copies that give the
request up after a second, never clear the fault, or take a sector that was not
asked for. It needs no ROM.

`python tools/test_port_sweep.py --output build/<new> --verilator <dir>` runs a
small program on the whole machine that reads the 1,024 I/O ports and writes to
those without a device, byte by byte and then with words at even and odd ports,
also where the two bytes belong to different devices. It has to end, and no port
may raise the fault of the core. Then a forced error of the bus has to raise it, and a reset has to clear
it. The value that a real machine gives when a program reads port 64h is not
documented or measured: this core gives 00h, because Windows 2.03 waits there
until bit 1 is clear. It is a functional simulation, without the BIOS.

`python tools/test_hd_restart.py --board sidi|mister --output build/<new>
--verilator <dir>`
changes the image of C: on the whole machine while a small program does
nothing, reads or writes. Each image put in, changed or taken out has to give
one start and no more, and no sector written before it may reach the new image.
Floppy images, an image of another size with no disk in, and any image with
the hard disk not fitted have to give none; an image put in during Reset adds
none. `--control all` also runs six copies with a fault, which have to fail. It
needs no ROM.

`python tools/test_reset_in_flight.py --output build/<new> --verilator <dir>`
joins the disk module of each board with the real floppy and disk controllers
and the arbiter of the core. It resets the PC, or the controller alone, at 192
moments of a sector being read or written on A: and C:, and also lets the card
answer after the time limit of the controller. Both drives have to work
afterwards, and every sector of the images has to hold its data. A copy that
forgets the pending request at the reset has to fail. On this machine the disk
controller refuses a new command while the card still owes it a sector, so the
first try after such a reset may fail and the next one works. It is a
functional simulation, without the BIOS.

`python tools/test_reset_stop.py --output build/<new> --verilator <dir>`
runs the CPU of each board through a small program and stops it at 1,200
consecutive clocks (held, as in a menu Reset, with the ROM loader at work),
in warm and cold resets, and when a ROM file arrives. The 8288 has to stay in
step with the CPU, every write that reaches memory has to be one the CPU made, and the program has to
start again from FFFF0h. The same bench has to fail on a copy whose CPU is
stopped by `run_enable` before its reset. It needs no ROM.

`python tools/test_dma_verify.py --output build/<new> --verilator <dir>`
runs
floppy sector reads through the 8237A, the DMA byte bridge and the floppy
controller, in write mode and in verify mode (42h, INT 13h function 04h, which
the MS-DOS FORMAT command uses). A verify has to take every byte from the
controller, end normally and write nothing to memory. The same bench has to
fail on a copy of the bridge that ends a verify without the device cycle.
The bench then runs the sequence of FORMAT: a track formatted with the
sector IDs read from memory, its nine sectors verified with EOT = 0 in the
command, as MS-DOS 3.20 does, and the same sectors written and read back.

`python tools/test_sdram_reset.py --output build/<new> --verilator <dir>`
compares the SDRAM engine with a copy whose address outputs are gated by the
reset, cycle by cycle, with resets in every state. Six copies that lose the
reset gate of one command each have to be told apart.

`python tools/test_ndp_socket.py --output build/<new> --verilator <dir>`
runs the 8086 and the 8087 socket of the MiSTer build. On a zero-wait-state
memory a short program stores 8087 results to even and odd addresses, loads
an operand the 8087 reads itself, waits with FWAIT and reads a result back
with the CPU; with the socket empty memory stays untouched and there is no
8087 bus cycle. Then the two run on the machine's CPU bus interface
(`pc2086_cpu_bus`) and DMA adapter, wired as in `pc2086_native`, with a
memory that answers after 6, 20 or 45 service clocks, DMA requests on
RQ/GT0 and a timer interrupt: after I/O, a string move, a LOOP of OUT
instructions to the CRTC and an 8087 probe, FNINIT and FNSTCW without WAIT
must store the control word to an odd address, and an empty socket must
leave it unchanged. DMA may take the bus only on the grant of the 8086, also
when a request meets the 8087 on the bus, and
`sim/mister/pc2086_dma_rqgt_tb.sv` resets the DMA adapter and the 8086 at
every distance from a request. The SDRAM controller and the cache are not
included.
A last bench (`sim/mister/pc2086_mister_option_restart_tb.sv`) checks that
a change of the 8087 option restarts the PC with the new value, and that
the board reset does not.

`python sim/video/run.py --verilator-root <dir> --output build/<new>` runs
CPU memory cycles through the video glue and the PVGA1A, claimed and not
claimed by the chip.

`python tools/test_full_rate.py --output build/<new> --verilator <dir>` runs
the whole machine of each board in 640 x 400 with 256 colours and in mode 13h
while the CPU works, and checks every dot. It also runs the video memory cache
of the SiDi with random traffic. It needs NASM, and takes about 20 minutes.

`python sim/wd/run_e4.py --verilator-root <dir> --output build/<new>` runs
the hard disk controller on its own: its E4 diagnostic, the absent drive 1
the control byte of the command block, the seek indication for the drive
sounds and the parking of the heads, with five negative controls.

`python tools/test_settings.py --board sidi --output build/settings
--verilator /path/to/verilator`, and the same with `--board mister`, runs the
whole machine with the settings file of the clock chip, on a small test ROM of
this repository (`sim/settings/settings_guest.asm`; it needs NASM). The CPU
has to find the settings of the file at its first instruction, a change has to
reach the file once, Reset must keep it, and the core has to find it when it
starts again; blank, damaged and foreign files must leave the factory
settings. The clock chip runs faster than real. `--control NAME` breaks one
line of the RTL in a copy, and the bench then has to fail for that reason
(`--control list` names them). `--bios` does the same with your own ROM file
and the clock at its real speed: the BIOS has to take the time from the file,
keep its settings and notice a wrong checksum of its own.

None of these needs a ROM, `--bios` apart. The components carry their own
tests in their repositories.

`sim/` also keeps the benches of the earlier tree: CPU, memory, floppy, the
keyboard and the board interfaces of both boards. Several need the original
ROMs. The scripts that ran them were not brought to this layout, so they are
not run for this revision; [sim/README.md](sim/README.md) lists what is run.

## What is and is not covered

- The SiDi fit uses nearly all of the FPGA and meets timing by a small
  margin that depends on the placement seed. Small changes can make it stop
  fitting or stop meeting timing;
  [verification/build-20261230.json](verification/build-20261230.json)
  has the current figures: 21,855 of 22,320 logic elements with the compact
  execution unit, seed 3.
- On the MiSTer the handshake crossings between the native video PLL, the
  service PLL and the framework clocks are bounded by the length of their
  wire (`set_net_delay`), not by a clock relationship: this Quartus adds the
  unrelated insertion delays of the two PLLs, about 7 ns, to any
  `set_max_delay` between them.
  [verification/mister-cdc-constraints-20261121.json](verification/mister-cdc-constraints-20261121.json)
  explains why that is safe for these crossings and records the seeds tried.
- The floppy controller transfers at 250 kbit/s, the rate of a 720 KiB disk,
  whatever data rate a program selects at port 3F7.
- Some video modes do not work well, as seen in simulation. Mode 0Fh (640x350,
  monochrome) and the text modes of 132 columns, 54h to 57h, give a black
  picture. Modes 58h and 59h (800x600) are drawn whole but at 44 Hz instead of
  56 Hz, and a monitor may refuse them.
- Passing timing analysis is not the same as being tested on a board.
- The core is not cycle-exact with a real PC2086, and it has not been compared
  with one on a bench.
- The MiSTer build modifies six files of the MiSTer framework; see
  [docs/MISTER-LICENSES.md](docs/MISTER-LICENSES.md).

## License

Copyright (c) 2026 rtzor (Palimbit) for the project's own work.

palimPC2086 is released under the
[GNU General Public License, version 3 or later](LICENSE)
(GPL-3.0-or-later).

Parts written by other people, and files under another license, keep their
licenses:

| Part | Author and source | License |
| --- | --- | --- |
| AdLib sound chip core (`rtl/jtopl*.v`) | Jose Tejada Gomez, [jtopl](https://github.com/jotego/jtopl) | GPL-3.0-or-later |
| 8051 microcontroller core of the Sound Blaster DSP (`rtl/jt8051`) | Jose Tejada Gomez, [jtcores](https://github.com/jotego/jtcores) | GPL-3.0-or-later |
| 3.5-inch floppy drive recordings (in `palimDriveSound`) | Andrés del Campo, [RetroDriveSounds](https://github.com/andresdelcampo/RetroDriveSounds) | CC-BY-4.0 |
| Hard disk recording (in `palimDriveSound`) | Marco Bortolin, [IBMulator](https://github.com/barotto/IBMulator) | GPL-3.0-or-later |
| MiSTer framework (`boards/mister/sys`) | Alexey Melnikov (Sorgelig) and the other authors named in each file, [Template_MiSTer](https://github.com/MiSTer-devel/Template_MiSTer) | GPL, per file; see below |
| T48 microcontroller core (`rtl/t48_core.v`, in the tree but not built) | Arnim Laeuger, [t48](https://github.com/devsaurus/t48) | BSD-style notice; packages treated as GPL-2.0-or-later (see NOTICE.md) |
| CPU test vectors (`sim/cpu/pc2086_cpu_vectors.py`, simulation only) | Palimbit, adapted from the verification tools of `palim8086` | GPL-2.0-or-later, used under the later-version option |

The MiSTer framework is the standard one that every MiSTer core includes. Its
files carry different notices: some say GPL-3.0-or-later, some
GPL-2.0-or-later, one LGPL-3.0-or-later, and some only refer to the GPL
version 2 text of the project. [docs/MISTER-LICENSES.md](docs/MISTER-LICENSES.md)
lists them, together with the PLL and other blocks generated by the Intel
tools, and the six framework files this core modifies.

[NOTICE.md](NOTICE.md) and [docs/LICENSING.md](docs/LICENSING.md) have the
details. If you distribute a bitstream, you have to offer the source it was
built from under these terms and keep the credits.

## Project history

The core was developed privately from November 2026 in the repository
`palimPC2086-dev`, whose history keeps the earlier revisions, their work logs
and tools. This tree is the cleaned-up source prepared in November 2026.
Until then several modules shared with the PC1512 and PC1640 cores still
carried the names of those machines; they are `pc2086_` now, or come from the
components. Records under `provenance/`, `LICENSES/` and `sim/` written
before 20 November 2026 describe earlier revisions and use the names, the
file layout and the placeholder license of that time.

The repository `palimPC2086` receives the versions that are released.
