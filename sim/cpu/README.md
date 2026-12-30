# PC2086 CPU consumer update

The machine retains its qualified PC2086 CPU profile. Its EU uses an 81-bit
onehot state, the existing shared GPR write ports, six-bit wait counters, shared
BCD arithmetic and division borrow logic. The board-specific synchronized READY
selection and registered input recovery indication remain unchanged. These
consumer derivatives are not replaced by the generic shared CPU.

The applicable new change from curated `palim8086` commit
`88aa25f434f55f763b0aa63d8717f5c198a566c8` shares the word/byte ModR/M read
selection. It preserves full register indices during DECODE and uses the low
four registers plus a byte-half selection for byte operations.

`provenance/cpu-update-20261116.json` records the curated dependency pin,
all ten original/consumer runtime hashes, the four-file overlay hash, and its
explicit newline reconstruction recipe. `tools/cpu_verify_overlay.py` verifies
the vendored result and can reconstruct it byte-identically from the unmodified
curated package into a new G: scratch/build directory. It never changes the
shared repository or another consumer.

After loading the workspace storage helper, verify or reproduce with:

```powershell
python tools/cpu_verify_overlay.py --base-component <pinned-palim8086>
python tools/cpu_verify_overlay.py --base-component <pinned-palim8086> --output <new-G-output>
python tools/cpu_verify_overlay.py --qualified-output <new-G-qualified-output>
```

The last command reverses the short `qualified-to-updated.diff` and restores the
qualified EU's CRLF encoding. All ten output hashes must match the preserved
snapshot before it can be used as the regression baseline. Thus a clean export
can repeat the comparison without requiring the historical host paths.

`tools/cpu_check_update.py` compares the frozen qualified consumer against the
updated consumer. It exercises both values of `READY_PRE_SYNCHRONIZED`, including
the value 1 used by the PC2086 board. Per profile it runs 4,608 ModR/M programs,
468 directed external-bus programs and 256 MOV programs with independently
calculated register/byte-half results. The directed bank checks reset, IRQ/NMI,
IRET, WAIT, RQ/GT, odd/wrapped transfers, queue conservation, prefix handling,
traps and self-modifying-code behavior. This update does not claim a new silicon
timing qualification of those instructions.

Initial registers are established by an authored synthetic reset program and
an IRET frame read through the external bus. `state_load` stays zero. The
synthetic initialization uses a reserved temporary ROM region and stack frame;
their fixture bytes are restored before the subject program starts. It is not
a commercial BIOS or machine POST test.

The comparison hashes physical pins, bus phases, queue contents, binary EU debug
state, retirement, architectural state and the unused state-load signal at each
EFI half-edge. Observations also include operand bytes and clock counts. Raw
traces are processed in bounded batches; each batch's size and SHA-256 remain in
the result, while the large temporary binary is discarded. A deliberately
reversed ModR/M register byte-half must fail the independent semantic oracle and
produce different traces. The input vectors, generated host, executable and
runtime RTL hashes are retained with each result.

```powershell
python tools/cpu_check_update.py --baseline <frozen-qualified-palim8086> --output <new-G-build-output> --negative-control
```

The baseline argument is hash-locked to `prepared.json`; the updated source is
also hash-locked. `--quick` is only a smoke test and cannot satisfy the full gate.
The microbench does not model SDRAM, memory parity or motherboard peripherals.
The board source retains 8 MHz and parity; integrated ROM boot, board fits,
timing closure and physical tests are separate evidence.

The half-edge host (`pc2086_cpu_half_edge.cpp`) and the production RTL are
GPL-3.0-or-later, like the rest of the project. The vectors
(`pc2086_cpu_vectors.py`) were adapted from the verification tools of
`palim8086` and keep their GPL-2.0-or-later header; they are used under the
later-version option. The overlay and comparison tools named above were
removed from the tree when it was curated and remain in the history of the
development repository; the records here keep their results.

Final validation on 16 November 2026: `validation-20261116.json` records PASS
for both READY profiles, 5,332 programs per qualified/updated variant, identical
observations and half-edge traces. The wrong-byte-half control produced 64
independent semantic failures. The curated-pin overlay and inverse qualified
recovery both reproduced all ten expected runtime hashes. No standalone result
claims commercial BIOS execution, a completed board fit or physical validation.
