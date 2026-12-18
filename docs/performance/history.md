# Performance & Benchmark History

Conventions and pitfalls are in [`methodology.md`](methodology.md). Values below are copied with source precision; all rows are separate runs unless labelled pair/control. `presents/s` = application Presented intervals / elapsed capture seconds (PresentMon 2.6.1, PID+single-swapchain where stated). FG (frame generation) was OFF in every scored/gameplay row unless explicitly noted. "→30" = not achieved.

## A. Summary ladder of the main benchmark rows (different configurations — NOT a progression)

| Cycle / build | Run / ID | Date | Config (input→output, preset) | Intervals / s | presents/s | Median / p95 / p99 / max ms | Slowest-1% FPS | GPU-active ms (median/mean) | Draws/frame (median) | Notes / verdict |
|---|---|---|---|---:|---:|---|---:|---:|---:|---|
| C2 (periodic summaries) | profile run | 14 Dec | 960×544→1080 DLSS K | 141 summaries | ~19.1 (median of summaries) | — | — | — | — | Historic C2 baseline; menu only validated in C2 report. Not a present-interval score (see C3 report note). |
| C3 | `223933` C2 control vs `224219` C3 | 14 Dec | 960×544→1080 K | 666/34.803 vs 642/34.419 | 19.14 vs 18.65 | 51.42/62.84/68.50/75.50 vs 51.96/67.01/78.31/614.09 | 14.03 vs 5.96 | 50.40 vs 50.90 | 5,120 vs 6,328 | PASS screening; +23.6% draws on C3; opposite content; no speedup |
| C3B | pair `235419` C3B vs `235846` C3 | 15 Dec | 960×544→1080 K | 741/34.837 vs 697/34.782 | 21.2708 vs 20.0390 | 46.93/56.28/59.89/67.62 vs 49.50/59.87/81.62/115.45 | 15.97 vs 11.22 | 45.66 vs 48.07 (med) | 5,821 vs 6,673 | C3B 12.77% fewer draws; startup hold 103 s vs 1 ms; no causal gain; not promoted |
| C5 Sprint | `SPRINT-PREVIEW` generic vs Sprint | 15 Dec | 960×544→1080 K | 2,775 vs 2,808 (120 s) | 23.1444 vs 23.4328 | 42.93/60.12/69.06/103.45 vs 42.06/54.87/59.97/97.96 | 13.42 vs 15.41 | 36.48 vs 38.77 (med) | 4,934 vs 4,843 | routes 19 apart, median separation 44 units→ no gain; 30 not reached |
| C5 integrated | `baseaa1` / `baseaa2` A/A | 15 Dec | same | 1,040 / 1,190 | 23.194 / 26.515 | 43.84/53.47/59.61/83.41 & 38.52/45.95/50.02/59.68 | 15.33 / 18.81 | 41.012 / 37.814 | 5,382 / 4,842.5 | **FAIL 1 ms repeatability**; no FPS claim |
| C5 Glide | `glideon1` vs `glideoff1` | 16 Dec | same | 2,855 vs 2,782 | 23.8157 vs 23.2007 | 41.77/52.13/60.02/73.75 vs 42.78/56.70/64.63/78.99 | 15.48 vs 14.89 | 38.556 vs 38.074 (mean) | 5,294.5 vs 6,147 | routes diverged before stick; no causal gain |
| C5 Tide 076 | `tidewalk1` / `tidewalk2` | 16 Dec | same | 2,790 / 3,080 | 23.2757 / 25.6786 | 42.50/56.24/64.45/88.00 & 38.70/50.95/58.10/69.93 | 14.30 / 16.28 | 37.50 / 35.24 (mean) | 5,743 / 4,928 | walk1 flagged 115 composed intervals; startup 88.5 s hold vs 2 ms; protected fallback |
| C6 Scope | moving1 / native1 | 16 Dec | per 120 s; moving 960×544 K; native DLAA | 2,857 / 2,007 | 23.8313 / 16.7488 | 41.4069/54.7069/62.6686/114.6489 & 59.7304/69.2345/74.705/92.7632 | 14.70 / 12.605 | 36.805 / 57.027 (mean GPU active) | 5,148? (not in row) | instrumented diagnostics; moving queue 33.055 ms incl. 15.817 graphics/13.021 compute/4.217 other, gaps 8.987 ms; native queue 54.810 ms |
| C6 Glint | `glintwalk1` | 16 Dec | 960×544 K | 3,024 | 25.2189 | 39.326/50.510/57.455/128.742 | 15.73 | 35.347 (mean) | — | diagnostic; all values 0x40800000 → zero path not eligible |
| C6 Ray | `raywalk1` | 16 Dec | 960×544 K | 2,866 | 23.9083 | 41.555/53.112/59.515/92.278 | 15.414 | 36.389 (mean) | — | nonzero replay → reject (32/32 mismatches) |
| C6 Seam | `seamwalk1` | 16 Dec | 960×544 K | 2,988 | 24.9154 | 39.211/54.729/61.152/69.532 | 15.545 | 33.754 (mean) | — | diagnostic; seams analysis |
| C6 Reef | `reefwalk2` | 16 Dec | 960×544 K | 2,872/119.9243s | 23.94845 | 41.462/54.330/60.443/77.968 | 15.627 | 36.048 (mean) | — | earlier quarter-cut +0.52 ms worse → reject |
| C6 Harbor | `harbor1` | 17 Dec | 960×544 K | 2,996 | 24.9783 | 39.478/53.206/60.937/76.786 | 15.59 | 37.292 (mean) | — | C6R-05 replay +5.81% slower → reject |
| C6 Route77 screen2 | `route77screen2` | 17 Dec | stock .7 motion harness | 1,800 samples/120 s (engine complete windows 2564/112.4039 = 22.8106) | 22.81 (engine windows) | — | — | — | 5,852 median poll | slower than Grove2 across grouping (22.77 vs 24.54, 8/8) → regression documentation |
| C6 Route77 warm | `route77warm1` | 18 Dec | same exe/path | 3,165/119.9134 | 26.3941 | 37.6518/51.5604/58.6103/81.8873 | 15.6871 | 33.337 mean | — | **not quality-matched: 0 comparable groups, level 4, null view warning** |
| C6 Cedar A1 (control) | `cedarA1` | 18 Dec | Tide 5-worker baseline | 2,834/119.8505 | 23.6461 | 41.7372/56.7153/65.694/82.7968 | 13.8984 | 37.5463 (mean) | 5,781.97 draws/2,211.08 dispatches | first DLSS 163.233 s; level 4 from 14.4 s; 1800/1800 over target |
| C6 Cedar B1 | `cedarB1` | 18 Dec | + 7 pixel-discard alternates | 2,880/119.8926 | 24.0215 | 40.9324/55.8697/63.7247/88.0852 | 14.7467 | 36.1667 | 5,503.40 / 2,442.15 | 0/180 near poses; 1744/1800 over target; unproven |
| C6 Cedar F1 | `cedarF1` | 18 Dec | 5 workers native compute (derived) | 3,145/119.8596 | 26.239 | 37.8429/49.9861/58.9325/82.6114 | 15.714 | 30.6158 | 4,396.70 / 2,533.39 | 0/1800 over target; route diverged before first stick; +45,747 compute lists vs 0 → no attribution |

