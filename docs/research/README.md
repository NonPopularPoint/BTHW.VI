# Research Knowledge Base

Raw research records: `R:\Vodka-C6-Research\CYCLE6-RESEARCH.md` (693 lines + addendum), `R:\Vodka-C6-Research\{patches,candidates,evidence,scripts}`; C5 research files under `E:\Vodka\cycle5\refs` (15 literature/implementation sources: TinyLFU/Caffeine, GreedyDual-Size, Linux page generations, LLVM, NIR, Cycles, wavefront rendering, build systems, deferred lighting, locality, DirectStorage, RTX docs, etc.) and `E:\Vodka\research-sdk\` (D3D12MemoryAllocator, DirectX-Graphics-Samples, DLSS, FidelityFX-SDK, flip, NRD, NVAPI, Streamline). Team hypotheses below are labelled as hypotheses unless backed by a cited measurement.

## 1. RTX 3050 Laptop 6 GB (Ampere GA107, `10de:25ac`) — established facts
- Ampere compute capability 8.6, Wave32 min/max 32, 20 SMs, 65,536 regs/SM, 1.5 MiB L2, 96-bit bus; 6,144 MiB physical, ~6,001 MiB adapter reported, DXGI budget ~5,233 MiB / target ~5,069 MiB (not fixed). PCIe max Gen4 x16, observed load Gen4 x8 (link width fluctuates). Driver 621.47 (Windows 32.0.16.2147; `62147` → 621.47 mapping).
- Native DLSS Frame Generation (Streamline `sl.dlss_g`) **rejected on this card**; FSR 2× runtime-reported available; XeSS available; MFG-Unlocker 1.7.3 is third-party and unverified (excluded from BTHW.VI).
- Observed: GPU-bound at ~98–99% util, 1,892–1,912 MHz, 62–66 W, 75–77 °C under load; two nominal same-config controls differ by 5 ms GPU-active / 10 ms queue → workload/sample noise; no proven SM occupancy/spill/cache-counter conclusion (no Nsight gameplay trace obtained; PIX data historical only).
- Tuned shadow states discovered in the game's own drawn history: 11 base keys in four families, `graphics_no_depth` (no colour targets, D16 depth, back-face culling, bias 0, slope biases 1.8125, 2.084375, 2.265625; later saw them in normal history). Never merge slope biases (changes depth results).

## 2. Rendering cost picture (C4–C6 diagnostics; instrumented, not scores)
- Lighting is the largest single phase (≈10.6–11.6 ms/frame at 960×544 K; +~9.5 ms per input megapixel unweighted fit); phase 67 (vehicle/character mesh work) 6.7–8.85 ms and varies with content; grass/trees ~2–4 ms; water scene ~2.1; post ~4.5–5.3 incl. DLSS ~2.1–2.4; HUD 0.48. Native DLAA raises everything ~1.5×.
- Trees/foliage leaders (mesh+pixel pairs): `adc5/64ea` 1.365 (moving) 1.816 (native), `89a6/6539` 1.032/0.862, `a6a6/43fc` 0.944/1.275, `df4b/d9fc` 0.878/2.009; compute `34fb` 0.972 native; `da22/d4f7` 0.939; water `5772` 0.559; `a53a` 0.437–0.528.
- Copy-back 0.36–0.39 ms, depth twins 0.30–0.32, composite 0.97–0.98, RCAS 0.22–0.23, tiled-shadow pair ~1.48–1.51, final-gather pair 0.78–0.83, trace-bearing replacements 0.55/0.48, acceleration-structure 0.66 ms/frame (one window).
- Queue gaps: unsent ~7.0 ms (moving) / 3.35 (native) of which before `Host::submit` ~4.69 ms; sendprep splits 2.0–4.1 ms early lead — not savings; readback vetoes frequent (817/84/276/0/188/88 events).
- Native DLAA also increases allocation/reconstruction footprint; it is not a free quality mode.

## 3. Shader translation / compiler research (all unapproved unless stated)
- **C6R-01**: reciprocal fast-math/FMax denominator elimination → rejected: 44/44 staged additions lacked loader-required promoted binding declarations; quotient GPU check (134,217,728 finite-normal pairs) identical between arms but 13.21% one ULP from exact nearest in both.
- **C6R-03**: exact-address guarded widening of shared-view-clamped scalar loads → 37/128 top hot shaders changed, +309 wide loads across 33 windows/64 blocks, ABI/DXV 64/64, 300 tests passed/7 ignored (feature-gated); unapproved.
- **C6R-05**: NVIDIA-gated exact reciprocal rounding at final residual only → 27/128 shaders, all 2^32 bit patterns checked (≤1 ULP raw errors corrected vs integer nearest-even); live replay (Harbor `a53a`) equal outputs 96/96 but +21.95 µs (+5.81%) slower, 45/48 → rejected for the target.
- **C6R-06**: i64 truncation sinking → 9/128 shaders, all live i64 eliminated, ABI/DXV 9/9; unapproved.
- **C6R-07**: lane CSE broad version unsafe under divergence; corrected same-block version changed 0/128 → dropped.
- Union of corrected testable C6R-03 v2 + 05 + 06 v2 = 64/128 shaders (DXV/ABI 64/64; not 77 — old 77 included C6R-07).
- Dead ends preserved: sparse/raw widening (upstream PR #142 broke auto-exposure; prefix-only kept), discard hoisting (unsafe across convergent ops), loop-invariant raw-load hoisting (only 34 header loads across 9 shaders, register pressure risk), same-block duplicate pure calls (none in 8 dumped hot IRs).
- Verified shadow/foliage candidate pairs from C5–C6 (offline validated but not adopted): indexed material selection `b829e5e9…` 80.78→62.63 µs; mesh direct-export `f92539bc…` 369.97→261.22 µs and `a81bc792…` 78.85→67.01 µs (Sprint); Stride 8 keys GPU-active −0.42 ms not delivered; Glide 8 blobs no causal gain; Relay carry rejected; Weave tiled RCAS −16.4 µs (existing opt-in `LARP_SHARPEN_RCAS_TILE`, still off by default).
- Replacement validation: any changed shader body in a published `shader-replace` file needs matching `.views/.interface/.cbvs/.srvs/.tsrvs/.tuavs`; loader `shader_replace.rs::missing_promotion` refuses raw body swaps. `nvidia-od/191ecaed66eea3b1.compute.dxil` is a separate -Od Blackwell variant.

## 4. Memory/VRAM and storage research
- Copy slabs in v0.7.7: 4 MiB producer-segregated slots with GPU zero-fill on reuse, fence-retired, dynamic Bind spare caps (32 MiB on tight cards). Earlier 64 KiB rounding wasted per-resource alignment (Route77 vs Grove2: copy pool 670 vs 337 MiB, tight 8 KiB paths in Grove2). C4 tight placement −440 MiB pool (single pair).
- Geometry tiles: isolated 16 MiB tile heaps, 32 MiB small-card heaps, 0.5 s over-budget unmapped sparse tiles, elastic pager shrink (v0.7.7).
- BLAS compaction on NVIDIA default (v0.7.7), 64/256 candidates normally/above target, transient double backing; RT slabs 4 MiB; not free: must keep old/new alive through landing.
- Tiled alias heap at 960×544: 486 MiB heap vs 271 MiB unique title pages → 215 MiB not free (alignment, partial overlaps, formats, retained alias contents).
- DStorage store (v0.7.7): format-1 plain-file ZLIB records ≥16 KiB, 8 GiB cap (`LARP_DSTORAGE_ZLIB_CAP_MB`), BCPack 256 GiB cap (`LARP_DSTORAGE_CACHE_GB`), free floor 4 GiB (`LARP_KEEP_MIN_FREE_MB`). Route77 screen2 DirectStorage added 5.55 GiB; warm .7 cache 9.6 GiB.
- Paging/trace: no NumBytesToTrim requests seen; reading card usage above budget does not prove paging.
- Mip-copy layer 0.238 ms/frame → not an FPS lever; Ember retention no extra hits.

## 5. Queue/scheduling research
- True compute queue via `LARP_ASYNC_COMPUTE=1` default; five vs six recording threads: 6 workers disables the title's own async-compute switch (title `subrender.rs` writes 0 to `g_rdev_async_compute_enabled_q` when >5); `LARP_SUBRENDER_WORKERS=5` leaves switch intact; Delta5 explores a separate upload fence and covered-wait shortcuts but unvalidated.
- v0.7.7 adaptive sendprep splitting (LIVE, weight 512 ≤16 effective frame threads, parts 2 ≤12 else 3), single-flush `CopyBatch`/`CardClock`, ordered mixed barrier coalescing.
- Queue gaps not savings; thread waits overlap; never subtract a queue-window mean from PM median.

## 6. Reconstruction / frame generation research
- Series S Auto → Quality (1280×720 at 1080p); Performance 960×544; Native DLAA 1.0 only with DLSS and supported outputs (≤1440p) or Series X; otherwise fallback to Quality.
- FSR 2× FG: one generated frame per title frame, heavy VRAM; base and presented rates separate; native DLSS-G unavailable on RTX 30 (Streamline), MFG-Unlocker third-party.
- GLIDE/Route77 tests confirm `LARP_DLSS_PRESET=K` is the default tested preset; M cost was 4.16 vs K 2.13 ms in one diagnostic but no image equivalence.
- `LARP_DLSS_KEEP_SR` default releases DLSS SR after 3 s of clean RR under 10 GiB DXGI budget / <1 GiB free to avoid VRAM spill.

## 7. External references on disk
`E:\Vodka\cycle5\refs\*.txt` (spec, barriers, waves, mesh-shaders, meshopt, async-compute-and-overlap, descriptors, intrinsics, shaders, synchronization, index.json), `E:\Vodka\research-sdk\*` (NVAPI headers, Streamline, DLSS, FidelityFX, NRD, D3D12MA, DirectX samples, flip, libxess etc.), `R:\Vodka-C6-Research\keys_*.txt|tsv`, `R:\Vodka-C6\runs\stock77Assets1\published` (183 assets), upstream READMEs/CHANGELOGs at `E:\Vodka\vodka-0.7.5`, `0.7.6` and `R:\vodka-0.7.7`/`R:\Vodka-C6\trees\stock77`.
