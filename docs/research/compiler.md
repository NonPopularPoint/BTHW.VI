# 6 · Compiler and GPU replay lab

[Research index](README.md) · [Cycle 6 systems](cycle-6.md) · [Results atlas](results.md)

The experiment was to remove work from shaders that appeared frequently in moving scenes while preserving the exact values consumed by the game. Four separate questions guided the tests:

1. Did the translator actually change the intended instruction sequence?
2. Does the bytecode pass validation and keep the same bindings and stage interface?
3. Do the active draws write the same output, including depth, stencil and indirect effects?
4. Does a faster command occur often enough, in the right place, to reduce frame time?

The seven compiler candidates below are research trials. None of the seven compiler passes is compiled into `delta5Build3`.

## Selecting a real target: Witness and Canopy

Witness reconstructed identities from 93,998 creation records. A later natural history grew from 5,078 to 5,085 bases with 756 quad variants unchanged. Its isolated probe accepted 42/42 creations from 39 distinct blobs, 49 shader hits and no fresh creations. Of eight states sharing one previously reported indirect signature, selection went from none to one. This was consistent with a first-use gap. A signature alone could not identify the state behind every omission.

Canopy recovered 24 exact pre-link inputs. Four prominent foliage pairs occupied about 4.05 ms in the moving trace and 6.13 ms in the native trace. These timings cover entire program stretches. The mesh stage, pixel stage, resource access, branching and raster load all contribute. We used this information to choose candidates, then screened 128 hot shaders. A high coverage count by itself does not predict saved time.

## The seven compiler studies

| ID | Candidate | Measured outcome | Decision |
|---|---|---|---|
| C6R-01 | Fast reciprocal flags on selected divisions | 51/128 changed in the independently reviewed snapshot; 44/44 staged additions failed binding requirements | Reject those replacements |
| C6R-02 | Shorter nearest-even reciprocal with Newton refinement | Even two- and three-step versions had 12 main-set and 64 boundary mismatches | Reject before GPU integration |
| C6R-03 v2 | Widen adjacent scalar loads only where every address stays exact | 37/128 changed, 309 additional wide loads, 37/37 validated; replay timing depended on predecessor | Defer; no general performance result |
| C6R-04 | Share duplicated foliage tangent operations | Nine duplicated lane reads across two branches; no same-block duplicates in that sample | Analysis only |
| C6R-05 | Correct the reciprocal using the final residual | 27/128 changed; Harbor real dispatch +21.952 µs, 45/48 slower | Reject on that workload |
| C6R-06 v2 | Eliminate unused halves of 64-bit expressions | 9/128 changed, 849 fewer live i64 references, validation 9/9 | Await live differential and timing |
| C6R-07 | Reuse lane reads under a dominating earlier read | Broad pass unsafe; restricted pass 0/128 changes | Drop |

The corrected combined 03/05/06 screen changed **64 distinct shaders out of 128**, with 64/64 bytecode and interface checks. Counts overlap. An earlier 77 included the unsafe broad 07. The combined 64 also includes the rejected 05; it must not be described as coverage for just 03 and 06.

### 01, 02 and 05 · apparently identical reciprocal results

The renderer sometimes rounds a reciprocal before quantizing an output. A difference of one floating-point step can change a packed value at a threshold. The reviewed 01 bytecode had 423 division sites with numerator 1.0, including 405 direct maximum-expression denominators. A lower bound on the input does not exclude positive infinity. All 44 new files also lacked required promoted resource declarations. A valid shader body can be incompatible with a runtime's resource layout.

**Quotient test.** We compared strict and fast `1/x` in a standalone RTX compute shader over every mantissa, both signs and eight exponent fields. All **134,217,728** paired GPU results agreed. Yet **17,736,352 (13.2146%)** in each arm were one step away from the correctly rounded reference. Two implementations agreeing was not proof of exact rounding. This test covered selected finite inputs and measured no throughput.

