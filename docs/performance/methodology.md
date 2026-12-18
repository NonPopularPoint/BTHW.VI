# Performance Measurement Methodology (and pitfalls)

Distilled from C2–C6 ledgers; used for every row in [`history.md`](history.md).

## Populations (never mix or add)
- **PresentMon (PM) application intervals** — one row per Presented event of one PID + one swapchain (`PresentMon-2.6.1` v1 metrics). First interval excluded only because its previous present predates recording. Throughput = valid interval count / summed seconds. p95/p99 = nearest rank. **Slowest-1% FPS** = 1000 / mean of the longest ceil(1% of N) intervals in ms. Displayed vs undisplayed (`PresentMode`/status) kept; dropped/undisplayed are reported, never hidden.
- **GPU-active** — PM per-interval GPU active time (median of intervals or mean as labelled) = time GPU worked on the frame; not total frame time, not CPU cost, not additive with gaps.
- **Engine periodic summaries** — every ~N seconds the runtime logs a line with fps/prep/draws/queue; a "rolling 1-second window" is not a continuous distribution. In C3 the "19.1 FPS" was a median of 141 such summaries — not a PM score.
- **Queue ledgers (`LARP_CARD_TIMES=1`, phase-cost builds)** — timestamp spans on the GPU queue for marked stretches. Window-weighted mean across complete ledger windows. Gaps between spans are measured separately. Gaps are not savings; a span is a whole label (mesh+pixel program), not one instruction; compute and graphics views can overlap (do not add).
- **Microbenchmarks** — isolated commands/replays (restore, latch, wavesame, relay, quotient, weave) with timestamps of one dispatch or copy. Never converted to FPS.

## Required controls and rules
- Fixtures: identical data copies (never the user's live profile), same warm cache copies (or explicitly cold), same input script/route, same settings verified from logs and effective env.
- Warm-up: 60 s after the first observed DLSS evaluation, then 12 consecutive 1-s polls at ≥3,000 draws/frame (C3–C4); no FPS gate; validation of seat/camera/menu state.
- **A/A repeatability gate first**: e.g. C5 `baseaa1/2` failed (23.194 vs 26.515/s, 5.1 ms active difference); no A/B followed. A same-executable repeat is the noise estimate.
- Counterbalanced **A/B/B/A** or BAAB/ABBA; candidate-first order noted; keep flagged runs visible (e.g. B2) and exclude from clean comparison rather than replacing.
- Movement: >120 s, sample camera at ~1 Hz, require contiguous links, translation >ε units per 5-s bin (e.g. ≥0.5 units and ≥12 bins); verify matched pose (≤0.5 s, ≤1 unit, ≤10°) and draw/workload similarity (≤5% mean draw difference) before any causal comparison. In C3–C6 no two different builds ever achieved close pose matching in a scored pair, so all cross-build differences are **descriptive, not causal**.
- Grouping sensitivity (Route77Match1/2): compare disjoint block pairs, 5-s primary blocks; fix timestamp-boundary slivers; keep all complete windows.
- Tails: p50/p95/p99/max, slowest-1%, rolling 5-s/10-s floors, counts above 33.33/40/50/100 ms, hitches per minute; never trim slow frames.
- Present/state flags: require Independent Flip / SyncInterval 0 unless VSync/FG configured; undisplayed/dropped present count reported.
- Memory: distinguish DXGI physical/budget/target, per-process usage, WDDM local/nonlocal, engine card snapshot, per-pool accounted vs outside-pool residual, committed vs reserved, useful vs placed bytes. Counters overlap (e.g. retention+trim); never sum them as savings. Vendor board memory (NVML/nvidia-smi) vs process DXGI not comparable directly.
- Sensors: nvidia-smi ~1 Hz (util/MHz/W/°C/memory clock); medians/means labelled.
- Cache: fresh process per policy; cold vs warm labelled; first-use path/locality unintended — executable path, driver warm-map and driver cache state dominate first calls (Clock experiments: fresh path 5–6 s vs 0.48 s; cohort A,A,B,B,A 115/17/119/17/16 s wall). Do not purge driver caches.
- Claim gate: a microbenchmark direction is NOT a veto if safety/visual/correctness passes and a plausible whole-frame mechanism exists (user direction); but a safety/visual/output mismatch IS a veto; and an actual live-slower replay (e.g. C6R-05 Harbor +5.81%) is rejection evidence for that target.

## Command/scope hygiene
- `LARP_CARD_TIMES=1` (phase costs) and PM/monitor runs are diagnostics — never combined with scored captures (instrumentation adds overhead).
- `LARP_MEM_LOG=1` periodic memory line; `LARP_HITCH_MS=100` long-frame logging; no impact on cache identity (runtime-only keys).
- Do not run compile/recording/screenshot/console readback during gameplay capture.

## Known corrections to earlier claims (keep history)
- 512 MB shader-heap arithmetic (C1) → wrong; shader heap cap ≠ committed usage; safe 1 GB kept.
- `gpu_wait_ms` was mislabelled "on the GPU" → corrected "waiting for the GPU" (submission→land wait).
- "1080p Quality at 30 FPS disproven" → "unmeasured".
- C3 30.31 presents/s pilot → not a 30 FPS result (mixed windows, losses).
- C6 Research "77 changed shaders" → stale (broad C6R-07); corrected union 64 (C6R-03 v2 + 05 + 06 v2).
- Warm Route77 26.39/s → not comparable to cold runs (0 close poses/groups, VRAM level 4, null buffer view).
- C4 B1 +38.9% raw throughput → opposite direction in B2/A2; draws differed 44.88%.
- C5 Tide 25.68 vs 23.28/s → different walks; startup hold explained by driver cache warmth, not proof of production gain.
- Cedar F1 26.239/s → route divergence before first input; not attributable.
- Clock "fresh path" effect → not FPS, startup only.
