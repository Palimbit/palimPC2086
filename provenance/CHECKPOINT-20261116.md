# PC2086 owner checkpoint — 16 November 2026

The owner requested a safe stop before a host RAM upgrade. No build, simulator,
assembler, SD/ARM/flash writer or hardware test remains running for this task.
Both GitHub repositories remain private; publication is not authorized.

## Completed

- Recovered the last qualified SiDi/MiSTer sources. The old D:/pc2086-fpga tree
  had no Git commits; it is unchanged and its source backup is retained.
- Separate development and curated candidate histories, with pinned shared
  components and explicit PC2086 source-view hashes. Fresh recursive clone,
  independent source comparison and negative source/receipt controls pass.
- CPU update: 5,332 programs per variant, READY 0/1, equal observations and
  half-edge timings; independent MOV oracle and negative control pass.
- Integrated RAM/parity/NMI/DMA/refresh/FDC, original WD ROM/E4/INT13, AdLib,
  VGA/TV, storage transport, SDRAM-pin and video-clock tests pass.
- Both cold original ROM boots reach DOS, 640 KiB and A>, reading 159 sectors
  without writing. MiSTer milestones and five captured outputs match r13.
- SiDi seed 7: 22,207/22,320 LE, 8,300 registers, 66/66 M9K; setup +0.087 ns,
  hold +0.147 ns. The bounded SPI gate passes; SAM7S worst-case setup does not.

## Still open

MiSTer fits in the device but global setup fails. No RBF was assembled.

| Seed | Worst setup | Result |
| --- | --- | --- |
| 1 | -0.053 ns | HDMI scaler counter |
| 2 | -0.408 ns | Framework video CDC/HDMI first stage |
| 3 | -0.411 ns | Framework video telemetry CDC |
| 4 | -0.348 ns | Global setup, see routed reports |

C5 PLL placement and 30 CDC net-delay groups pass in all four corners. The
global setup gate is stricter and still fails. Preserve every constraint;
do not treat the net-delay checks as a waiver for global timing.

The next engineering step is to inspect the routed paths and fitter effort
before another trial. The 8 ns framework max-delay includes clock skew; seeds
2/3 show about -6.9 ns skew and 1.24–1.27 ns data, with no logic levels.
Consider a controlled STANDARD FIT experiment or a documented physical fix;
do not change CPU frequency, ROMs, functionality or weaken timing limits.

Source license findings (PVGA/unmarked files, T48 scope, MiSTer GPL scope and
Intel terms), physical-board validation and original ROS plus HD boot remain
open. The WD ROM test uses an authored reset BIOS; the original cold DOS tests
leave HD unmounted. TOPBENCH was not remeasured in this session.

## Resume locations

- Development: `palim-repositories/development/palimPC2086-dev`, branch
  `reconstruction/qualified-components-20261116`.
- Candidate: `palim-repositories/publication/palimPC2086`, branch `main`.
- Main SiDi fit: `builds/palimPC2086/build/sidi-fit-20261116-seed7-r1`.
- Latest MiSTer experiment: workspace
  `palim-repositories/experiments/pc2086-mister-seed4-20261116`, with matching
  staged project under `builds/pc2086-mister-seed4-20261116/build/mister-fit-seed4-r1`.
- Task evidence and recovery notes:
  `tmp/pc2086-reconstruction-20261116-r1`.

Read the shared registry, the canonical G: PC2086 record and this checkpoint.
Use the workspace G: storage helper, then verify source preparation before
resuming. Keep all failed fits and private inputs; use fresh output for a new
trial. Existing source, completed tests and routed databases need not be lost.
