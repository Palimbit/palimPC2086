# MiSTer framework: licenses and modifications

`boards/mister/sys` comes from
[Template_MiSTer](https://github.com/MiSTer-devel/Template_MiSTer/tree/5dda37366d02b04b8448da7b322235c1831af811)
at revision `5dda37366d02b04b8448da7b322235c1831af811`. The intake record is
`provenance/mister/FRAMEWORK-PROVENANCE.json` and the upstream license text is
`provenance/mister/FRAMEWORK-LICENSE`, also kept as
`LICENSES/MiSTer-framework-GPL-2.0.txt`. The file-by-file review of 16
November 2026 is `provenance/LICENSE-REVIEW-20261116.json`.

## Files this project modifies

Unlike the other Palimbit cores, the PC2086 does not use the framework
unchanged. The core switches its pixel clock between two frequencies while it
runs, by reprogramming a PLL, and the framework samples several values across
clock domains without synchronizing them and declares those paths false in
its constraints. With a clock that changes at run time that was not
acceptable, so the crossings were rebuilt inside the framework modules. They
cannot be moved out of `sys/`: the registers and the logic that reads them
are internal to those modules.

| File | Change |
| --- | --- |
| `sys_top.v` | The HDMI vertical sync and the frame counter reach the HPS clock through synchronizers; the analog video settings of HPS command 0x41 are committed together; the aspect bounds and the scaler mode cross to the HDMI clocks through `pc2086_mister_cdc_snapshot`; `ascal` receives its mode separately in each clock domain; the low-latency enable and the tuning word of the HDMI PLL adjustment are synchronized to the clocks that use them. About 150 lines. |
| `hps_io.sv` | The video measurements the HPS reads are taken as one snapshot per clock domain and held while a query is read, through `pc2086_mister_cdc_snapshot`; the video snapshot uses that module's output stage (`OUTPUT_STAGE(1)`), which is what lets the crossing meet timing. About 85 lines. |
| `osd.v` | The OSD position, size and enable set from the HPS clock cross to the video clock as one snapshot, published when a command is complete. About 70 lines. |
| `ascal.vhd` | A new input, `mode_i`: the mode as seen from the input clock. Three lines. |
| `f2sdram_safe_terminator.sv` | It follows the words that the DDR3 port takes, not the ones the master offers, and passes nothing on until the first reset after the FPGA is configured is over. Without it a reset can leave the port in the middle of a burst, and the HDMI picture is then stored a few bytes out of place. Not related to the clock crossings. Ten lines. |
| `sys_top.sdc` | The false paths that covered the crossings above are removed, so those paths are analysed. Eleven lines. |

`pc2086_mister_cdc_snapshot`, which those files instantiate, is this
project's own module, in `boards/mister/source`.

The modified files keep their original license notices and authors. Each of
them is GPL (`sys_top.v` GPL-2.0-or-later, `hps_io.sv` GPL-3.0-or-later;
`osd.v` and `sys_top.sdc` have no header of their own and follow the project
license) or, for `ascal.vhd`, carries the TEMLIB permissive notice. The
changes are by rtzor (Palimbit), 2026, and are offered under the same terms
as the file they are in. Each of the first five files says so since 21 November 2026, and
`f2sdram_safe_terminator.sv` since its change in December,
in a comment next to its header: "Modified for the Palimbit PC2086 core by
rtzor, November 2026", one line on what was changed, and a reference to this
document. The comment is added below the original notice, which is not
altered; `osd.v` and `sys_top.sdc`, which have no notice, carry it at the top
(in `osd.v` below its two lines of description).
The notices are comments only: the MiSTer build with them (seed 1) gives the
same fit and a bitstream byte-identical to the one of
`verification/build-20261121.json`, SHA-256 `1addeef4...297cf1`.

SHA-256 of the six files, upstream and here:

| File | Upstream | This repository |
| --- | --- | --- |
| `ascal.vhd` | `9b03f825284635ccb1ccaa1d8d47656e8199357455a4cd89ed92a690a48ecc32` | `3ab1157434d6e90cae305dab19e6f479d7d1b76abaa25334cde06285bf1036c0` |
| `f2sdram_safe_terminator.sv` | `400bcbcfc0b4aae324fe813866a5443d577bf4de9b4ab1454cb068733d170261` | `53538ee81e31b4a015967b9e9dc2ce44fc75567181d87699956525aa6436e350` |
| `hps_io.sv` | `11f2548683f8592458afef8d4824e29b49bee7aaca601812815e69863a481cc3` | `d90a83d90ee5928b1a1250b46fd6efd946065e63722ca20e21dfeff1d1a9bb15` |
| `osd.v` | `e4f29b0c6b600b468fecf1634708b25b977cf2c7ba8fc20e0fc8e759c97722bf` | `20055cfa50986031c31cf926cc22dbbc487f7f22fe3f050cf1b5e34f93bf7508` |
| `sys_top.v` | `1511d1f5a7e53c1446c51dc2cc588000eab7818fdddaacbe8bb8e328f5137bb2` | `1599b70f5caa77bc72c27eea3be056b067b8e71c77c14779248244f90a38d2f6` |
| `sys_top.sdc` | `0a5fa4015b82ad7ce38e56d1ae4aadea6209af59c5dd9eff56a11139cf16ce86` | `ed555d26b0cfc118206081ba9c730814af71a2f739d80cf62f497bfd712ac5a3` |

The upstream hashes are those of the files as they are kept, with the line
endings of this workspace, in the Palimbit cores that use the framework
unchanged. The hashes of this repository include the change notices; before
they were added the five files were `e167080b…`, `07f8d7d2…`, `7ad84e01…`,
`fd952787…` and `545bdc35…`, the values the records under `provenance/` and
the build record of 21 November quote.

Three more files in `sys/` are this project's own and not part of the
framework: `pc2086-framework.qip` (the framework's `sys.qip` without its
line for `sys_top.sdc`, which the project adds itself), `pc2086-sys.tcl`
(the framework's `sys.tcl` reading that file list) and `pll_q21.qip`.

The record `provenance/mister/FRAMEWORK-PROVENANCE.json` of 26 October 2026
says `"modified_original_files": false`. That was true of the intake it
describes and is not true of this tree.

## Explicit grants

- `hps_io.sv`, `ddr_svc.sv` and `scandoubler.v` state GPL-3.0-or-later.
- The ALSA, arcade-video, audio, filter, ADC, SPDIF, top-level, freezer and
  YC modules that carry a header state GPL-2.0-or-later. Their later-version
  option permits a GPLv3 combination; their notices remain unchanged.
- `sd_card.sv` states LGPL-3.0-or-later, despite two later boilerplate lines
  abbreviating the name as GPL. Both license texts are in `LICENSES/`.
- `ascal.vhd` retains TEMLIB's 2018-2020 permissive notice. It is not
  labelled MIT or GPL here.
- Alexey Melnikov (Sorgelig), Till Harbaum, Ludvig Strigeus, Grabulosaure,
  bellwood420, TEMLIB, Ultra-Embedded.com and Mike Simone retain the
  authorship stated in their files.

## Unversioned and project-level GPL

`hq2x.sv`, `video_cleaner.sv`, `video_freak.sv` and `video_mixer.sv` say GPL
and refer to `COPYING`, without a version or a later-version option in their
headers. Other framework files have no license header and rely on the
upstream project, whose root contains the GPL version 2 text.

Whether a file that says only "GPL", or that relies on a version 2 text, may
be combined with GPL-3.0-or-later code is a question this project cannot
settle for its authors. No author has been contacted and no consent is
claimed. It is stated here so that nobody is misled about it.

## Intel/Altera generated files

The generated PLL and reconfiguration files carry the notices the Intel tools
write, including use for Intel/Altera programmable devices and references to
other agreements. Those notices are kept verbatim; the project's license does
not change them, and this review does not establish the right to redistribute
them beyond what those notices say.

## Limits

This document corrects attribution and records the changes. It does not clear
the open questions above, authorize publication, or say anything about
hardware, fit or timing. The BIOS and the other ROMs are the user's files and
are outside this review.