## B. C4 series 42 detail (only because it is the only C4 gameplay evidence)

A = C3B remapped `df9e7b3e…`; B = C4 `02946d33…`; 60 s after first DLSS + 12 consecutive 1-s polls ≥3,000 draws/frame; PM 45 s; isolated data copies, shared warm cache.
| Run | Intervals | presents/s | median/p95/p99/max ms | slowest-1% | GPU-active md | draws (md) | prep ms | undisplayed |
|---|---:|---:|---|---:|---:|---:|---:|---:|
| A1 | 884 | 19.7099 | 51.06/63.67/74.54/86.35 | 12.72 | 49.43 | 6,698 | 17.2 | 0 |
| B1 | 1,229 | 27.3806 | 36.54/43.68/49.13/58.59 | 19.08 | 33.14 | 3,692 | 9.4 | 0 |
| B2 **flagged** | 917 | 20.4360 | 47.17/66.89/81.42/593.74 | 6.80 | 43.15 | 5,137.5 | 15.85 | 2 (idx 288–289) |
| A2 | 1,091 | 24.2978 | 40.24/55.01/65.98/141.38 | 11.88 | 39.13 | 3,980 | 13.1 | 0 |
B2 stall at idx 273: 593.743 ms present interval; two presents earlier 589.119 ms GPU-active, 609.715 ms display change; waited 519.3 ms to render start; nearest engine hitch 594.1 ms, 7,562 draws, 33.7 ms prep, 0.3 ms thin wait, 0 PSO/GPU wait; row GPU-active 52.496 ms; device 9% busy at 1,912 MHz; no matching system event in ±25 s → unresolved. B1 vs A1 +38.92% throughput with 44.88% fewer draws; B2 vs A2 −15.89% with 29.08% more → opposite; no causal speedup.

