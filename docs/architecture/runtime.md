# Runtime Architecture (actual code map)

Scope: BTHW.VI v1.0.44 runtime = clean upstream VODKA v0.7.7 (`trees\bthw44` @ `6a4f304`, upstream `skuza-oss/vodka`, GPL-3.0-or-later) + a small BTHW identity edit (12 files, see [`../releases/bthw44-preview.md`](../releases/bthw44-preview.md)). All mechanism below is upstream VODKA 0.7.7 architecture; Cycles 3–6 occasionally added guarded experiments in private trees that are **not** in this binary.

## Layers (workspace crates under `trees/bthw44\crates`, binary `apps/larp`)

- **`apps/larp`** — CLI `BTHW.VI` (`run`, `prepare-shaders`, `translate`, `config`, `nvprofile`, …). `run.rs`: loads the title PE via `larp-loader`, maps it in-process, resolves runtime folders, opens `shader-replace`, creates D3D12 caches, binds imports (HLE), applies profile/identity, launches the title on the host.
- **`larp-loader`** — PE parsing, image mapping, patching private copy, title DLL loading, import binding, crash reporting, load hooks (thread placement, watchdog heartbeat).
- **`larp-hle`** — Xbox/console API surface: kernel/file/time, D3D12X object calls forwarded to `larp-gpu`, GameInput (keyboard/mouse `bindings.ini`, scripted input, pads via XInput/SDL3), settings (`settings.ini`, F10 menu `settings\menu.rs`), xgamesave (storage/containers), xmem, display, DirectStorage, lifecycle (window, suspend), placement (core affinity/EcoQoS), spatial audio, XMA/Opus audio, networking stubs.
- **`larp-shader`** — GFX10 guest shader decode → SSA IR → rewrite rules (`emit/by_hash/*`, `emit/lower.rs`, `emit/opt.rs`, `emit/widen_tests.rs`) → Wave32/Wave64 handling (lane pairs, widened loads, strips) → promoted roots/descriptors → DXIL validation/codegen. Replacement sidecars: `shader-replace\<hash>.<stage>.dxil` + `.views/.interface/.cbvs/.srvs/.tsrvs/.tuavs`; loader validates bindings against `PSV0`.
- **`larp-gpu`** — the core layer: host D3D12 device/queues (`host.rs`, `queue.rs`, `queues.rs`, `barriers.rs`), command recording and translation (`draw.rs`, `list.rs`, `list\thin.rs`, `host\sendprep.rs`), descriptor management (`descriptor.rs`, `descriptor\host.rs`, `descriptor\stage.rs`), resource/heap/lifetime (`resource.rs`, `heaps.rs`, `poolheap.rs`, `ownedslab.rs`, `regions.rs`, `sparse.rs`, `staging.rs`, `watch.rs`), texturing/streaming (`mips.rs`, `texheap.rs`, `pager.rs`, `texevents.rs`, `watch.rs`), ray tracing (`rt.rs`, `bvh.rs`), reconstruction/FG integration (`dlss.rs`, `dlss\nr.rs`, `rr.rs`, `fsr.rs`, `ffx.rs`, `xess.rs`, `dlssfg.rs`, `fsrfg.rs`, `streamline.rs`, `xefg.rs`, `framewarp.rs`, `reflex.rs`, `sharpen.rs`), shader/pipeline caches (`shader_cache.rs`, `pipeline.rs`, `pipeline\{make,blobs,manifest,host,samplers,cache_hardware,compiler_guard,created}.rs`), presentation (`host.rs` `present`, `planes.rs`, `copyback.rs`), overlays (`overlay.rs`, `overlay\{font,perf,advisor,copy}.rs`), HDR, capture, telemetry/diagnostics (`cardmem.rs`, `cardzones.rs`, `hostmem.rs`, `stall.rs`, `shader_replace.rs`, `nvprofile.rs`, `vendor.rs`, `framewaits.rs`).
- **`larp-game`** — title-specific hooks/settings tables for the retail build (subrender, settings manager, GameInput/first-person, prompts); `larp-ultrawide` (VI-Ultrawide built-in, `LARP_ULTRAWIDE=1`); `larp-formats` (texture/BC formats); `larp-opus`, `larp-deflate`, `larp-pipeline`, `larp-pe`, `larp-tracy`, `larp-core` (config/logging/policy).

## Execution flow of one title frame (roughly)

