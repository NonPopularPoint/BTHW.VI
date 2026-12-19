# 3 · Cycles 1–4: establishing a baseline

[Research index](README.md) · [Measurement rules](methods.md) · [Full frame results](results.md)

**14–15 December 2026.** The first priority was to determine whether the intended settings and caches were actually in use. Only then could we ask which part of each frame cost the most.

## C1 · Why did a 6 GB card run out of room?

An early report showed 13.3 FPS, 42.5 ms waiting for the GPU and 6,363 MB of reported use against a 5,233 MB budget. The first theory was that keeping many pipeline objects consumed the remaining space. The preload code guarded physical RAM and Windows commit, but a 24 GB host could pass both checks with the graphics card already full.

We added a card-headroom check before retaining more graphics PSOs. On this target it reserves 384 MiB relative to the runtime target when usage figures are available. Diagnostics separated memory in the layer's pools, residual usage, host-side pipeline blobs, kept graphics and compute states, and skipped admissions. A trace that queried the host during its own initialization could recursively enter initialization. C2 moved the query after host publication.

Two early ideas needed correction:

- Cutting a shader heap by 512 MB would leave **6,363 − 512 = 5,851**, still 618 above the quoted budget even if every byte were returned. A reservation limit also does not equal committed or resident memory. We abandoned that justification for the cut.
- Releasing unrequested compute PSOs after writing their blobs was implemented as an experiment. An omitted dispatch can leave data missing for later passes. With no demonstrated saving against that risk, the current policy retains compute states. The 384 MiB guard is an admission rule, not a measured 384 MiB saving.

## C2 · Was the direct launch testing DLSS at all?

The original command path omitted the runtime directory expected by DLSS. The diagnostic combination `LARP_DLSS_PATH unset`, `SuperSampling.Available Some(0)`, `FeatureInitResult -1160773628` and zero shader hits against 3,828 misses invalidated the intended comparison. An upscaler name in a CMD had not established the render size.

We added runtime discovery and explicit profile paths. Lazy startup alone retained only 632 graphics PSOs, while full creation covered roughly 93,990 descriptions. We tried a middle ground: look up actual previous draw requests and their mask variants, then prepare those before first use.

| C2 startup checkpoint | Observed |
|---|---:|
| Previous bases selected / quad variants | 5,021 / 743 |
| Total marked from that history / retained graphics | 5,764 / 5,768 |
| Compute kept / loaded PSO count | 2,682 / 8,450 |
| Selection time | 996 ms |
| DirectStorage entries / reported read size | 6,351 / 785 MB |
| Actual DLSS | K, 960×544 → 1920×1080 |

The counts confirmed path discovery, selection and reuse on a populated profile. The later [three-state incident](pipelines.md) demonstrated the weakness of relying on that history for a new installation.

### What the early gameplay logs showed

We filtered periodic engine reports at ≥1,000 draws/frame to remove most menus. These are samples from different sessions, without matched cameras. A peak hitch can fall outside an ordinary summary window.

| Engine log | Gameplay / total rows | Median rate | Median frame time | Median draws | Longest recorded hitch | Peak card reading |
|---|---:|---:|---:|---:|---:|---:|
| C1 | 229 / 498 | 17.5 FPS | 57.1 ms | 7,246 | 28,081 ms | 5,831 MB |
| C2 | 143 / 160 | 19.1 FPS | 52.3 ms | 6,661 | 925.3 ms | 5,955 MB |

C1's summaries counted 12,016 dropped host-pipeline draws and 23,458 indirect executions. C2's gameplay summaries reported no direct drops without a pipeline but still had indirect warnings, including a row with one dropped indirect execution. The drop counters improved descriptively while peak memory rose. Different work and sample duration prevent a causal FPS estimate.

The visual review used 19 screenshots and gameplay notes. Rain/specular dots on red paint, strong sun and volumetrics, dark moving edges, thin wires and noisy foliage/reflections remained targets for a matched visual test. Descriptor warnings included a 12-byte view at an incompatible offset. A functioning upscaler did not settle those issues.

## C3 and C3B · CPU hot paths, compaction and prediction

