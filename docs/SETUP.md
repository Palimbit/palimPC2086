# External files and first boot

This repository supplies source, not an original Amstrad BIOS, graphics
adapter ROM, keyboard microcontroller program, hard disk option ROM or disk,
nor a binary that contains them. Obtain those files separately under their
own terms.

## Where the files go

**SiDi.** Put these files in the root of the SD card. The firmware loads
them when the core starts:

- `PC2086.ROM`: system BIOS, graphics adapter ROM and keyboard program,
  51,200 bytes
- `PC2086.R03`: hard disk controller ROM, 8 KiB

The firmware tries each ROM name in the current folder first and then in the
root, so an old copy in another folder can be the one it loads. It also
mounts these disk images by itself, from the root only:

- `PC2086.HD0`: A:
- `PC2086.HD1`: B:
- `PC2086.HD2`: the hard disk, C:
- `PC2086.HD3`: the settings file

**MiSTer.** Put `PC2086.rbf` in `_Computer` and these files in
`games/PC2086`:

- `boot.rom`: system BIOS, graphics adapter ROM and keyboard program, 51,200
  bytes
- `boot1.rom`: hard disk controller ROM, 8 KiB
- `boot2.rom`, optional: Sound Blaster DSP image, 4 KiB

Choose the disk images from the core menu each time the core starts. If there
is a `boot.vhd` in that folder, MiSTer mounts it in A: by itself and the PC
starts from it. Rename it to start from C:.

## What to expect at the first start

- With a floppy in A:, the PC starts from A:. To start from the hard disk,
  take the floppy image out of A: (Backspace on its menu line) and choose
  Reset.
- A blank hard disk image does not start. The BIOS asks for a system disk
  until the image has been prepared with `FDISK` and `FORMAT C: /S` (see
  below).
- With the controller fitted and no hard disk image, the BIOS can show
  `1701`. The PC still starts from A:.
- Without the controller ROM, the MiSTer build starts as if it had no hard
  disk. The SiDi build with HD controller On does not start until the ROM is
  loaded; set HD controller to Off to start without it.

## If the PC does not start from C:

1. Check that A: is empty.
2. Check the controller: set Drives / HD controller to On (SiDi) or choose
   the PC2086/30 model (MiSTer), with its ROM loaded. The ROM file is 8,192
   bytes.
3. Check the image: 32,747,520 bytes. The core does not mount any other
   size.
4. Check that the image holds a system. Start DOS from a floppy and type
   `DIR C:`.
5. Choose Reset after each change.

The core shows no message on the screen when it rejects a hard disk
controller ROM or a disk image; only the LED of the board signals it.

## The ROM file

One file of 51,200 bytes, in this order:

1. the 16,384-byte system BIOS, as a linear image, not separate odd and even
   chip dumps,
2. the 32,768-byte ROM of the internal graphics adapter,
3. the 2,048-byte program of the 8049 keyboard microcontroller.

The ROM of the WD1004A hard disk controller, 8,192 bytes, is a separate file.

## SiDi

The core is `PC2086.RBF` and its machine directory is `PC2086`.

- `PC2086.ROM`: the ROM file described above. The firmware loads it when the
  core starts.
- `PC2086.R03`: the hard disk controller ROM, loaded in the same way, or chosen
  from Drives, "HD controller ROM".

Where the firmware looks for these files, and whether it remembers a file
chosen from the menu, depends on the firmware version installed on the board.

Drives A and B take raw 720 KiB images. A hard disk needs three things: the
controller enabled in the menu, its option ROM, and a raw image with the
extension `HDF`, `HD2` or `IMG`. Check the write protection settings before a write
you intend, and use a disposable image for partition and format tests.

Putting in, changing or taking out the image of C: restarts the PC, because the
BIOS only looks for the hard disk at start. Do it at the DOS prompt: a write
that has not finished is lost. The settings, the floppy images and the menu
options stay. Nothing restarts when the hard disk is not fitted (HD controller
Off on the SiDi, or a model without it on MiSTer), or when a file of another
size is chosen with no disk in. A file of another size chosen in place of a
disk takes the disk out, so the PC restarts without it.

