PC2086 core for @BOARD@
Build @BUILD_DATE@

Amstrad PC2086 FPGA core. Core by rtzor, palimbit.com.


WHAT IT IS

An FPGA recreation of the Amstrad PC2086, the 8086 PC-compatible from 1989
with built-in VGA graphics, written in SystemVerilog: an 8086 CPU at 8 MHz,
640 KiB of RAM with parity, the internal Paradise PVGA1A graphics adapter
with 256 KiB of video memory, two 720 KiB floppy drives, an optional hard
disk on a Western Digital WD1004A controller, Amstrad keyboard and mouse,
real-time clock, PC speaker, an optional AdLib-compatible sound card, an
optional 2 MB EMS board and optional drive sounds. This project is not
affiliated with or endorsed by Amstrad.
[MiSTer] On MiSTer the sound card can also be a Sound Blaster 2.0 sharing the
[MiSTer] one OPL2, and an MPU-401 in UART mode sends MIDI to MidiLink. An
[MiSTer] 8087 can be fitted in the main board socket.

The third-party components are the work of their authors.

Treat this as an experimental project for retrocomputing and learning. It is
not ready for production use and is not meant for commercial, industrial or
safety-related designs. As the GPL says, it comes with no warranty of any
kind. If you use it, you do so at your own risk, and the author accepts no
responsibility for the results.


FILES YOU SUPPLY

The BIOS, the ROM of the graphics adapter, the program of the keyboard
microcontroller and any disk images belong to their owners. They are not in
this core and not inside the bitstream; obtain them yourself under their own
terms. The blank hard disk images described below are the only disk images
that come with the core.

- One ROM file of 51,200 bytes, in this order: the 16,384-byte system BIOS
  as a linear image (not separate odd and even chip dumps), the 32,768-byte
  ROM of the graphics adapter and the 2,048-byte program of the 8049
  keyboard microcontroller.
[SiDi] - Optional: the 8,192-byte ROM of the WD1004A hard disk controller,
[SiDi]   named PC2086.R03 or loaded from Drives, HD controller ROM.
[MiSTer] - The 8,192-byte ROM of the WD1004A hard disk controller, for the
[MiSTer]   PC2086/30, the default model, which came with it fitted.
- Floppy images: raw 720 KiB images for A: and B:.
- Optional: a raw hard disk image (HDF or HD2).

[SiDi] On the SiDi the core is PC2086.RBF and its directory is PC2086. Name
[SiDi] the ROM file PC2086.ROM, or load it from the menu.
[MiSTer] On MiSTer the core goes in _Computer. Put the ROM file in
[MiSTer] games/PC2086/boot.rom, or load it from the menu. Copy the hard disk
[MiSTer] controller ROM (for example WD2086.ROM) as games/PC2086/boot1.rom:
[MiSTer] it is loaded when the core starts, and Drives, HD controller ROM
[MiSTer] loads another one in its place. Without boot1.rom the machine starts
[MiSTer] without it after a short wait and finds no hard disk. The Sound Blaster
[MiSTer] needs the 4096-byte firmware image of its DSP (version 2.02, or 2.01
[MiSTer] with SB DSP version), which you supply: games/PC2086/boot2.rom, or
[MiSTer] Audio, Load DSP firmware. It is not included.

A hard disk needs three things: the HD controller enabled in the menu (on
MiSTer the PC2086/30 model), its ROM, and a mounted image. Check the write
protection before a write you intend, and use a disposable image for
partition and format tests.


FIRST START

[SiDi] Put the ROM files in the root of the SD card. The firmware loads them
[SiDi] when the core starts:
[SiDi] - PC2086.ROM: system BIOS, graphics adapter ROM and keyboard program,
[SiDi]   51,200 bytes
[SiDi] - PC2086.R03: hard disk controller ROM, 8 KiB
[SiDi] It also mounts these images by itself, from the root only: PC2086.HD0
[SiDi] (A:), PC2086.HD1 (B:), PC2086.HD2 (C:) and PC2086.HD3 (settings).
[MiSTer] Put the core in _Computer and these files in games/PC2086:
[MiSTer] - boot.rom: system BIOS, graphics adapter ROM and keyboard program,
[MiSTer]   51,200 bytes
[MiSTer] - boot1.rom: hard disk controller ROM, 8 KiB
[MiSTer] - boot2.rom, optional: Sound Blaster DSP image, 4 KiB
[MiSTer] Choose the disk images from the menu each time the core starts. If
[MiSTer] there is a boot.vhd in that folder, MiSTer mounts it in A: by itself
[MiSTer] and the PC starts from it. Rename it to start from C:.

- With a floppy in A:, the PC starts from A:. To start from the hard disk,
  take the image out of A: (Backspace on its menu line) and choose Reset.
