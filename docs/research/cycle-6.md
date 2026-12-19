# 5 · Cycle 6: frame costs, queue ordering and memory safety

[Research index](README.md) · [Cycle 5](cycle-5.md) · [Compiler experiments](compiler.md)

**16–19 December 2026.** We measured a moving scene rather than relying on menus, separated GPU work from gaps, then tested whether a real change in scheduling or resource placement reached the displayed frame.

## Scope · what occupied a frame?

Two 120-second diagnostic captures combined phase timestamps, PresentMon, memory telemetry and targeted tracing. Performance used DLSS K at 960×544. Native used 1920×1080 DLAA. Both output 1080p. Different routes mean the following is a workload map, not an isolated scale comparison.

![Performance versus native lighting, post processing, trees, grass and the DLSS portion of post](scope.svg)

| Scope metric | `moving1` | `native1` |
|---|---:|---:|
| Application intervals / presents per second | 2,857 / 23.8313 | 2,007 / 16.7488 |
| Median / p99 interval, ms | 41.407 / 62.669 | 59.730 / 74.705 |
| Mean GPU active, ms | 36.805 | 57.027 |
| Timed queue work, ms | 33.055 | 54.810 |
| Lighting, ms | 7.864 | 17.775 |
| Post, including DLSS, ms | 4.540 | 5.995 |
| Trees / grass, ms | 4.281 / 1.823 | 5.485 / 3.289 |
| DLSS alone, ms | 2.141 | 2.426 |
| Card memory samples, MiB | 4,962–5,000 | 5,328–5,386 |

The Performance queue split into 15.817 ms graphics, 13.021 compute-labelled and 4.217 other. Its measured gaps were another 8.987 ms. Those are timestamps in one queue ledger. They do not add to the median application interval or to PresentMon GPU active. Native included 7,924 top-level acceleration-structure builds, 14,294 refits and 454 rehydrates. Its card readings exceeded the observed 5,233 MiB budget. Lighting was a much larger area of interest than shaving another fraction from the upscaler.

### Did paging explain the slow frames?

An 8.5-second DxgKrnl trace contained 406,968 records and no observed trim request. That short window cannot rule out pressure elsewhere. Mip telemetry covered 67 pages, about 417,000 events and 37,068 logical misses. The measured mip-copy layer occupied **0.238 ms/frame**. Even removing all of that time would cover under 3% of the 8.07 ms difference between the moving median and 33.33 ms.

**Ember** replayed FIFO, aging, frequency and value-based retention. A policy with knowledge of future accesses could increase 16 MiB trace hits from 10,349 to 15,301. None of the implementable variants added a hit while staying within the observed byte envelope. We deferred it rather than treating an oracle as a runtime feature.

### Soundings · what changed in the slow parts?

We split each Tide walk into 24 fixed five-second bins. For each walk independently, compare the slowest six with the other 18, retaining the first walk's composed intervals in the complement. A decomposition was checked with 625 controls. An independent calculation first failed because printed seconds had been truncated. Keeping decimal precision reproduced the results without loosening tolerance.

| Slow six minus remaining bins | Tide walk 1 | Tide walk 2 |
|---|---:|---:|
| Mean present interval change | +4.070 ms | +3.443 ms |
| Change in GPU active | +2.987 ms | +2.084 ms |
| Share of interval change | 73.39% | 60.52% |
| Slow-bin frames with GPU active alone above 33⅓ ms | 606 / 651 | 677 / 720 |

In two separate instrumented traces the gap change even had opposite signs, +4.697 and −0.950 ms. Foliage changed −3.301 and +1.937 ms. Phase 67 grew +0.680 and +1.791 ms, predominantly through frequency rather than duration per occurrence. This directs attention to how many costly draws reach the renderer, while preserving scene contents. It does not establish one cause for every slowdown.

## Seam → Reef · would an earlier GPU signal help?

**Seam** split the queue timeline over 22 complete windows and 2,801 frames. About 29.642 ms were timed work and 10.377 ms gaps. The gaps divided into 8.297 ms before submission, 1.505 ms sent but not begun and 0.574 ms inside the measured boundaries; minor differences are rounding.

| Within the unsent portion | Approx. ms/frame |
|---|---:|
| Before the host submit call | 4.69 |
| Before preparation | 0.18 |
| Early uploads | 0.93 |
| Runs and preludes | 1.10 |
| Snapshots | 0.10 |
| Card-side preparation | 1.23 |
| Touch and send | 0.06 |

An audit found roughly 2–3.4 possible splits per frame and 2.0–4.1 ms of potential earlier lead. Readback and ordering requirements vetoed some cuts. Work can already overlap dependencies. The numbers above are places to investigate, not recoverable time.

**Reef** selected an earlier quarter cut at a legal list boundary. After a planner check we alternated scheduling inside one run. The first CPU signal led by about 1.09 ms. Yet in 29 quartets the mean presentation interval was **0.52 ms longer** (reported interval +0.06 to +1.04 ms). Only 7/29 were faster. Moving the first signal did not move the last dependency far enough. We rejected the fixed split.

## Stock 0.7.7 and Route77

The independent stock build recorded 2,750 passes and 70 ignored tests. Its CPU work included descriptor memoization, striped snapshots, bundle reuse, barrier coalescing and submission planning. Its allocator used producer-segregated slabs and different streaming policies. These change families could interact, so adopting the whole version would not isolate any one improvement. The stock-only branding preview was superseded by the Tide-derived build.