**Newton test.** The CPU harness enumerated 109,051,904 main cases and 671,088,640 boundary cases. One fused refinement had 540 main and 1,648 boundary mismatches. Two refinements had 12 and 64, and a third did not remove them. Near rounding midpoints the residual can select the wrong neighbor; additional iterations can remain at the same floating-point value. We kept the exact correction requirement.

**Facet and Harbor.** The later correction used the final residual. Exhaustive bit-pattern work covered the 32-bit input space for the isolated operation. Harbor then used the actual indirect irradiance dispatch, preserving the original bindings and restoring outputs. All 96 trials landed and wrote data. Across 3,785,490,432 comparison bytes we saw zero mismatches or drift. In 48 original/clone comparisons the difference was +2.389 µs (+0.606%). The candidate comparison was **+21.952 µs (+5.810%)**, slower in 45/48. Exactness passed here; speed failed. The result applies to the tested program and path.

### 03 · why the first widening proof failed

A foliage loop loaded 19 consecutive words from an 84-byte record. A wider instruction could serve multiple words. Each original address, however, was clamped individually. At a limit `L`, four scalar reads might address `[L−4, L, L, L]`. An unconditional wide read from `L−4` accesses `[L−4, L, L+4, L+8]`. An early interpreter returned zero outside a bound and hid this distinction. A raw root descriptor does not supply that guarantee.

The revised version accepts a run of `n` words only when its last byte offset can be reached without wrapping or clamping. With `span = 4 × (n−1)` and a shift-adjusted limit, require `limit ≥ span` before the unsigned test `first ≤ limit − span`. Otherwise run the original scalar sequence. The new interpreter used distinguishable nonzero words around the limit and near wraparound. We kept the slow path; wider instructions increased the disassembly by 4,903 lines. Additional branches, register use and instruction-cache costs remain relevant.

**Coverage corrections.** An earlier 292-pass suite had skipped the seven relevant cases under a stale feature name. A dedicated Shoal fixture then failed to reach the intended pass because it created a second clamp. The corrected suite ran eight named cases, 287 passed/8 ignored overall. A separate hardware preflight reproduced 37/37 bodies and matched non-code metadata; six compute and 20 helper graphics PSOs were accepted. The corrected combined feature suite later reported 300 passes/7 ignored.

**Breakwater** tested 68 bounded table-view cases, including partial crossings, volatile and static-while-set data, and poisoned backing. It checked 232,640,512 words including tags with zero errors. An independent audit identified 31,302 partial fast spans and 1,176,270 fully out-of-range cases. The test established behavior for those synthetic bounded views. It did not authorize unbounded reads. Chime also created 24/24 private exact-state mesh PSOs. Actual draws needed a different test.

### 04, 06 and 07 · static size versus dynamic work

- **04:** two branches computed matching tangent graphs using nine quad reads plus cross, normalization and logarithm operations. Merging whole arms might remove about 130 static instructions per shader. Only one branch runs at a time. Much of the arithmetic is still required when the pixel survives. A simpler removal would mishandle NaN cases; hoisting could add work to a previously cheap path. We had no frequency evidence for a useful dynamic saving.
- **06:** a packed pair of 32-bit words was sometimes widened, shifted, then immediately truncated. The pass reconstructs only the required low or high part while retaining genuinely live wide uses. V2 memoized shared expressions, bounded recursion and emitted work, rolled back failed attempts, respected metadata and refused unsafe high-half assumptions. A large example fell from 22,559 to 22,172 instructions. The nine changed shaders lost 715 disassembly lines in total. The INT64 feature bit changed as expected. No whole-frame effect has been measured.
- **07:** a dominating lane read may have run with a different active mask, loop iteration or helper-lane state. A later read after divergence or discard need not return the same value even if the textual operands match. Restricting reuse to a stable same-block region removed the unsafe case and every observed opportunity. We did not retain a pass that changed zero of 128 targets.

## Shadow specialization: Prism, Latch, Glint, Sun and Ray

