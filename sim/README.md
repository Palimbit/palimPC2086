# Benches of the earlier tree

These are the benches and the validation records of the tree as it was on 16
November 2026: CPU (`cpu/`), hard disk controller (`wd/`), SiDi board, memory,
floppy and video (`sidi/`) and MiSTer board (`mister/`).

The scripts that staged the sources and ran them belonged to that tree and
were not brought to this layout. Module names in the bench sources were
updated mechanically to the current ones; apart from those below, the
benches have not been compiled or run since, and some refer to internals of
the floppy controller and the graphics chip that have since been replaced by
the shared components. The `validation-20261116.json` files and the
`ORIGIN.json` files are dated records and are kept as written, with the names
and paths of that tree.

Several benches need the original ROMs and a DOS disk, which are not in this
repository.

Run for this revision:

- `python sim/sidi/test_gate.py`: the check of the SiDi SPI exception.
- `python sim/wd/run_e4.py --verilator-root <dir> --output build/<new>`:
  the hard disk controller on its own (`wd/wd_e4_test.cpp`): its E4
  diagnostic, the absent drive 1, the control byte of the command block and
  the seek indication for the drive sounds, with four negative controls. It
  needs no ROM.
- `python sim/rtc/run.py --verilator-root <dir> --output build/<new>`: the
  real-time clock through the I/O devices: register A, the time base with each
  divider code, and a read of the address port. It needs no ROM.
- `python sim/video/run.py --verilator-root <dir> --output build/<new>`:
  CPU memory cycles through the video endpoint and the PVGA1A, claimed and
  not claimed by the chip. It needs no ROM.
- `python tools/test_full_rate.py --output build/<new> --verilator <dir>`:
  graphics at one byte per dot (`pc2086_full_rate_tb.sv`, with the program
  `pc2086_full_rate.asm`) on the whole machine of each board, and the video
  memory cache (`video/pc2086_video_cache_tb.sv`), with two controls that have
  to fail. It needs NASM and no ROM.
- `python tools/test_mister_sound.py --output build/<new> --verilator <dir>`:
  the MiSTer sound cards (`mister/pc2086_mister_sound_tb.sv`) and the MiSTer
  file loader (`mister/pc2086_mister_files_tb.sv`). It needs no ROM.
- `python tools/test_ndp_socket.py --output build/<new> --verilator <dir>`:
  the 8086 and the 8087 socket of the MiSTer build on a zero-wait memory
  (`mister/pc2086_ndp_socket_tb.sv`) and on the machine's CPU bus interface
  with slow memory, DMA requests and a timer interrupt
  (`mister/pc2086_ndp_bridge_tb.sv`), and the DMA adapter through resets
  (`mister/pc2086_dma_rqgt_tb.sv`). It needs no ROM.

- `python tools/test_settings.py --board sidi|mister --output build/<new>
  --verilator <dir>`: the whole machine with the settings file of the clock
  chip (`settings/`), with negative controls (`--control`). It needs no ROM.

- `python tools/test_hd_restart.py --board sidi|mister --output build/<new>
  --verilator <dir>`: the image of the hard disk put in, changed and taken out
  on the whole machine (`hd_restart/`), with negative controls (`--control
  all`). It needs no ROM.

`verification/` records the runs.