The monitor output follows `scandoubler_disable` in `mist.ini`: 0 gives
VGA, 1 gives 15 kHz RGB. The menu has no option for it.

The stock firmware of the board is used unchanged.

## MiSTer

The core is `_Computer/PC2086.rbf` and the ROM file is
`games/PC2086/boot.rom`, the same 51,200-byte file as on the SiDi. The
default model, the PC2086/30, came with the hard disk and its controller
fitted, and the core loads the controller's 8,192-byte ROM when it starts: copy that
ROM (for example `WD2086.ROM`) as `games/PC2086/boot1.rom`. "HD controller
ROM" on the Drives page loads another one in its place. If `boot1.rom` is
missing, the machine starts without the controller ROM about 0.7 s after
the system ROM, and the BIOS finds no hard disk. The floppy images and the
hard disk image are chosen from the core menu. The Sound Blaster DSP
firmware, a 4096-byte image of the DSP 2.02 (or 2.01, with "SB DSP
version") that you supply, is `games/PC2086/boot2.rom`, loaded when the
core starts, or "Load DSP firmware" on the Audio page. Without a valid
image the DSP never answers.

## Blank hard disk images

`dist/blank-disks` holds empty hard disk images, zipped, one raw image in
each:

- `PC2086_blank_30MB.zip`: `PC2086_blank_30MB.hdf`, 32,747,520 bytes, 615
  cylinders, 4 heads, 26 sectors per track.

Every byte is zero, so they hold no software and nobody else's copyright,
and they are published with the core. This is the only size the core mounts,
on both boards. The build copies them next to the bitstream, and
`tools/make_blank_disks.py --check` verifies that each holds one image of
the right size, all zeros, and that the zip is the one the script makes. It also
checks the zip with the menu settings for the SiDi, described below.

1. Unzip the image. On the SiDi, name it `PC2086.HD2` and the firmware
   mounts it when the core starts (where it looks depends on the firmware,
   as for the ROM files), or choose it with Hard disk C:. On MiSTer, choose
   it with Hard disk C:.
2. On the SiDi turn Drives / HD controller on; on MiSTer choose the
   PC2086/30 model, the default. Provide the controller's ROM (see above).
3. Set Drives / Protect C to Off. With On, the default, nothing can be
   written to the image.
4. Start DOS from a floppy in A:, run `FDISK` to create the primary DOS
   partition, restart from the floppy and run `FORMAT C: /S`. The hard disk
   then starts DOS by itself.

## Settings file

The clock chip of the real machine keeps the date, the time and the settings
of the PC with batteries. The core keeps them in a file of 512 bytes, Machine /
Settings file (image slot 3). `dist/blank-disks/PC2086_blank_settings.zip` holds
a blank one, `PC2086.nvr`, all zeros.

- SiDi: name it `PC2086.HD3` and the firmware mounts it when the core starts, as
  it does with the hard disk image, or choose it from the menu.
- MiSTer: choose it once from the menu; MiSTer mounts the same file each time
  the core starts. A file `games/PC2086/boot3.vhd` is mounted without choosing it.

The PC restarts when a file is mounted, and its processor waits until the file
has been read. A blank file, one of another size, one of another machine or a
damaged one (it has a check byte) is not used: the PC starts with the factory
settings, and a file of 512 bytes is then written with the first change.
Without a file everything works as before and nothing is kept when the core is
loaded again. Reset never loses the settings.

The core writes the file one to two seconds after the PC last changed a setting,
the date or the time, so wait two seconds before loading another core.
The BIOS writes the date and the time to bytes 14-19 of the chip every 14
seconds, and their checksum to byte 21; that alone is not written to the card.
It goes with the next change.
The BIOS also looks for drive B at each start and writes the result to bytes 22
and 23, so expect one write to the card for each start of the PC.
The first time that the board gives after loading the core sets the clock, with
or without a file, and the later ones are ignored: a date or a time set in DOS
stays until the core is loaded again. A MiSTer gives the time when it loads the
core. A SiDi gives it only with a USB clock that its firmware supports; without
one the clock goes on from the time in the file, which does not know how long
the core was not running. The century is always 20, in byte 20 of the chip.
The three Amstrad cores use the same format, `rtl/storage/palim_battery_rtc.sv`
of `palimPCPeripherals`, each with its own place in the file.

The options of the menu are not in that file. On the SiDi, Save settings keeps
them in `PC2086.CFG`, in the root of the card.
`dist/blank-disks/PC2086_SiDi_menu_settings.zip` holds one with the default options,
the same as starting without the file. Copy it to the root of the card only if
there is no `PC2086.CFG` yet: it would replace the options you have saved. On
MiSTer the options go to `config/PC2086.CFG`, and this zip is not used.

## Menu

Both boards have the same menu and keep each option in the same status bit,
except the sound cards of the Audio page, which only MiSTer has, and the
drives: on the MiSTer the model sets them (Machine, Model, bits 41:40)
instead of the HD controller option, and the floppy entries name their
720K drive type.

| Model (MiSTer) | Code | Floppy drives | Hard disk |
| --- | --- | --- | --- |
| PC2086/30 (default) | 0 | A: 720K | 30 MB, WD1004A controller |
| PC2086/D | 1 | A: and B: 720K | - |
| PC2086/S | 2 | A: 720K | - |

The service manual names the three models PC2086 S/D/30 and gives 720K
floppy drives and a 30 MB hard disk option (p. 2); its parts list has the
front inlays PC 2086/S, /D and /30 and a frame for a floppy drive and one
for the hard disk (pp. 5-6). An external 5.25-inch or 3.5-inch drive
connector is listed (p. 2) but not modelled.
Without drive B the floppy controller has nothing on unit 1: its TRACK 00
line never becomes active, so a RECALIBRATE of B: fails after 77 steps (ST0
71h) and SENSE DRIVE STATUS shows TRACK 0 clear (simulated, not yet tried
with the BIOS). The SiDi keeps drive B fitted.

| Page | Option | Values | Bit |
| --- | --- | --- | --- |
| Main | Floppy A: / B: (MiSTer: Floppy A 720K / B 720K) | IMG | - |
| | Hard disk C: | HDF, HD2, IMG | -, restarts the PC |
| Machine | Model (MiSTer) | PC2086/30, PC2086/D, PC2086/S | 41:40 |
| | Load BIOS | file | - |
| | Video memory speed | Original, Fast | 2 |
| | EMS 2 MB | Off, On | 5 |
| | Settings file | NVR, on SiDi also HD3 (image slot 3) | -, restarts the PC |
| | 8087 (MiSTer) | No, Yes | 7, restarts the PC |
| Drives | HD controller (SiDi) | Off, On | 12 |
| | Protect A / B / C | On, Off | 1 / 16 / 14 |
| | Disk timing | Original, Fast | 6 |
| | HD controller ROM | file | - |
| Audio | AdLib (SiDi) | On, Off | 3 |
| | Speaker | On, Off | 19 |
| | Sound card (MiSTer) | AdLib, None, Sound Blaster | 33:32 |
| | SB port (MiSTer) | 220h, 240h | 34 |
| | SB IRQ (MiSTer) | 7, 5, 3 | 36:35 |
| | SB DSP version (MiSTer) | 2.02, 2.01 | 39 |
| | Load DSP firmware (MiSTer) | ROM or BIN file | - |
| | MPU-401 330h (MiSTer) | Off, On | 38 |
| | Drive sounds | Off, On | 4 |
| | Floppy volume | Normal, High, Low, Off | 9:8 |
| | HD volume | Normal, High, Low, Off | 11:10 |
| About | credits and build date | | |

On the MiSTer, Hard disk C:, Protect C, HD controller ROM and HD volume
are hidden for models without the hard disk (menu mask bit 1), and Floppy
B and Protect B for models without drive B (menu mask bit 2). The MiSTer does not use bit 3: its Sound card AdLib (code 0)
is the default, so a setting saved before keeps the AdLib on.

The MiSTer sound cards: AdLib is the OPL2 at 388h-389h. Sound Blaster 2.0 is
its DSP at port+6/A/C/E and the same OPL2 at port+8/9 and 388h-389h, 8-bit
DMA on channel 1; the C/MS chips are not fitted. The MPU-401 is in UART mode
at 330h-331h, IRQ 3; while it is On the MiSTer UART carries MIDI (MidiLink)
instead of the serial port, which on MiSTer answers at its address but is not
connected. The machine's own lines are IRQ 2 real-time clock, 4 serial port,
5 hard disk controller, 6 floppy controller, 7 parallel port, and DMA 0
refresh, 2 floppy, 3 hard disk. IRQ 7 is the SB default: the parallel port
interrupts only on a printer's acknowledge, and nothing is connected to it.
The default map, Sound Blaster 220h, IRQ 7, DMA 1 and MPU-401 330h, IRQ 3,
has no conflict. SB IRQ 5 shares the line with the hard disk controller, and
SB IRQ 3 with the MPU-401; avoid those pairs. The SB DMA channel is fixed at 1, as channel 3
is the hard disk controller's. The volumes are stored in menu order; the two bits of each are
swapped for the sound player, which takes 0 normal, 1 low, 2 high, 3 off.
Disk timing Fast is for the floppy controller; the hard disk controller has
no mechanical waits, so it is the same in both settings.

The About page shows the credits, the license, the third-party components in
the build and the build date (and, in the release repository, the version
number). The text is in `rtl/pc2086_about.vh` for both boards; each board
names the third-party modules compiled in its own build. The MiSTer About
page, like every MiSTer menu page, holds at most 15 rows: on a page whose
only selectable entry is Back, a longer page puts Back below the 16-row OSD
and the MiSTer menu hangs. `tools/prepare.py` checks the rows of every page
(`tools/menu_rows.py`) and stops the build if one is longer.
`PC2086_README.txt`, which the build writes next to the bitstream, has the
full credits and licenses, the models and the port and interrupt settings.

Reset is bit 0. "Video memory speed" Original adds wait states to CPU access
to video memory, close to the speed of the real machine; Fast leaves them out.
The machine options take effect while the machine is reset. 8087 Yes puts
an 8087 in the main board socket (MiSTer only); No, the default, leaves the
socket empty; the service manual marks the 8087 (IC119) as an option.
Changing 8087 restarts the PC at once with the new setting; the other
machine options wait for a reset. The BIOS looks
for the HD controller at start, so reset after switching it.

## Video output

The PC2086 drives a VGA monitor at 31.5 kHz. The VGA raster is generated at
its dot clock: 28.3203 MHz (720 dots per line) or 25.1736 MHz (640), on the
MiSTer from an integer PLL (50 MHz / 8 * 145 = 906.25 MHz, divided by 32 or
36, 46 ppm below the nominal 28.3216 and 25.1748 MHz), on the SiDi 28.35 and
25.2 MHz (27 MHz * 21/20 and * 14/15). The 15 kHz TV raster takes one pixel
every second clock of the same clock. Every pixel lasts the same time.

The menu has no video output option; status bits 21:20 are reserved. The
15 kHz raster exists only for the BIOS 80x25 text mode and the 320x200
256-colour mode; other modes are black in it.

- MiSTer: the analog output is always the 31 kHz raster, and HDMI shows it
  through the framework's scaler. `forced_scandoubler` in `MiSTer.ini` leaves
  a 31 kHz raster unchanged. The 15 kHz raster is not used: the scaler would
  receive it on HDMI too.
- SiDi: the analog output follows `scandoubler_disable` in `mist.ini`: 0 the
  31 kHz raster, 1 the 15 kHz raster.

## Before relying on it

Check on your board the ROM load, the POST, a DOS boot, reading and writing
files, changing images, the menu and the sound. Simulation, synthesis, timing
analysis and behaviour on a board are separate things, and only synthesis and
timing analysis were done for this revision.