**Prism** tested whether a constant zero could remove an expensive branch in two shadow shaders. Static graph checks retained stores, barriers and control-flow relationships and rejected ten deliberately incorrect edits. The larger cuts reduced definition counts from 45,711 to 31,332 and 48,678 to 28,749. The improved graph was useful only if the actual runtime value was zero.

**Latch** tested GPU predication. The predicate is 64 bits, but only the low 32-bit value mattered. We copied it into a zeroed private slot, changed flags after recording, exercised direct, indirect and counted dispatches, and used a deliberate wide-copy error as a negative control. Each run covered 14,400 slots. Grouped guards cost 6.144–8.400 µs per 32 slots; per-use copies and transitions cost 133.120–662.192 µs per 32 slots. Grouping requires proving no intervening writer changed the value.

**Glint** checked the value actually delivered to the GPU. All 256 samples were `0x40800000`. No sample selected the zero path. The 1,016,856,576 bytes compared without differences came from fallback execution. That is a successful guard check, not a test of the special shader. Measured routing deltas were about 0.768–2.304 µs excluding predicate setup.

**Sun and Ray** tried the observed nonzero branch. The graph removed only 66 definitions and four blocks per shader. Ray included predicate setup and restoration in the timed arm. Of 128 paired observations, 117 were active. All 59 active clone controls matched. The first specialized shader mismatched **32/32** with 2,094 stable R8 differences; the second mismatched **17/26** with 121. Inactive trials matched. The exact cause remains unresolved. We rejected both substitutions regardless of timing.

## Grove: why command order mattered

Grove isolated selected mesh and pixel stage alternatives using private snapshots and the real render-target combinations. This experiment is the reason we distinguish command repeats from switches.

| Stage | Observations | What changed next |
|---|---|---|
| `grovewalk1` | Six states prepared, **zero** armed; 53 layout refusals. Recording-time information missed setup on another list. | Verify the ordered submission prefix, rather than guessing which layout would be active. |
| `grovewalk2` | 48 pilots and 168 ordered proofs; all 216 recording-time observations differed from effective state. 123 active writers, 13 positive nonwriters, 32 inactive. 4,474,552,320 comparison bytes: no mismatch. | ABBA and BAAB gave opposite timing signs for a leading state: −4.99% vs +11.41%. Only the third position necessarily repeated its predecessor. |
| `grovewalk3` | Complementary eight-position sequences with warm-ups and balanced AA/BB/AB/BA transitions. 40 pilots, 168 ordered proofs and landed reports. 107 writers, 30 positive nonwriters, 31 zero-work. 10,440,622,080 comparison bytes without drift or mismatch. | Separate repeated and switched timings. Several state/path combinations had few or no observations. |

![Signed timing change by preceding draw, showing a reversal on the first pixel candidate](grove.svg)

| Program / active writers | Repeated duration change | Switched duration change |
|---|---:|---:|
| k0 mesh / 15 | −1.63% | +0.89% |
| k0 pixel / 14 | −5.07% | +1.64% |
| k2 mesh / 13 | +3.95% | +1.67% |
| k2 pixel / 11 | +1.13% | +0.58% |
| k5 mesh / 9 | +8.79% | +1.19% |

For k0 pixel, 12/14 repeats were faster, but the switched aggregate was slower. Accounting for command and rotation position retained opposite signs (−3.563 vs +1.227 µs). The evidence could not distinguish driver scheduling, instruction residency and state transition cost. We also corrected a timing assumption: 1,338 of 1,344 durations were multiples of 1,024 ticks, but six were not. A 32-tick greatest common divisor at 1 GHz is not a guarantee of repeatable 32 ns measurement precision.

These results cover specific original indirect paths and shader states. They do not establish every address path, the entire scene or the combined 03/06 build. A future trial needs fresh translation caches, verified pass execution, original and clone controls, identical stage interfaces, active output comparisons, separately balanced transitions and finally a matched play test.

[Next: all frame-time tables and failed controls →](results.md)