Route77 added motion and observation support to the stock lineage. The first screen did not reach DLSS by 360 seconds and had a peak pending count of 8,201. The second gave 2,564 events over 112.4039 s of complete engine windows (**22.8106/s**). In retrospective disjoint grouping, the Route77/Grove2 rates were 22.774/24.543, lower in eight of eight selected blocks. Moving the grouping phase gave 23.354/24.873. This diagnostic is distinct from the whole-run PresentMon rate.

The warm revisit reached **26.3941 presents/s**, with first DLSS at 59.523 s versus 141.257 s in screen 2. Its first hold was just 2 ms. But it had no qualifying pose groups, a null buffer-view warning, level-4 pressure and 2,700/2,700 samples over target. The slowest six bins ran at 23.49/s. Clocks were similar in slow vs other bins (1,841 vs 1,845 MHz), as were power (58.33 vs 58.51 W) and temperature (71.5 vs 71.3 °C). The evidence did not identify thermal throttling as the cause.

Grove2 and Route77 differed in observers, renderer, recipes, cache warmth, memory and work. The rates cannot rank clean stock against the final preview. One concrete lead was the Copies pool: 337 vs 670 MiB, with card snapshots of 4,980 vs 5,212 MiB. Route77 had 450–452 live slabs out of 460. High occupancy can still waste space **inside** rounded slots.

## Berth77: when smaller was unsafe

We tested smaller widths while preserving copy-queue retirement and initialization. The test suite recorded 1,487 passes, 55 ignored and five separate hardware invocations. Across 768 resources with 20,935,168 useful bytes, placed memory fell **52 → 27.5 MiB**, heap space **56 → 32 MiB**. Guards, dirty neighbors, partial upload, held objects, waits and 12+20 / 24+8 split tests passed.

The review then found **1,757 direct title shader-resource entries and 1,900 promoted constant-buffer registers with computed offsets**. A root address without a per-allocation length cannot prove the maximum extent of all later reads. A first successful copy does not prove that a future reader cannot reach a neighbor. We vetoed the enabled gameplay arm. This is separate from the existing guarded C4 tight-copy path.

## Cedar · fewer discard instructions or different work?

We removed 15 repeated same-block pixel discard operations across seven exact mesh/pixel pairs, retaining the original mesh stage and interface. Checks covered 21 bytecode variants, seven original and seven alternate PSOs, plus 16 distinct RCAS comparisons. Six of seven pixel alternatives were observed in B1. F1 explored a different worker and native compute configuration.

![Average draws and dispatches in the three Cedar runs](cedar.svg)

| Capture | First DLSS | Presents/s | Mean GPU active | Draws / dispatches per frame | Over target |
|---|---:|---:|---:|---:|---:|
| A1 control | 163.233 s | 23.6461 | 37.5463 ms | 5,781.97 / 2,211.08 | 1,800 / 1,800 |
| B1 pixel alternatives | 59.048 s | 24.0215 | 36.1667 ms | 5,503.40 / 2,442.15 | 1,744 / 1,800 |
| F1 five-worker compute trial | 41.106 s | 26.2390 | 30.6158 ms | 4,396.70 / 2,533.39 | 0 / 1,800 |

![Over-target observations out of 1,800 in Cedar A1, B1 and F1](pressures.svg)

F1 produced 45,747 compute lists versus zero in the two earlier captures. That is evidence that work routing changed. It also drew about 24% less, dispatched 14.6% more, and ran with markedly different memory pressure. The routes diverged before the first scripted stick movement. The comparison had **zero near poses out of 180**. Neither the pixel change nor the worker change earned an FPS claim. Cedar alternates are outside this executable.

## Delta5 · separating an upload fence from later writes

A compute consumer may need an upload before later graphics work finishes. Delta5 tests whether publishing the upload-only mark at its own boundary can let that consumer proceed sooner. The full mode also shortens planning when earlier waits already cover a dependency. It must preserve the actual dependency floor and write order. The host async queue and the title's use of that queue are separate conditions.

| `delta5Build3` synthetic D3D12 readback | Dispatches | Exact words | Splits |
|---|---:|---:|---:|
| `control` · current launch default | 24 | 98,304 | 0 |
| `overlap` | 24 | 98,304 | 11 |
| `full` | 24 | 98,304 | 11 |

This verifies the tested ordering cases. It does not establish a faster frame or every possible cross-queue dependency. Earlier user sessions in Full and Control also changed pipeline policies. A future comparison must hold the worker count and cache policy fixed before changing the fence strategy.

## Watch and Tern · what does exit code 0 prove?

Watch observed the first suspension callback enter about 4.448 ms after close. No return or second entry was observed before the approximately 1,004 ms deadline. Four earlier save tickets had published in order, and the queue had completed through turn 209. Tern independently saw the first callback at +2.976 ms and sampled a blocked thread twice. Neither a wait owner nor a dependency cycle was identified. The timeout won again near +1,005 ms.

Two structural audits found 13 complete containers and 47 files. The latest recorded manifest update in Tern was 34.316 s before close. File structure, earlier successful writes and exit code 0 cannot confirm that the most recent game progress persisted. No deadline adjustment was justified. Save before closing and verify the intended progress after reloading an isolated copy when testing.

[Next: shader transformations, guarded replay and reasons for rejection →](compiler.md)
