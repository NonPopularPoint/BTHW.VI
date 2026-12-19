# 4 · Cycle 5: integrating Tide and testing tuned pipelines

[Research index](README.md) · [Cycles 1–4](cycles-1-4.md) · [Frame results](results.md)

**15–16 December 2026.** Earlier tests showed how easily a different view of the world could hide a small renderer improvement. We pursued two measurements in parallel: isolated command time with identical inputs, and delivery time during a real walk. The first helps explain the mechanism. The second determines whether a player benefits.

## Integration and a failed control

Upstream 0.7.5 and 0.7.6 changed translation, resource bindings, linking and streaming. Integrating them into the existing renderer let us preserve the placement and descriptor work while testing compatibility. We checked 1,209 upstream files on the 0.7.5 input, matched 196 replacement files in the integration and validated 2,630 offline translations. The intermediate suite recorded 1,068 GPU tests passed, 42 ignored. Tide 076 later recorded 1,193 GPU, 767 other and five compatibility passes.

Before comparing any new renderer we ran the same integrated binary twice:

| A/A control | Presents/s | Median interval | p99 | Slowest 1% | GPU active | Median draws |
|---|---:|---:|---:|---:|---:|---:|
| `baseaa1` | 23.194 | 43.84 ms | 59.61 ms | 15.33 | 41.012 ms | 5,382 |
| `baseaa2` | 26.515 | 38.52 ms | 50.02 ms | 18.81 | 37.814 ms | 4,842.5 |

Without a code change the median shifted **5.32 ms**, active time **3.198 ms** and throughput **3.321 presents/s**. The 1 ms repeatability check failed. A smaller A/B difference on different walks would be easy to misattribute. We kept these rows and stopped that comparison.

The two reference Tide walks covered 130.31 and 142.34 world units. They delivered 23.2757 and 25.6786 presents/s with 5,743 and 4,928 median draws. The first had 115 composed intervals near the end. Startup holds were 88.5 seconds versus 2 ms, despite 8,528 cached creations and no shader misses in each. This made Tide useful as a documented, reproducible engineering reference. The walks did not establish a speed ranking.

## Sprint → Stride → Forge and Glide

**Question.** Could we specialize a few frequently used mesh and pixel combinations without substituting a shader everywhere it appears? A stage can be compiled with different formats, depth behavior, shader partners and masks. We selected exact states, checked the intended device and wave behavior, and prepared alternate PSOs at startup. Missing prerequisites leave the ordinary pipeline available.

### Sprint: how much did individual commands cost?

| Exact-state experiment | Reference µs | Alternate µs | Difference µs | Difference / reference |
|---|---:|---:|---:|---:|
| Indexed material selection | 80.78 | 62.63 | −18.15 | −22.5% |
| Mesh direct export A | 369.97 | 261.22 | −108.75 | −29.4% |
| Mesh direct export B | 78.85 | 67.01 | −11.84 | −15.0% |

Eight output planes matched in the recorded checks. Only 51/52 reports returned; incomplete states did not qualify. These are individual commands, with different execution frequencies. Adding the three differences would assume that all three occur exactly once on every frame and occupy the critical path.

The Sprint-first 120 s walk recorded 23.4328 vs 23.1444 presents/s for generic. GPU active actually rose from 36.48 to 38.77 ms. The routes were already separated, with median separation around 44 world units. Result: retain the exact-state method, no delivered-rate claim.

### Stride: a signal inside the frame

The eight-state trial sampled 52 quartets across 180 seconds. GPU-active change was **−0.418 ms**, reported interval **[−0.706, −0.152]**. Presentation interval change was **−0.223 ms** and inconclusive. A smaller GPU workload can be hidden by submission time, other dependencies or a change in scene. The active-time signal justified further investigation; it did not qualify Stride for default use.

### Forge and Glide: make startup selection repeatable

Forge regenerated eight local recipes from the recorded creation inventory. Glide checked exact state eligibility at startup. The additional work is limited to eligible drawn states during startup. Seeing a file in a directory is weaker evidence than the runtime logging that it prepared and then recorded that state.

