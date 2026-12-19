# 1 · Test bench, automation and evidence

[Research index](README.md) · [Results atlas](results.md) · [Player guide](../../README.md)

We used three kinds of test because they answer different questions. A library test can catch incorrect offsets and ordering. A paired replay can show whether a particular dispatch writes the same bytes and takes less GPU time. Only a comparable gameplay run can show whether people actually receive frames sooner. When the three disagree, we keep the separate results.

## Test platform

| Component | Recorded configuration and why it matters |
|---|---|
| Host | Acer Aspire 7, Intel Core 7 240H, 6 performance + 4 efficiency cores, 16 threads, 24 GB RAM. Worker placement and simultaneous compilation can compete with submission. |
| GPU | NVIDIA GeForce RTX 3050 Laptop **6 GB**, PCI `10de:25ac`, GA107, 20 SMs, 32-lane waves, 96-bit GDDR6, 1.5 MiB L2. A 64-lane guest operation can need two host waves and shared communication. |
| OS / driver | Windows 11 x64 build 26200, hardware-accelerated GPU scheduling enabled, driver 621.47, page file present. Recorded DXGI budget 5,233 MiB and runtime target 5,069 MiB in the main experiments. Budgets change with other activity. |
| Graphics runtime | D3D12 Agility SDK 1.620, enhanced barriers, hardware capability probes for mesh support, tight alignment and Device15 byte-offset views. Debug-layer runs were separated from normal performance tests. |
| Build | Rust 1.98.1 MSVC x64, VS 2022 Build Tools, Windows SDK 10.0.26100, Clang/LLVM, DXC 1.10.2611.19. Locked offline Cargo dependencies, separate build targets and path remapping. The optimized executable is an unprofiled release build. |
| Automation | Windows CMD and PowerShell, Python 3.11 orchestration and independent parsers, PresentMon 2.6.1 application intervals, NVIDIA sensor polling near 1 Hz, runtime logs, GPU timestamp queries, targeted ETW/DxgKrnl traces. |

This is a single-machine study. A title's requested graphics value can be ignored, overridden, rejected by hardware, or changed by a fallback. We checked the actual render size, selected model, effect settings, device, queues and cache counters in each run where those records were available.

## How the test infrastructure fits together

```text
Pinned upstream + explicit changes + toolchain + SDK
                  │
                  ▼
     isolated build → unit tests → hardware checks → hashes
                  │
           independent input copies, one profile per arm
                  │
      ┌───────────┼────────────────────────┐
      ▼           ▼                        ▼
 startup probe   paired command replay   moving gameplay
 first/revisit   snapshots + timestamps  scripted input + pose
 cache counters  compare work + bytes    frames + sensors + logs
      └───────────┼────────────────────────┘
                  ▼
    independent checks → eligibility, errors, confounds → decision
```

### Build and isolation controls

1. Identify the upstream commit, source changes, selected features and exact toolchain. Hash the executable, debug symbols, input manifests, replacement files and test logs. Compare the staged runtime with the built one. A product name or version string is insufficient: two different bases used the preview version.
2. Use an exclusive work reservation for builds, bulk staging, intensive analysis and hardware use. Check workspace and volume health, remaining working space, linked paths and conflicting processes before starting. Each run has a unique output directory. Wait synchronously for children. An interrupted run stays failed until its owner and child processes are accounted for.
3. Keep original saves, storage, reference builds and caches outside writeable test inputs. Compare independent copies by hash. A junction is not a backup. Ledger hashes describe the inputs that existed then; missing old cache data cannot be recreated from a hash.
4. Schedule a quiet period for scored gameplay. Stop concurrent builds, analysis, recording, console scraping and unrelated GPU workloads. A diagnostic trace is its own run. Leave normal driver caches alone and record executable path, first visit, revisit, changed driver/build and cache state.
5. Run serial host tests with explicit Agility SDK exports. Count **passed, failed and ignored** separately. A device-only test in the ignored list needs a separate invocation. Follow host checks with short controlled hardware probes and only then play. [Exact Delta5 coverage](../optimized-build.md).

## The moving-run protocol

The protocol evolved. Earlier windows were about 35–45 seconds. Later walks used roughly 120 seconds of capture after warm-up. The following is the comparison standard; the [results atlas](results.md) records departures.