## C. C4 diagnostics series 40 (unscored; per-run mean/median mixed, see methodology)

| start | input | option | frames | draws | PM active ms | p95/p99 ms | queue ms | gap ms | lighting | phase 67 | DLSS |
|---|---|---|---:|---:|---:|---|---:|---:|---:|---:|---:|
|08:48:26|960×544|K tight|588|6,926|48.891|63.190/66.907|49.714|2.536|11.638|8.849|2.134|
|08:50:45|640×368|K tight|786|6,708|43.822|57.173/61.526|42.454|2.822|8.961|5.673|2.060|
|08:52:55|1280×720|K tight|729|4,667|48.741|61.623/67.330|46.374|2.857|14.756|3.879|2.186|
|08:54:58|1920×1080|K tight DLAA|513|5,243|70.267|83.307/87.686|67.524|3.173|26.149|7.307|2.321|
|08:57:03|960×544|K tight+ETW|726|4,072.5|43.818|53.395/57.631|39.631|2.371|10.600|6.699|2.126|
|08:59:05|960×544|K legacy+ETW|763|4,250.5|41.622|52.726/59.249|37.201|2.837|10.333|4.272|2.125|
|09:01:06|960×544|M tight|744|5,832|47.476|55.857/59.660|45.756|2.467|11.616|7.017|4.155|
Key observations: two nominal K controls (08:48, 08:57) differ by 5.073 ms PM active and 10.083 ms queue → content noise dominates single samples; unweighted scale fit: lighting +9.50 ms/Mpx, all compute-labelled +9.47, water scene +1.38, post +0.65, DLSS +0.13 (overlapping views — do not sum); 640×368 still 43.8 ms active; phase 67 between controls 8.849 vs 6.699; tiled-shadow two programs ≈1.48–1.51 ms; final-gather two ≈0.78–0.83 ms; composite 0.97–0.98 ms; RCAS 0.22–0.23 ms; copy-back 0.36–0.39 ms; depth twins 0.30–0.32 ms; AS after excluding query windows 0.659 ms/frame over 627 frames; RT trace-bearing replacements 0.554/0.477 ms.

## D. Memory & VRAM observations (C2–C6, various runs)

- C3: last 900-frame windows C2 5,030 MiB / C3 5,360 MiB vs budget 5,233 / target 5,069; at/over budget 0/19 samples; C3 pools 4,785 MiB + ~574 MiB outside. C3B: 5,314 vs 5,488 MiB; over target 900/900; at budget 279/900 vs 900/900; min headroom −114 vs −310 MiB; texture heaps 912→920/816→928 MiB; `no_room` 821 vs 754.
- C4 tight vs legacy (08:57 vs 08:59): Copies total 337.94 vs 777.94 MiB (retained slabs 128 vs 568; committed 209.94 both; live placed 106.95 vs 444.75 for useful 65.90 vs 67.10); WDDM discrete local median 4,886.6 vs 5,074.8 MiB (188.2 less), non-local 1,227.8 vs 1,229.4; engine summary 4,875 vs 5,029; budget 5,233; min headroom 349 vs 162. Alias heap 486 MiB at 960×544 vs 271 MiB unique title pages; 215 MiB is not free (alignment/overlap/formats).
- Scope moving1: card snapshot range 4,962–5,000 MiB (group 0) and 1,229–1,297 (group 1 shared limit); native1 5,328–5,386 vs 5,233 budget; overlap 1,210–1,214. Route77 screen2 vs Grove2: card median snapshots 4,980→5,212; 0→1,800/1,800 over target; copy pool 337→670 MiB; Route 450–452 live of 460 retained slabs.
- Preserved: the earlier arithmetic error claiming a 512 MB shader-heap cut reaches budget; corrected in C1 report.
- Route77 warm/cold: 26.3941/s warm with level 4 (all 2,700 looks over target, 177 at/above budget) and 0 comparable poses — not a VRAM/fps win.
- Cedar: all runs 1,800/1,800 over target in A; B 1,744/1,800; F1 0/1,800 level 0.