| 120 s observation | Glide on | Glide off |
|---|---:|---:|
| First DLSS evaluation | 160.77 s | 57.91 s |
| Startup hold | 98.4 s | 2 ms |
| Presents/s | 23.8157 | 23.2007 |
| Mean GPU active | 38.556 ms | 38.074 ms |
| Median draws | 5,294.5 | 6,147 |
| Slowest 1% | 15.48 FPS | 14.89 FPS |

The ON arm made eight new blobs. The camera paths differed by about 28.66 units **before the first scripted stick movement**. We could not attribute the 0.615 presents/s difference. The local preview can offer the eight recipes to the runtime. `BTHW_GENERIC=1` selects the ordinary path for a future matched comparison.

## Weave: one filter we could measure cleanly

RCAS sharpening reads neighboring pixels. A 10×10 tile shared by a workgroup could reduce repeated reads, at the cost of shared storage and synchronization. We compared multiple layouts against the direct filter and a clone, using linear HDR inputs and checking the resulting pixels. The suite recorded **560 exact checks**: 48 synthetic and 512 real-frame arm checks.

![Mean filter dispatch time for eight sharpening variants](weave.svg)

| Variant | Direct | Clone | Tiled | Packed | Planar | Single | Vertical | Quad |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Mean µs | 221.184 | 222.272 | 198.256 | 198.544 | 198.960 | 210.432 | 227.568 | 292.992 |

Tiled won all 64 real pairs against both direct and clone. The difference of direct and tiled **means** was 22.928 µs, or 10.37% of that filter. The **median paired difference** was 16.384 µs. These two statistics answer different questions. A 0.022928 ms saving, if fully exposed once per frame, would cover only about **0.069% of a 33.33 ms budget**. The tile stays off pending a matched visual and frame-level check. This result does not cover non-HDR paths, FSR sharpening or every possible input.

## Other compiler and streaming trials

| Trial | Why and how we tested it | Result and decision |
|---|---|---|
| Early mesh allocation | Move reservations into the straight-line region that produces the output. Two shaders qualified in a null test. | 51 trials, 36 active, 55 indirect omissions invalidated the first result. Later order reversal gave −9.6% ABBA and +9.9% BAAB. The sign depended on order. Stop. |
| Vertex export | Move the write region nearer its producer. Ten shaders eligible; first establish an unchanged-output control. | 64/64 armed, 2.9 GB compared without mismatch, but 46 direct omissions. Missing real work invalidated timing. |
| Beam | Pair guest lanes into one host thread to reduce inter-wave communication. Check empty starting windows first. | Initial qualification refused 6/6. Corrected tests passed, but the subsequent arm had no output file and 17 indirect losses. No usable live result. |
| Relay / Carry | Replace a shared-memory mailbox for the 64-lane light mask with a carried half-wave OR at a uniform merge. Compare real dispatch outputs and timestamps. | 72 arms, 2,839,117,824 bytes compared, zero differences. Carry took **3.42% longer**, full pairing **123.94% longer**. Correct on the tested outputs but slower; both rejected. |
| Material forecast | Select additional material PSOs from prior creations before the first draw. Inspect actual first requests. | 0 prepared off, 46 on, but no corresponding first request or new drawn key in the observed session. Retrospective selection and unmatched work leave the benefit unknown. |
| Restore | Retain block-compressed texture data after mip release and upload it instead of decoding again. Validate restored bytes and replay the access trace under a memory limit. | 13 cases and 7.74 GB checked exactly; about 12.7–13.0 GB/s logical transfer. Host sampling was 1.20–1.24 ms per batch. A 64 MiB FIFO covered about 13.3k of 30.9k opportunities. No exposed multi-ms saving demonstrated. |

The Restore experiment illustrates why bandwidth is an incomplete performance metric: a hit only helps if the avoided decode was delaying the frame, and the retained copy consumes capacity that could hold a different texture. The [next cycle's trace](cycle-6.md) measured how much time the mip-copy layer actually occupied.

[Next: where frame time went and why an earlier submission lost →](cycle-6.md)