- A blank hard disk image does not start until it has been prepared (see
  below): the BIOS asks for a system disk.
- With the controller fitted and no hard disk image, the BIOS can show 1701.
  The PC still starts from A:.
[SiDi] - With HD controller On, the PC does not start until the controller ROM
[SiDi]   is loaded.
[MiSTer] - Without the controller ROM the PC starts as if it had no hard disk.

If the PC does not start from C:, check that A: is empty, that the
controller is enabled and its ROM (8,192 bytes) loaded, that the image is
32,747,520 bytes, and that it holds a system (start from a floppy and type
DIR C:). Choose Reset after each change. The core shows no message when it
rejects a ROM or an image; only the LED of the board signals it.


BLANK HARD DISK IMAGES

These come with the core, in the folder blank-disks of the package and in
dist/blank-disks of the source.
Each zip holds one raw hard disk image whose bytes are all zero, so it
contains no software:

- PC2086_blank_30MB.zip: PC2086_blank_30MB.hdf, 32,747,520 bytes,
  615 cylinders, 4 heads, 26 sectors per track.

Unzip it and mount the .hdf file as Hard disk C:.
[SiDi] Named PC2086.HD2, it is mounted by the firmware when the core starts.
[SiDi] Turn Drives / HD controller on and provide its ROM.
[MiSTer] Use the PC2086/30 model, the default, and provide the controller's
[MiSTer] ROM.
Set Drives / Protect C to Off: with On, the default, nothing can be
written to it. Start DOS from a floppy in A:, run FDISK to create the
primary DOS partition, restart from the floppy and run FORMAT C: /S. The
hard disk then starts DOS by itself.


SETTINGS FILE

The PC keeps the date, the time and its settings in a file of 512 bytes, as
the real one did with batteries. PC2086_blank_settings.zip, which comes with
the core, holds a blank one: PC2086.nvr.
[SiDi] Name it PC2086.HD3 and it is mounted by the firmware when the core
[SiDi] starts, or choose it with Machine / Settings file.
[MiSTer] Choose it once with Machine / Settings file; MiSTer mounts it again
[MiSTer] each time the core starts.
Mounting it restarts the PC. Without a file, or with a blank or damaged one,
the PC starts with the factory settings. A change is written to the file one
to two seconds later: wait two seconds before loading another core.
[MiSTer] The clock starts with the date and the time of the MiSTer, not with
[MiSTer] those in the file.
[SiDi]
[SiDi] The options of the menu are another matter: Save settings keeps them in
[SiDi] PC2086.CFG, in the root of the card. PC2086_SiDi_menu_settings.zip holds
[SiDi] one with the default options. Copy it to the root of the card only if
[SiDi] there is no PC2086.CFG yet: it would replace the options you have saved.
[SiDi] With a USB clock that the firmware supports, the clock starts with its
[SiDi] date and time. Without one it goes on from the time in the file, not
[SiDi] from the real time.


MENU

[SiDi] - Main: Floppy A:, Floppy B:, Hard disk C:, Reset. Floppy images are
[SiDi]   raw 720 KiB images (IMG); hard disk images are raw (HDF, HD2 or IMG).
[SiDi]   Changing or removing the image of C: restarts the PC.
[MiSTer] - Main: Floppy A 720K, Floppy B 720K, Hard disk C:, Reset. Floppy
[MiSTer]   images are raw 720 KiB images (IMG); hard disk images are raw (HDF,
[MiSTer]   HD2 or IMG). Floppy B is shown only for the PC2086/D, and Hard
[MiSTer]   disk C: only for the PC2086/30. Changing or removing its image
[MiSTer]   restarts the PC.
[MiSTer] - Machine: Model, the drives fitted: PC2086/30 (default; one 720K
[MiSTer]   floppy drive and the 30 MB hard disk with its WD1004A controller),
[MiSTer]   PC2086/D (two 720K floppy drives) or PC2086/S (one 720K floppy
[MiSTer]   drive). Reset after changing it: the BIOS looks for the drives at
[MiSTer]   start.
- Machine: Load BIOS, Video memory speed (Original adds wait states close
  to the real machine, Fast leaves them out), EMS 2 MB, Settings file.
  Video memory speed and EMS 2 MB take effect at the next reset.
[MiSTer] - Machine, 8087: No (default, the socket is empty) or Yes, an 8087
[MiSTer]   in the main board socket. Changing it restarts the PC. The
[MiSTer]   8087 is not complete: see README.md of the source.
- Drives: HD controller (SiDi only; on MiSTer the model sets it),
  Protect A, Protect B, Protect C, Disk timing, HD controller ROM.
  After switching the HD controller, reset: the BIOS looks for it at
  start. Disk timing Original keeps the timing of the
  floppy drives; Fast leaves out their mechanical waits: the floppy
  controller seeks at once and passes each byte without waiting 32
  microseconds for the disk. Delays the BIOS makes in software stay, and
  with drive sounds on the floppy seeks are silent in Fast. The hard disk
  controller has no mechanical waits, so Disk timing does not change it.