| Stage | What we recorded or required |
|---|---|
| Before launch | Same saved state, display, console model, output and internal sizes, frame cap, foreground state, input plan, effects, texture and population settings. Match cache policy and driver warmth independently. Keep FG off for the primary test. |
| Establish gameplay | Record launch, first observed DLSS evaluation, queue holds and first world load separately. C3–C4 waited 60 s after first DLSS and required 12 successive one-second polls at ≥3,000 draws/frame. Never admit a run because it happens to meet an FPS target. |
| Move | Replay a timed virtual-controller plan. Verify initial camera, seat and menu state. Sample pose about once a second. Check continuity and movement, e.g. ≥0.5 units per 5 s in at least 12 bins. Return both sticks to zero and release control. |
| Capture | Follow the intended process and a single swap chain. Retain present timestamps, present mode, display status, GPU active, CPU prep, draws, dispatches, waits, card budget/target and per-pool figures. Log utilization, clocks, watts and temperature. |
| Match | First repeat the **same** executable (A/A). A 1 ms repeatability threshold was used in C5. If that fails, fix the setup. For A/B, require near poses (≤0.5 s apart, ≤1 world unit, ≤10°) and comparable work (≤5% mean draw difference, also inspect dispatches, passes and dropped work). |
| Counterbalance | Alternate A/B/B/A and B/A/A/B blocks. Use disjoint matched windows and check shifts of the 5 s block boundaries. One shared route segment cannot be counted repeatedly. Report which arm went first. Keep failed runs visible. |
| Inspect | Check thin geometry, foliage, water, motion trails, depth, shadows and HUD at matched times. Inspect loading, first visits, cutscenes and repeated transitions. Flag null views, missing direct/indirect work and changes from independent to composed flip. |
| Close | Save in game, wait for completion, close normally, record suspension and outstanding work, then verify the expected progress by reloading an isolated copy. A structural file count is weaker than verifying the correct progress. |

### What the measurements mean

For valid application present intervals `tᵢ` in milliseconds, exclude the first event if its preceding timestamp predates capture. Keep long frames; count undisplayed events separately. For `N` observations:

```text
throughput (presents/s) = 1000 × N / sum(tᵢ)
p95 or p99              = sorted intervals at rank ceil(p × N), one-based
slowest 1% rate         = 1000 / mean(longest ceil(0.01 × N) intervals)
30 FPS budget           = 1000 / 30 = 33.333… ms
```

Example: 2,834 intervals over 119.8505 s gives **23.6461 presents/s** in Cedar A1. Its median interval of 41.7372 ms gives a different reciprocal; neither figure describes the slowest 1%, which averaged **13.8984 FPS** by the rule above. Report p50/p95/p99/max, slowest 1%, counts over 33.33/40/50/100 ms, hitches per minute and rolling 1/5/10-second floors where available.

| Instrument | Useful for | Frequent mistake |
|---|---|---|
| PresentMon application intervals | Application pacing, outliers, flip modes and displayed status | Calling every presented event a new rendered frame, especially with FG |
| Engine periodic lines | Identifying scene, rough rate, pending work and loss counters | Treating a median of periodic summaries as a continuous frame distribution |
| GPU-active time | GPU work attributed to a frame, mean or median as labelled | Adding it to frame time, or equating a CPU wait for GPU completion with time executing on the GPU |
| Queue timestamps and phase labels | Work between marked points, aggregated over complete windows | Adding overlapping views, assigning a mesh-plus-pixel label to one instruction, or assuming an idle span is recoverable |
| DXGI / WDDM / engine pools | Process budget, physical location and allocator behavior | Adding useful, placed, retained and committed bytes; confusing a board-level reading with process memory |
| Driver and CPU counters | Contention, worker concurrency, power and clock context | Summing overlapping worker durations as wall time or attributing a whole pre-call gap to the following function |

## How we tested shader and allocator changes

**Shader selection.** Start from a hot program measured in a moving scene. Resolve the exact pipeline state, not just the shader name. Validate bytecode, interface, bindings, sizes and device support. Use a clone of the original as a negative control for the cost of changing state.

**Replay.** Preserve inputs and indirect arguments. Record private copies of the relevant outputs, restore the same initial state before each arm and check the actual ordered GPU layouts. Time the command between GPU queries. Check all affected color, depth, stencil or buffer bytes. Record positive arguments that produced no writes separately. Keep mismatches, control drift, inactive work and unresolved timestamps in the report. [Grove](compiler.md#grove-why-command-order-mattered) showed why the preceding shader must also be balanced.

**Memory.** Check alignment tiers and reported allocation size, view endpoints, initialized padding, neighboring sentinels, partial uploads and copy/graphics queue fences. A successful allocation test does not establish that every future shader read remains inside the smaller range. [Berth](cycle-6.md#berth77-when-smaller-was-unsafe) stopped on that distinction.

**Automation failures count.** We kept the failed Grove layout pilot, a test feature that silently skipped seven cases, an incorrect timestamp-grid assumption and an analysis that truncated printed time. Correcting a parser or fixture requires repeating its controls before using its results. We did not turn a missing output into a zero error count.

### Minimal run sheet for a follow-up

```text
run / arm / order / build digest / path visit / driver / SDK:
input copies / profile / cache state / display / actual size / FG / effects:
first evaluation / startup drain / first controllable frame / warm-up:
capture seconds / valid events / undisplayed / presentation modes:
pose matches / movement bins / draws / dispatches / missing commands:
presents per second / p50 / p95 / p99 / max / slowest 1% / rolling floors:
CPU prep / submission / GPU active / power / clocks / temperatures:
DXGI target / over-target samples / pools / local and nonlocal usage:
visual checks / loading / save and reload / exit / exclusions / decision:
```

[Next: startup, missing objects and warm-cache stalls →](pipelines.md)
