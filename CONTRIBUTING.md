# Contributing to palimPC2086

## Source files

The core has to build from this repository and its submodules alone.
`config/build-inputs.json` lists every compiled file with its hash, and
`tools/prepare.py` and `tools/build.py` work from that list. When you change
RTL, change the file in the repository and update its hash with `tools/update_manifest.py`.
Do not depend on a file that only exists in a build directory.

Components are compiled unchanged. A change to a component belongs in the
repository of that component.

Standard chips come from the components and are instantiated directly, without
wrappers. A part is shared only when it was the same part in the real machines.
What the PC2086 has of its own stays in this repository under a `pc2086_` name:
the real-time clock, the hard disk controller, the keyboard microcontroller,
the parallel port, the system control, the disk change port and the video glue.

The CPU is the component's. The SiDi builds it with `COMPACT_EXECUTION_UNIT=1`
and the MiSTer with the standard unit, as each board's `pc2086_board.svh` sets
in `PC2086_COMPACT_EXECUTION_UNIT`.

Six files of the MiSTer framework are modified. They are listed in
[docs/MISTER-LICENSES.md](docs/MISTER-LICENSES.md); any further change has to be
recorded there.

## Files that are not in the repository

The BIOS, the video ROM, the program of the keyboard microcontroller, option
ROMs and disks belong to each user. Do not add
them to the repository or embed them in a bitstream.

## Tests

Run `tools/check_lint.py` after changing RTL. It has to stay clean.
Say separately what was simulated, what was checked in fit and timing, and what
was tried on a real board, because one does not prove the others.

The SiDi has very little room left. After any change to the RTL, build both
boards again and compare area and timing with the record in `verification/`.
The negative setup slack of `SPI_DO` on the SiDi is a known, accepted exception
that the timing script handles.

## Licenses

The project's own files are GPL-3.0-or-later, copyright rtzor (Palimbit). Files
by other authors keep their license, headers and credits. Do not edit the
notices in `boards/mister/sys`, `rtl/jtopl*.v` or `rtl/t48_core.v`.