- Video output has no menu option. The PC2086 is a VGA machine.
[SiDi] The analog output follows scandoubler_disable in mist.ini: 0 gives
[SiDi] VGA 31 kHz, 1 the 15 kHz TV raster, which shows the BIOS 80x25 text
[SiDi] mode and the 320x200 256-colour mode; other modes stay black in it.
[MiSTer] The analog output is always VGA 31 kHz, so forced_scandoubler in
[MiSTer] MiSTer.ini changes nothing. HDMI shows it through the scaler.
[SiDi] - Audio: AdLib, Speaker, Drive sounds (3.5-inch floppy drives and
[SiDi]   hard disk), Floppy volume and HD volume (Normal, High, Low, Off).
[MiSTer] - Audio: Speaker; Sound card (AdLib, None, Sound Blaster 2.0); SB
[MiSTer]   port (220h, 240h); SB IRQ (7, 5, 3; DMA is channel 1); SB DSP
[MiSTer]   version; Load DSP firmware; MPU-401 330h (UART mode, IRQ 3; while
[MiSTer]   On the MiSTer UART carries MIDI); Drive sounds (3.5-inch floppy
[MiSTer]   drives and hard disk), Floppy volume and HD volume (Normal, High,
[MiSTer]   Low, Off). IRQ 5 is also the hard disk controller's, and IRQ 3 the
[MiSTer]   MPU-401's.
- About: credits, license and build date, and the version number in
  builds from the release repository.


LICENSE

Copyright (c) 2026 rtzor (Palimbit).

This core is free software, released under the GNU General Public License,
version 3 or later (GPL-3.0-or-later): https://www.gnu.org/licenses/gpl-3.0
If you distribute this bitstream, you have to offer its source under the same
terms and keep these credits. The source of this version, with its
components, is in PC2086_0.1.0_source.zip, next to this package, and in
https://github.com/Palimbit/palimPC2086, tag v0.1.0.


PALIMBIT COMPONENTS

By rtzor (Palimbit), GPL-3.0-or-later:
- palim8086 0.1.0
[MiSTer] - palim8087 0.1.0
- palimPCPeripherals 0.1.0
- palimPVGA1A 0.1.0
- palimEMS 0.1.0
- palim8049 0.1.0
- palimDriveSound 0.1.0
[MiSTer] - palimSoundBlaster 0.1.0


THIRD-PARTY COMPONENTS

JTOPL2, the AdLib sound chip core
  By Jose Tejada Gomez (Jotego), https://github.com/jotego/jtopl
  License: GNU GPL version 3 or later (GPL-3.0-or-later).

[MiSTer] JT8051, the 8051 core of the Sound Blaster DSP
[MiSTer]   By Jose Tejada Gomez (Jotego), https://github.com/jotego/jtcores
[MiSTer]   (revision f64dbe2). License: GNU GPL version 3 or later.
[MiSTer]   The DSP firmware is not included.
[MiSTer]
[MiSTer] MPU-401 in UART mode
[MiSTer]   palim_mpu401_uart of palimPCPeripherals, by rtzor (Palimbit),
[MiSTer]   GPL-3.0-or-later.
[MiSTer]
Floppy drive sounds
  Derived from "RetroDriveSounds" by Andres del Campo,
  https://github.com/andresdelcampo/RetroDriveSounds (revision 88a3fd4).
  License: Creative Commons Attribution 4.0 International (CC BY 4.0),
  https://creativecommons.org/licenses/by/4.0/
  This core uses the 3.5-inch set: recordings of an Alps DF354H148F, a
  1.44 MB drive, not the 720 KB drive of the PC2086.
  The recordings were modified: cropped, filtered, resampled to 12 kHz and
  quantized. The author does not endorse this core.

Hard disk sound
  Derived from the generic drive_seek.wav of IBMulator by Marco Bortolin,
  https://github.com/barotto/IBMulator (revision 48b5bb7).
  License: GNU GPL version 3 or later (GPL-3.0-or-later).
  The recording was modified: trimmed, filtered, resampled and quantized.

[MiSTer] MiSTer framework
[MiSTer]   Template_MiSTer by Alexey Melnikov (Sorgelig) and contributors,
[MiSTer]   https://github.com/MiSTer-devel/Template_MiSTer
[MiSTer]   License: GNU GPL, version 2 or 3 as each file states; one file is
[MiSTer]   LGPL-3.0-or-later and one carries a permissive notice. Each file
[MiSTer]   keeps its own notice in the source. Six framework files are
[MiSTer]   modified in this core and say so.
