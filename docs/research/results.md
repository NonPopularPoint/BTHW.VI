# 7 · Frame-time results and comparison limits

[Research index](README.md) · [How we measured](methods.md) · [Launch and cache results](pipelines.md) · [Chart data](figures.csv)

The tables retain historical run IDs, including failed controls and flagged outliers. **Each row describes one workload.** The final CMD policy has configuration checks, but no matched gameplay row yet. The historical measurements cannot be assigned to it.

## How to read the tables

`N` counts application intervals. `Rate` is presents per elapsed second. `p50`, `p95`, `p99` and `Max` are interval lengths in **milliseconds**, smaller is better. `1%` is the reciprocal of the average duration of the slowest 1%, in FPS, larger is better. `Active` is PresentMon GPU-active time in ms; the table specifies median or mean. The different populations make `1000/p99` and `1%` different metrics. Figures retain reported precision or are rounded for display.

Unless specified, the moving sessions below used 960×544 DLSS K to 1080p, frame generation off. Diagnostic observers can change the work. Early [C1–C2 periodic rows](cycles-1-4.md#what-the-early-gameplay-logs-showed) and [Route77 complete engine windows](cycle-6.md#stock-077-and-route77) belong to separate populations.

![Median and p99 application intervals in selected historical runs](tails.svg)

## C3 and C3B · short screens

GPU active and draws are medians. Each line covers approximately 35 seconds.

| Run | N | Rate | p50 | p95 | p99 | Max | 1% | Active | Draws |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| C2 control `223933` | 666 | 19.14 | 51.42 | 62.84 | 68.50 | 75.50 | 14.03 | 50.40 | 5,120 |
| C3 `224219` | 642 | 18.65 | 51.96 | 67.01 | 78.31 | 614.09 | 5.96 | 50.90 | 6,328 |
| C3B `235419` | 741 | 21.2708 | 46.93 | 56.28 | 59.89 | 67.62 | 15.97 | 45.66 | 5,821 |
| C3 `235846` | 697 | 20.0390 | 49.50 | 59.87 | 81.62 | 115.45 | 11.22 | 48.07 | 6,673 |

C3 submitted 23.6% more draws than the first control. C3B submitted 12.77% fewer than the later C3. The 614 ms maximum had a particularly large impact on the slowest 1% of a short sample. These are reasons to repeat a comparable route, not to drop the slow frame.

## C4 · series 42, A/B/B/A

A used the remapped C3B reference, B the C4 candidate. Isolated data copies, shared warm cache, 60 s after first DLSS plus a sustained draw-count check, then about 45 s of capture per arm. GPU active, draws and preparation are medians.

| Arm | N | Rate | p50 | p95 | p99 | Max | 1% | Active | Draws | Prep ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| A1 | 884 | 19.7099 | 51.06 | 63.67 | 74.54 | 86.35 | 12.72 | 49.43 | 6,698 | 17.2 |
| B1 | 1,229 | 27.3806 | 36.54 | 43.68 | 49.13 | 58.59 | 19.08 | 33.14 | 3,692 | 9.4 |
| B2 flagged | 917 | 20.4360 | 47.17 | 66.89 | 81.42 | 593.74 | 6.80 | 43.15 | 5,137.5 | 15.85 |
| A2 | 1,091 | 24.2978 | 40.24 | 55.01 | 65.98 | 141.38 | 11.88 | 39.13 | 3,980 | 13.1 |

**Why the first result was misleading.** B1 vs A1 showed +38.92% throughput alongside **44.88% fewer draws**. B2 vs A2 showed −15.89% with **29.08% more draws**. Counterbalancing exposed the reversal; it could not repair unequal content.

**B2 incident.** Interval 273 lasted 593.743 ms. Two presents earlier the GPU-active reading was 589.119 ms. The closest engine event was 594.1 ms with 7,562 draws, 33.7 ms preparation, 0.3 ms thin wait and zero reported PSO/GPU wait. Two presents were undisplayed at indices 288–289. No matching system event was found within ±25 seconds. We left the cause unresolved. This is an example of why a hitch should not automatically be called shader compilation.

## C5 · integrated builds and recipes

Active is median for the Sprint pair and mean for Glide and Tide. For the A/A pair we retain the reported active values without assigning a new aggregation. `baseaa` sessions are the two repeats of the same integrated executable. [Interpretation and isolated filter timings](cycle-5.md).

| Run | N | Rate | p50 | p95 | p99 | Max | 1% | Active | Draws |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `baseaa1` | 1,040 | 23.194 | 43.84 | 53.47 | 59.61 | 83.41 | 15.33 | 41.012 | 5,382 |
| `baseaa2` | 1,190 | 26.515 | 38.52 | 45.95 | 50.02 | 59.68 | 18.81 | 37.814 | 4,842.5 |
| Sprint generic | 2,775 | 23.1444 | 42.93 | 60.12 | 69.06 | 103.45 | 13.42 | 36.48 | 4,934 |
| Sprint enabled | 2,808 | 23.4328 | 42.06 | 54.87 | 59.97 | 97.96 | 15.41 | 38.77 | 4,843 |
| `glideon1` | 2,855 | 23.8157 | 41.77 | 52.13 | 60.02 | 73.75 | 15.48 | 38.556 | 5,294.5 |
| `glideoff1` | 2,782 | 23.2007 | 42.78 | 56.70 | 64.63 | 78.99 | 14.89 | 38.074 | 6,147 |
| `tidewalk1` | 2,790 | 23.2757 | 42.50 | 56.24 | 64.45 | 88.00 | 14.30 | 37.50 | 5,743 |
| `tidewalk2` | 3,080 | 25.6786 | 38.70 | 50.95 | 58.10 | 69.93 | 16.28 | 35.24 | 4,928 |

Tide walk 1 includes the 115 composed intervals. Both walks used a similar input plan but traveled different distances. The nominal 60 cap did not force a 60 FPS result.

## C6 · 120-second diagnostic and moving captures

Mean GPU active. Scope Native was 1920×1080 DLAA. Grove, Harbor and Ray included replay work. The state of the tested intervention is in the final column; for example, Glint's optimized branch never executed.

| Run | N | Rate | p50 | p95 | p99 | Max | 1% | Active | Qualification |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| `moving1` | 2,857 | 23.8313 | 41.407 | 54.707 | 62.669 | 114.649 | 14.70 | 36.805 | Scope, phase labels |
| `native1` | 2,007 | 16.7488 | 59.730 | 69.235 | 74.705 | 92.763 | 12.605 | 57.027 | Native, over budget |
| `glintwalk1` | 3,024 | 25.2189 | 39.326 | 50.510 | 57.455 | 128.742 | 15.73 | 35.347 | Fallback only |
| `raywalk1` | 2,866 | 23.9083 | 41.555 | 53.112 | 59.515 | 92.278 | 15.414 | 36.389 | Replay mismatches |
| `seamwalk1` | 2,988 | 24.9154 | 39.211 | 54.729 | 61.152 | 69.532 | 15.545 | 33.754 | Gap instrumentation |
| `reefwalk2` | 2,872 | 23.9485 | 41.462 | 54.330 | 60.443 | 77.968 | 15.627 | 36.048 | Quarter-cut lost |
| `harbor1` | 2,996 | 24.9783 | 39.478 | 53.206 | 60.937 | 76.786 | 15.59 | 37.292 | Exact replay, slower |
| `grovewalk1` | 2,975 | 24.8153 | 39.938 | 52.176 | 59.338 | 71.986 | 15.969 | 35.241 | No eligible replay |
| `grovewalk2` | 2,961 | 24.6978 | 39.921 | 53.683 | 60.574 | 113.091 | 15.184 | 35.544 | Timing order bias |
| `grovewalk3` | 3,120 | 26.0170 | 38.252 | 52.103 | 59.849 | 81.952 | 15.65 | 35.722 | Transition-balanced replay |
| `route77warm1` | 3,165 | 26.3941 | 37.652 | 51.560 | 58.610 | 81.887 | 15.687 | 33.337 | No comparable groups |
| `cedarA1` | 2,834 | 23.6461 | 41.737 | 56.715 | 65.694 | 82.797 | 13.898 | 37.546 | Reference, pressure 4 |
| `cedarB1` | 2,880 | 24.0215 | 40.932 | 55.870 | 63.725 | 88.085 | 14.747 | 36.167 | Unmatched pixel trial |
| `cedarF1` | 3,145 | 26.2390 | 37.843 | 49.986 | 58.933 | 82.611 | 15.714 | 30.616 | Different route and work |

### Did the typical rate describe the slow parts?

| Run | Intervals above 33⅓ ms | Above 40 ms | All intervals |
|---|---:|---:|---:|
| Glint | 2,617 | 1,356 | 3,024 |
| Ray | 2,628 | 1,716 | 2,866 |
| Harbor | 2,596 | 1,371 | 2,996 |
| Grove 1 | 2,615 | 1,466 | 2,975 |
| Grove 2 | 2,543 | 1,464 | 2,961 |
| Grove 3 | 2,406 | 1,215 | 3,120 |

Harbor's 119 complete fixed seconds ranged from 22 to 28 presents, median 25. Moving windows reached minima of 21, 22.8 and 23 presents/s for 1, 5 and 10 seconds respectively. The difference shows how aligning the window with the recording start can miss a dip. Grove 3 had no interval above 100 ms and still exceeded the 30 FPS budget on **77.1%** of intervals. Removing the worst stalls and reaching sustained 30 base FPS are separate problems.

## What the next comparison must establish

1. Repeat the exact packaged Performance setup against itself. Measure cold and warm startup separately and compare the same segment after loading. Check for missing work before accepting a rate.
2. Isolate guarded shadow retention and mask waiting, with memory and frame-time tails. Inspect fade transitions, motion artifacts and new areas. Keep settings, path and driver warmth equivalent between arms.
3. Counterbalance the final package, protected Tide 076 and correctly configured stock 0.7.7. Hold render size, effects and FG fixed. Report which poses and work levels actually matched. Vary worker count, Glide and Delta mode separately.
4. Verify save/reload, cutscenes and later visits. Test FG only after the base frame-rate comparison. Measure generated presentation, responsiveness and image quality independently.

[Back to the research index](README.md) · [Current build and test coverage](../optimized-build.md)
