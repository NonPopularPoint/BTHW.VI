# BTHW.VI research notebook · Cycles 1–6

[Player guide](../../README.md) · [Build record](../optimized-build.md) · [Results](results.md) · [Figure data](figures.csv)

**What would it take to render a stable 30 frames per second on a 6 GB laptop GPU, without losing objects or changing the scene to make the numbers look better?** That question drove the experiments below. At 30 FPS each frame has 33.33 ms. In one 120-second diagnostic walk at 960×544, the median interval was 41.41 ms and the 99th percentile was 62.67 ms. The challenge was both sustained performance and exceptionally slow frames.

We also had a separate problem: the game could appear to run smoothly while work was missing. Once we started counting omitted draws, a fast start or high frame counter was no longer a sufficient success criterion.

## Read by question

| Chapter | What it explains | Evidence you can inspect here |
|---|---|---|
| [1 · Test bench and methods](methods.md) | How builds, isolated profiles, scripted movement, timing and readback worked; how a comparison fails | Test flow, hardware, metric definitions, counterbalancing, controls and a repeatable run sheet |
| [2 · Compilation and stutter](pipelines.md) | Why the first start can be slow, why the second can still hitch, and how we recovered missing geometry | Five-process path experiment, three startup checkpoints, log extracts and a diagnostic decision table |
| [3 · Cycles 1–4](cycles-1-4.md) | How we found the broken baseline; where CPU, memory, descriptors, lighting and resolution mattered | Warm-up counts, paired shader probes, allocation breakdown, seven render configurations |
| [4 · Cycle 5](cycle-5.md) | How Tide was integrated; why wins in a single command often disappeared on a walk | A/A failure, Sprint/Stride/Glide, texture restore, eight sharpening variants and rejected transforms |
| [5 · Cycle 6 systems](cycle-6.md) | What occupied a frame, why an earlier queue signal lost, how copy lifetime blocked a promising change | Scope, Soundings, Seam/Reef, stock comparison, Berth, Cedar, Delta, shutdown audit |
| [6 · Compiler and replay lab](compiler.md) | How we distinguished a valid shader from an equivalent, useful one | C6R-01 through 07, guarded shadows, live output comparisons and predecessor-sensitive timing |
| [7 · Results atlas](results.md) | What the actual gameplay and diagnostic rows said, including flagged runs | Throughput, median, p95, p99, worst interval, slowest 1%, active time and workload |

## Findings that changed the build

| Finding | Evidence | Decision |
|---|---|---|
| A launcher can silently invalidate an entire test. | Missing DLSS directory, failed initialization and 3,828 shader misses in an early path. | Explicit runtime/data/cache paths. Recover the recorded **effective** options, including environment overrides. |
| A compatible file on disk is different from a ready pipeline in memory. | One startup skipped 79,403 descriptions via its manifest. Later the same session logged waits for both warmed and new states. | Reuse the cache, replay the full list, keep compute and selected graphics states resident under memory limits. |
| Memory placement produced a large, specific saving. | Copies backing fell **777.94 → 337.94 MiB** in two diagnostics, with similar useful bytes. | Retain supported tight placement. The faster GPU-active row actually used the legacy allocator. |
| Tiny isolated wins are real but have limited reach. | Tiled RCAS saved **22.928 µs** comparing means. Even the entire direct filter cost only 0.221 ms in that test. | Keep the tiled path opt-in pending end-to-end validation. |
| Correct output can still run slower. | Harbor compared 3.785 GB without a mismatch. The alternate took **5.81% longer** on the target dispatch. | Reject that substitution for this workload. |
| Camera and work verification dominate the FPS conclusion. | Two runs of one binary yielded **23.194 vs 26.515** presents/s. Cedar F1 drew about 24% less than A1. | Require repeatability before ranking builds. The high observations are leads, not performance claims. |

![Historical median and 99th percentile frame intervals with a 33.33 ms reference](tails.svg)

The bar pairs describe individual runs, not a progression from old to new. Even the lowest median here exceeds the 30 FPS frame budget. A short hitch can be much longer than the 99th percentile. [Full rows and exclusions](results.md).

## Reading the evidence

- **Implemented** identifies a source path or launch choice. **Observed** means a run reached it. Neither means it improved throughput.
- **Exact on tested inputs** means an output comparison passed for the recorded cases. An inactive dispatch that wrote nothing does not count as proof of an active one.
- **Diagnostic** measurements may include tracing, duplicated draws or extra synchronization. **Unmatched** means the camera, workload, cache or other controls differed. Treat both as descriptions.
- **Rejected** means a measured failure, safety problem or lack of eligible work stopped that attempt. **Deferred** means a potentially useful idea still needs evidence. The [current build table](../optimized-build.md) takes precedence over historical trial settings.

The records cover 14–19 December 2026. Run names identify the team's original reports, log checkpoints, or audit tables; `full-q1`, `full-q2` and `full-p1` are short labels defined in the pipeline chapter. Raw player data, game assets and machine-specific cache files are outside this guide. Some historical scratch caches are no longer available. The published aggregates reproduce the **charts**; they cannot reconstruct missing per-frame captures.

### Inspect or recreate the charts

The ten SVG charts are static and work offline. [figures.csv](figures.csv) contains the plotted values and source labels. `first` and `second` follow each chart's legends in order; blank is unused, not zero. [plot.py](plot.py) defines units, axes and titles. Run `python -B plot.py` from a copy of this directory with Python 3.9+ to check the existing charts or generate missing ones. No graphics libraries, game or GPU required.

[Next: how the experiments were run →](methods.md)