1. Title calls D3D12X methods inlined in its code → `larp-gpu` detours forward to host objects (`host.rs`/`draw.rs`/`list.rs`).
2. Recording threads (default = `(logical frame threads/2).clamp(6,8)`; explicit `LARP_SUBRENDER_WORKERS` 6–8 adds threads, 5 keeps title's own) build host command lists (`list\thin.rs` fast path).
3. `Host::send` (`host.rs` `send_groups`/`prelude`/`dispatch`) splits groups, inserts preludes (copies, heap scatter, uploads, touch), waits on fences across the two host queues (`queues::GRAPHICS`/`COMPUTE`; true compute queue with `LARP_ASYNC_COMPUTE=1` default), signals fences, tracks flights (`FlightTouch`/`Touch`), retires stale resources.
4. Present path (`Host::present`): copies title texture to back buffer, planes (`planes::record` blended HUD/UI), overlay copies (`overlay::record`), optional Streamline/FSR FG frames, `Present(1/0, flags)` with tearing/VSync policy (`LARP_VSYNC`, `LARP_NO_TEARING`), frame meter and F9 metric sampling.
5. Pipelines: `pipeline::make` makes PSOs asynchronously in workers; draws wait for a pipeline when needed; `pipeline::blobs` caches driver PSO blobs; `pipeline::manifest` stores warm manifest for previously drawn graphics pipelines; `created.rs` stores `VICPSOS1`/`VICPSHD1` inventories and drawn/quad histories.
6. Reconstruction: DLSS (`dlss.rs`, NGX; `LARP_UPSCALER=dlss` + `LARP_UPSCALER_SCALE` → `scaled_size` with 16-px tile rounding, except DLAA at scale 1.0 with DLSS), FSR (`fsr.rs`/`ffx.rs`), XeSS (`xess.rs`); RR (`rr.rs`, `LARP_RR`), NR (`dlss\nr.rs`), Frame Generation (`dlssfg.rs` driving Streamline DLSS-G, FSR FG, XeSS FG via `xefg.rs`), RCAS/CAS sharpening (`sharpen.rs`), HDR (PQ/paper-white).
7. Title exit: lifecycle `end()` saves caches, terminates process; launcher log ends; runtime may print `title: ending (did not finish suspending in time)` (~1 s suspension timeout) — present in every build.

## Memory and residency model

- Host allocates D3D12 resources through `d3d12ma` shim (`hostmem.rs`, `heaps.rs`, `poolheap.rs`) with pools (Streamed, Textures, Copies, FedHeap, Geometry, RayTracing, Bind, FrameGen, Sharpen, RayReconstruction, Upload, ReadBack, Diagnostics, AliasPool); budgets from `cardmem.rs` (Xbox Series S/X pools, `--stream-budget`, `--card-budget`, DXGI budget/target; pressure levels 0–4; texture drops; compaction modes `LARP_COMPACT_TEXTURES`).
- Copy slabs (`ownedslab.rs`), alias heap (title tiled heap), BLAS compaction (`rt.rs`, `LARP_RT_COMPACT_PREBUILT` default on NVIDIA), replacement views (`byteviews.rs`, Device15 byte-offset SRVs), mip/stream pager (`mips.rs`, `pager.rs`, `texevents.rs`, `watch.rs`).
- Texture streaming skill: `LARP_TEXTURE_DETAIL` = full | 1 level down | 2 levels down; `LARP_MIP_BIAS` numeric / auto / auto-soft adds sampler bias; secondary sampler bias default on in v0.7.7.

## Caches and identity

- `LARP_CACHE_DIR\{images,shaders,dstorage,pipelines}`: translated shaders (VSH5, keyed by guest shader + translator source hash + settings/rules + variant/strips), guest shader inventory, PSO driver blobs (`VICBLOB1`), created/drawn/quad histories, DirectStorage decoded store (persistent plain-ZLIB + BCPack store; `LARP_DSTORAGE_CACHE_GB` cap 256 GiB default, floors on free space).
- `LARP_DATA_DIR\7952987A\{settings.ini,storage,…}`: title's persistent data/saves. `LARP_DATA_DIR`/`LARP_CACHE_DIR` defaults from `larp-core\config\config.rs`: portable `data`/`cache` beside exe if present, else `%LOCALAPPDATA%\BTHW.VI\1.0.44\{data,cache}` (BTHW edit; stock used `%LOCALAPPDATA%\larp`). In the BTHW.VI v1.0.44 CMD layout both are set to `R:\BTHW.VI\profile\{data,cache}`.
- Warm manifest identity: executable hash + translator settings + post-FX flags + replacements + sampler identity + loaded D3D12 modules + relevant `LARP_*` env (runtime-only keys excluded). Runtime-only knobs (overlay, FPS cap, workers, scheduler) do not invalidate PSOs.

## Known open runtime issues (documented, not solved)

- `title: ending (did not finish suspending in time)` on every run; save completion unproven from exit code (Watch analysis in experiment registry).
- A recurring pre-capture warning `null buffer view offset 31216 element 12` / count=0 UAV left null in Route77/Cedar/Tide runs; declared rendering concern, not proven harmful.
- Existing tests in C4/C5: quad mesh indirect max-count limits and packed/forced-pair shader variants rejected on safety/output.
