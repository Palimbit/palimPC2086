# palimPC2086 0.1.0

This is the first version of palimPC2086, and it is experimental. It recreates the Amstrad PC2086 of 1989 on SiDi and MiSTer boards.

## What it has

- 8086 at 8 MHz, 640 KiB of RAM with parity.
- The Paradise PVGA1A VGA with 256 KiB, up to 640x400 with 256 colours.
- One or two 720 KiB floppy drives. On the MiSTer the menu chooses the model: PC2086/30, /D or /S.
- Optional 30 MB hard disk with its WD1004A controller.
- Keyboard, mouse, clock and speaker. The settings and the clock are kept in a file.
- Optional AdLib, 2 MB of EMS and the sounds of the drives.
- Only on the MiSTer: optional 8087, Sound Blaster 2.0 and MPU-401 in UART mode.

## What you need

The core comes without ROMs. You supply the BIOS, the ROM of the graphics adapter and the program of the keyboard. To use a hard disk you also need the ROM of its controller, and for the Sound Blaster the image of its DSP. [SETUP.md](SETUP.md) gives the names, the sizes and where each file goes. The package has a blank hard disk image and a blank settings file.

## Known limits

### Disks

Do not change a floppy disk while a copy is running. DOS may not notice and go on writing to the new disk, as would presumably happen on a real PC2086. In a test with a build that kept the drive empty for 3 seconds, it happened in one change of 12. Once the PC has finished, you can change the disk and then wait about 5 seconds, because the drive stays empty for 4. If DOS gives an error in the middle of a copy, put the old disk back, wait again and answer Retry. If you answer Abort with the new disk in the drive, DOS can damage it.

Changing or removing the image of C: restarts the PC. Do it at the DOS prompt. If the SD card stops for more than about two seconds, DOS may show a disk error. Choose Retry: the core keeps working and does not need to be loaded again. On the SiDi this has only been simulated.

Comparing files between the two floppy drives with `FC /B` is slow. A file of 44 KB takes about 2 minutes on the MiSTer, nearly the same with `Disk timing` at `Original` (116 s) and at `Fast` (110 s). Most of that is a wait of the BIOS, half a second at each change of drive, which a real PC2086 has too. With `Disk timing` at `Fast` you hear the motor of the floppy drive, but not the steps of the head.

### Video modes

Some video modes do not work well, as seen in simulation. Mode 0Fh (640x350, monochrome) and the text modes of 132 columns, 54h to 57h, give a black picture. Modes 58h and 59h (800x600) are drawn whole but at 44 Hz instead of 56 Hz, and a monitor may refuse them. The Paradise mode 5Eh, 640x400 in 256 colours, has been seen correctly on MiSTer and on SiDi, on the latter with a build earlier than this one.

On a 15 kHz display the SiDi shows only 80x25 text and 320x200 with 256 colours. The MiSTer always gives VGA at 31 kHz. How fast a real PC2086 works in the 256-colour modes is not known, so the speed of the core there is an estimate.

After a change of video mode the sync signals of the VGA output stop for a few milliseconds, and a monitor may go black for a moment. This comes from reading the source; it has not been seen on a board. The interrupt of the vertical retrace is not there.

One detail matters only to people who write programs for the Paradise chip. With chain-4 addressing on, the video memory at B0000h and B8000h reads FFh and ignores writes. At A0000h, where the 256-colour modes have it, it works.

### Ports, keyboard and memory

The serial and parallel ports answer but are not connected to anything, so you cannot use a modem, a printer or a serial mouse. The key lock is not there either: the keyboard is always unlocked.

A restart that keeps the power on does not clear the page registers of the EMS board. It is not known what the boards of the time did.

The core is not cycle-exact, and the 8087 is not complete. Some small details follow what programs expect, because no document has been found that describes them. Both boards pass the timing checks of their build, which is not the same as a test on the board: the [README](../README.md) says what has been tried.

## Bitstreams

Builds of 30 December 2026. SHA-256:

- SiDi: `ce13977ec873488a7d5cf5d36c0f4cff5f0906571a0255484f41fdb9be26c7df`
- MiSTer: `e49965cd6587e462ae0a7ba4683598ee1f8ff427be4459a1053641af1f3de435`

License: GPL-3.0-or-later; the parts by other authors keep theirs, listed in [NOTICE.md](../NOTICE.md). It is not affiliated with Amstrad.
