# PC2086 SiDi host fixtures

The MIT cold fixture is adapted from the final 10 November 2026 cold fixture.
It models ARM SPI transfers and SDRAM commands. It does not run ARM firmware
or model a physical PLL or PHY. External ROM and DOS diagnostic inputs are
verified against their clean canonical manifest records before execution.
No private ROM, disk or original pixel data is tracked here.

The POST glyph oracle computes the union of two runtime-loaded font rows and
rejects an even-row-only oracle. It does not depend on the private RC1 capture.
The original fixture and its earlier result remain preserved outside this repo.

The video/AdLib fixture retains the authored raster-menu-r4 diagnostic, with
its expected menu updated to the already qualified short-ID/About descriptor.
It uses an authored system BIOS, not the original system POST. Original video
and keyboard ROMs remain external. See config/boards/sidi/README.md for commands.

The memory fixture selects the authored RAM, parity/NMI, floppy DMA,
PIT1/DMA0 refresh and backing-error tests from `sim/system_test.cpp`.
It executes reset vectors and machine code through the CPU, with the SiDi
UART/LPT dummy setting and HD/AdLib compiled but inactive. Its packed
data/parity and quad-read RAM backend is a functional bus model; it does not validate the SDRAM PHY.
The curated selection omits original-BIOS and MCU-reference functions and
unneeded internal video tracing. Both RAM models reflect the current packed
16-bit data/parity slots and 16-byte fills. The earlier flat-memory fixture
failed these configuration/oracle checks and is retained in its test output.

The FDC fixture separately uses the real SiDi SPI and SDRAM command path,
read/write/readback through 8237/765, final status bytes, and a private
in-memory media overlay. The FDC diagnostic runs with the PIT1/DMA0 refresher
off and on.
The authored MDA display remains active and VGA periods are checked. VRAM
cache hits need not generate external SDRAM scan requests; this test makes
no claim that each scanout accesses SDRAM. Video modes have a separate test.
The source originals remain preserved in the private development history;
no production RTL is taken from that directory at test time.

Run each case with `python -B tools/sidi_memory.py system|fdc --output <new
build folder> --verilator-root <Verilator UCRT64> --make <UCRT64 make>
--toolchain-bin <UCRT64 bin> --posix-bin <MSYS usr/bin>`. The FDC case also
requires `--library <canonical library>`. The wrapper verifies clean external
keyboard/media assets and confirms their hashes after the in-memory write.

The final r4 controls require an actual erroneous response handshake before
accepting the backing-error fault. The FDC oracle explicitly checks read LBA0,
write LBA1 and readback LBA1 and compares against an immutable original first
sector. Earlier passing r3 results remain preserved; r4 closes these two
oracle-sensitivity limits. See memory/ORIGIN.json and validation-20261116.json.