| Experiment and hypothesis | Method and quantitative outcome | Interpretation |
|---|---|---|
| Host publication flag: avoid a write on every lookup | Read the flag first and reserve the atomic exchange for electing the logger. Amortized ns/check, old → new: 1 thread 5.452 → 0.259; 4 threads 9.864 → 0.076; 8 threads 10.704 → 0.093. | Reduced contention in the synthetic loop. Thread-amortized time cannot be multiplied into an FPS claim. |
| List streaming: avoid temporary vectors | Stream host lists through the planner and remove nested temporary collections without changing fence or dependency order. Tested with the C3B bundle. | No isolated timing. Attribution to this change alone is unavailable. |
| Compaction retry: suppress repeated failed probes | Retry unchanged eligible pools at most every seven frames, reset on placement or retirement. At least 32 deferrals occurred. `no_room` 320 → 1,596; moved 236 → 493 MB. Draws differed substantially, 4,226 vs 1,850. | The mechanism ran, but deferral did not establish a fragmentation or pacing improvement. Remains opt-in. |
| Probe diversity: avoid trying the same unsuccessful fit | Skip repeated heap/size/alignment failures in a batch, bounded at 32 duplicates. Synthetic test reached another fit. | Useful search behavior; no measured gameplay effect. |
| Scratch retirement: release unused upload memory under pressure | After an untouched sweep, keep two idle large and 16 small blocks; release up to 16 MiB per sweep outside the lock. Gross release 41.25 MiB in-window, 98.50 MiB over session. | Gross retirements may be allocated again. They are not a permanent VRAM reduction. |
| Shadow forecast: request likely missing states sooner | Identify 11 correlated shadow states and prequeue exact matches. Added ≥50 ms wait diagnostics and allocation-free quad-history probes. | Unmatched, no demonstrated reduction in omissions. Forecast disabled. |

**Screening result:** C3B reported 21.2708 vs C3's 20.0390 presents/s and slowest 1% of 15.97 vs 11.22. But it submitted 5,821 vs 6,673 draws/frame and startup holds were 103,002 ms vs 1 ms. C3B also encountered 279/900 at-budget samples versus 900/900 for C3. The changes were bundled and work differed by 12.77%. This did not qualify as a win. The earlier C3 pilot at 30.31 mixed windows and losses and failed even the screening standard.

### Wave64 on Wave32: could we reduce communication?

The irradiance program needs a whole-group OR across two 32-lane host waves. Representative writers could exchange one validity word and one payload word per half using shared memory, with barriers protecting read and reuse. A striped alternative distributed the traffic. Synthetic readback matched **16,384 masks and 1,048,576 lane values**. Barriers fell from 132 to 112, branches grew 392 to 402 and shared-memory accounting rose 131 to 133. Static shared loads/stores did not disappear.

We then intercepted real indirect dispatches. For each probe we preserved a 13,107,200-byte texture and 32,768-byte buffer, restored inputs, timestamped the dispatch alone and compared every output byte. The 48-sample schedule included original-only controls and both candidate positions. The resulting timing summaries were:

| Paired irradiance probe | Original µs | Alternate µs | Faster alternate trials |
|---|---:|---:|---:|
| Representative writers | 954.88 | 1,085.95 | 0 / 24 |
| Striped exchange | 977.92 | 1,149.95 | 0 / 24 |
| Packed table | 882.69 | 954.37 | 0 / 24 |

The comparisons recorded no output mismatches for these inputs. Driver warmth favored the existing state, and the listed timings are paired summaries, so we kept the measured direction rather than claiming a general slowdown. Lowering the barrier count was insufficient. The replay method proved more useful than the transformations.

## C4 · What did smaller copy placements actually save?

Many small DEFAULT resources paid a much larger placement quantum than the useful data. For eligible logical lengths up to 57,344 bytes, the tight path checks device support and the adapter's actual size and alignment, rounds at 4 KiB granularity, allows typed-view slack and takes the smaller placement only if legal. Other resources keep the fallback. We checked neighboring memory and readback as well as reported size.

![Legacy versus tight allocation: backing, retained slabs, committed, placed and useful bytes](memory.svg)

| Series 40, 960×544 K + ETW | Legacy | Tight | Tight minus legacy |
|---|---:|---:|---:|
| Total Copies backing, MiB | 777.94 | 337.94 | −440.00 |
| Retained slabs, MiB | 568 | 128 | −440 |
| Committed outside slabs, MiB | 209.94 | 209.94 | 0 |
| Placed live / useful live, MiB | 444.75 / 67.10 | 106.95 / 65.90 | −337.80 / −1.20 |
| Median WDDM local, MiB | 5,074.8 | 4,886.6 | −188.2 |
| Median WDDM nonlocal, MiB | 1,229.4 | 1,227.8 | −1.6 |
| Minimum reported headroom, MiB | 162 | 349 | +187 |
| PresentMon GPU active, ms | 41.622 | 43.818 | +2.196 |