## E. Startup / loading / cache times

- C2: hybrid preload selection 996 ms; `pso_loaded=8,450`; DirectStorage 6,351 entries/785 MB read. C3: render hold 113.3 s cold vs 2 ms warm; shader hits 7,505/7,585, blobs 8,485. C3B: 103,002 ms hold vs 1 ms; 7,590/7,594 hits.
- C5 Tide tidewalk1/2: first DLSS 59–161 s; hold 88.5 s vs 2 ms; 8,528 cached creations; 7,666/7,639 shader hits, 0 misses. Glide on/off first DLSS 160.77 vs 57.91 s; hold 98.4 s vs 2 ms; 8 new PSO blobs in ON.
- C6 Scope: first evaluation 156.6 s (moving), 60.12 s (native); cumulative prep times (not additive) 2.14 s reads / 196.8 s compute / 29.6 s graphics / 556.9 s mesh (moving); 8528 cached creation calls.
- Clock: fresh executable path median 5.83 s (3.76–6.06) vs revisit 0.48 s (0.31–0.59) summed serial Pending::make; cohort A,A,B,B,A wall 115.342 / 17.407 / 118.990 / 17.194 / 16.105 s; user CPU 1268/188/1326/181/168 s; mesh creation dominates (467 s first vs ~20 s warm); warm compute still up to 1,065 ms per create despite cache hits.
- Route77: screen2 first DLSS +141.257 s, hold 79.242 s, 5,764 hits/1,889 misses; warm revisit first DLSS 59.523 s, hold 2 ms (driver warm); clock file cache growth 386,135,189 bytes.
- Cedar: first DLSS A 163.233 s, B 59.048 s, F1 41.106 s; startup PSO preflight 7 + 7 blobs; hold varies.
- C6-05 Harbor replay / residual synthetic: 1 GHz timestamp GCD 32/1024 ticks; median ready upload GPU time 31/626/1,483 µs at median/99th/max packet sizes (logical 12.7–13.0 GB/s); host sampling 1.2–1.24 ms per batch.
- Weave RCAS: direct/clone/tiled/packed/planar/single/vertical/quad means 221.184/222.272/198.256/198.544/198.960/210.432/227.568/292.992 µs; tiled won 64/64 real pairs (median −16.384 µs vs direct and clone).
- Microbenchmark values are isolated, not FPS (see methodology).

## F. Unresolved / flagged results (must not be cited as wins)

- C4 B2 593.74 ms stall (2 undisplayed presents) — cause unresolved.
- C5 Tide tidewalk1 115 composed-flip intervals at end.
- Route77 screen2 slower than Grove2 across phase grouping (descriptive regression); warm 26.39/s not comparable (0 close poses/groups, level 4 pressure; stderr null buffer view offset 31216 element 12 at +3.915 s).
- Cedar A/B/F1: no close poses/groups (0/180), divergent routes before first scripted stick, recurring null-UAV warning, suspension timeout.
- All gameplay builds: `title: ending (did not finish suspending in time)`; exit 0 does not prove save completion.
- No sustained 30 FPS on any configuration; no verified visual-parity claim for any experimental shader.

## G. BTHW.VI v1.0.44 Preview

No new gameplay benchmark. The only measured performance evidence remains the historical rows above (Tide fallback and stock v0.7.7 has no RTX 3050 gameplay row). BTHW.VI uses the verified Performance policy (Series S, 1080p, DLSS K, 0.5 scale, RCAS 0.30, mip −0.5, texture 1 level down, lazy+drawn preload, async compute, cap 60, FG off, stream budget 2400) as the default `run-performance.cmd`.
