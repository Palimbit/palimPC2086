# SiDi PC2086 timing exception

## Accepted exception: MISO setup against the SAM7S

The owner authorized this bounded regression gate on 16 November 2026. It does
not establish worst-case SAM7S timing closure. The RTL, ARM firmware, transfer
speed and serial edges remain unchanged.

The complete frozen PC2086 fit measured 5.908 ns at slow 85 degrees C: 2.747 ns
of clock insertion plus 3.161 ns from register to pin. The other corners measured
5.333 ns at slow 0 degrees C and 3.345 ns at fast 0 degrees C. These are PC2086
measurements. The regression ceiling is 6.010 ns, calculated as
`ceil((5.908 + 0.100) * 100) / 100`. IOE placement, direct SCK, falling-edge launch
and capture, and hold of at least 0 ns are mandatory. All corners and all other
timing paths remain strict.

[Microchip 6175M](https://ww1.microchip.com/downloads/en/DeviceDoc/doc6175.pdf),
section 37.10.1, figure 37-5 and table 37-22, pages 576-577, requires 36.916667 ns
of setup at MCK 48 MHz and hold of 0 ns. Its master-mode note states that MISO
captures on the same edge that launches MOSI. The pinned MiST firmware source
`f70b6094` configures CSR2/3 with CPOL 1, NCPHA 0 and divisor 2; `spi_fast` selects
divisor 2 for CSR1. No installed firmware was read or changed.

The informational FPGA budget of 4.130 ns includes an assumed 0.600 ns of PCB
flight and 0.020 ns of uncertainty. Neither allowance is a board measurement.
The policy JSON retains the exact firmware source link and these assumptions.

The SDC uses output max 0 and `set_max_delay 6.010`, including source clock
insertion. The inherited CS qualifier max of 83.333 becomes 45.816333 when the
external max of 37.516667 is removed, preserving its effective required time.
Hold, MOSI and CS inputs, CDC, clock groups and all other constraints retain
their existing contracts. No false path is introduced.

The constructor verifies the policy, prepared source hashes, all timing checks,
three corners, IOE placement, direct falling-edge SCK and the bound before
assembling an RBF. A no-IOE control changes only `FAST_OUTPUT_REGISTER ON` to
`OFF` in its staged QSF. The physical control verifier requires observed IOE
loss, a bound violation, rejection by the constructor and no generated RBF.
Functional tests and physical qualification remain separate.

## Commands

```text
python tools/prepare.py sidi --output build/sidi
python tools/build.py build/sidi --quartus-bin <Quartus/bin64>
python sim/sidi/test_gate.py
```

`tools/build.py` assembles the bitstream only when
`tools/sidi_spi_exception.py` accepts the fit. The no-IOE control build, the
cold boot and the video regressions described in the records of 16 November
2026 used scripts of the earlier tree that have not been brought to this
layout.