The reduction in backing was **56.6%**. The useful live payload changed only 1.20 MiB. That supports the placement explanation. The 188.2 MiB local difference is another observation of memory use, not extra savings to add to 440. The legacy row had lower GPU active time. We retained tight placement for its memory behavior.

### Descriptor correctness and first-use gaps

- **RGB32 byte offsets.** A 12-byte element view can start on a valid four-byte channel boundary without an integral first element. Device15 permits a bounded byte offset for supported views. One recovered example began at byte 8,704 for 405 elements. Earlier hardware tests verified 256 RGB32 loads/dimension cases and a separate 768-resource check covering 26,423,296 guarded bytes. Zero-element raw UAVs and other descriptor failures need separate investigation.
- **Loss forecast.** Two existing descriptions were missing at first use across 21 and 11 consecutive frames. A lazy-list experiment checked 93,997 descriptions, selected zero with forecasting off and two with it on. Serial drain took 327,774 µs in the test. Inventory availability does not establish that the right state is ready in a live scene.
- **Deferred recording.** Another path requested a PSO as soon as a deferred graphics command was recorded, with a nonblocking try-lock, pressure guard and 32-request session bound. No matched omission reduction was demonstrated. Neither forecast nor early-recording experiment is enabled by these CMDs.

## Series 40 · Why Performance, and why stop at 960×544?

![Five diagnostic rows showing GPU active time and lighting time at four input sizes](scale.svg)

All seven diagnostics output 1920×1080. Timing columns are milliseconds per frame in their respective measurement domains. Draws describe differing scenes; one cannot isolate resolution by subtracting two rows.

| Input and option | Frames | Draws | GPU active | Queue | Gaps | Lighting | Phase 67 | DLSS |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 960×544 K tight | 588 | 6,926 | 48.891 | 49.714 | 2.536 | 11.638 | 8.849 | 2.134 |
| 640×368 K tight | 786 | 6,708 | 43.822 | 42.454 | 2.822 | 8.961 | 5.673 | 2.060 |
| 1280×720 K tight | 729 | 4,667 | 48.741 | 46.374 | 2.857 | 14.756 | 3.879 | 2.186 |
| 1920×1080 K DLAA | 513 | 5,243 | 70.267 | 67.524 | 3.173 | 26.149 | 7.307 | 2.321 |
| 960×544 K tight + ETW | 726 | 4,072.5 | 43.818 | 39.631 | 2.371 | 10.600 | 6.699 | 2.126 |
| 960×544 K legacy + ETW | 763 | 4,250.5 | 41.622 | 37.201 | 2.837 | 10.333 | 4.272 | 2.125 |
| 960×544 M tight | 744 | 5,832 | 47.476 | 45.756 | 2.467 | 11.616 | 7.017 | 4.155 |

The fitted lighting slope was about 9.50 ms per additional megapixel, against about 0.13 for the DLSS stretch. Two nominal K controls differed by 5.073 ms GPU active and 10.083 ms queue time. Even 640×368 had 43.822 ms GPU active. Reducing pixels alone left geometry, submission and other costs; we chose the historical 960×544 Performance input rather than giving up more detail. K's filter took about 2.13 ms against M's 4.155 in this sweep. A later sequence also favored K, 1.318 vs 2.121 ms. Image equivalence was not established.

**Other leads.** Two tiled-shadow programs cost about 1.48–1.51 ms together; two final-gather programs about 0.78–0.83. A scan found trace sites in 64 of 109 disassembled DXIL files. Their timed replacement-program stretches were 0.554 and 0.477 ms in two controls. These are not all ray-tracing costs. The game's VRS setting did not produce observed shading-rate commands. Forcing coarse shading globally could change text and particles, so we did not enable a global override.

**Rejected shader substitutions.** A packed shadow variant changed format-61 output in 24/24 active trials and took 91.88% longer. The primary shading variant expected a different buffer binding. A diagnostic with both arms using identical raw buffers was 26.32% slower by median and 28.21% slower weighted (1/24 faster). One leading mesh alternative won 54/63 active trials at −3.07% weighted. Its projected reach was only about 0.03 ms/frame and clean equivalence was incomplete. None qualified for substitution.

[Next: integrating Tide and testing tuned states →](cycle-5.md)
