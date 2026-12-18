# Implementation Registry (what changed, why, where, status)

Status relative to **BTHW.VI v1.0.44 Preview** (`R:\BTHW.VI` = stock VODKA v0.7.7 `6a4f304` + BTHW identity edits). "In v1.0.44" = present in this binary (either upstream v0.7.7 or BTHW edit). Experiments from C1–C6 that are not in v0.7.7 are marked NOT IN v1.0.44. Source refs are in `R:\Vodka-C6\trees\bthw44` (v0.7.7) unless a cycle path is given.

## A. In BTHW.VI v1.0.44 (upstream v0.7.7 baseline)

| Feature | What / why | Where | Validation | Status |
|---|---|---|---|---|
| v0.7.7 CPU hot paths (Waves 1–3) | L1 StagedMemo, batched stripe snapshots, TransientTableCache, FlatBundleCache, BundleRecordCache, static-only Sent invalidation, thin-list short-circuit, ordered barrier coalescing, async compute overlap, single-flush CopyBatch/CardClock, adaptive sendprep splitting, clear-XMem skip, etc. | `crates\larp-gpu\src\{draw,list,list\thin,host,host\sendprep,heaps,copyback}.rs`; `crates\larp-hle\src\modules\xmem.rs` | stock77Build2 tests (GPU 1484/53i, shader 290, HLE 507, core/game/loader/ultrawide/formats/opus, key 10, compat 5, CLI 150), CHANGELOG 0.7.7 RTX 3070 evidence (not this card) | IN v1.0.44 (upstream) |
| 4 MiB copy slabs + reuse + zero-fill + fence-retired slots; isolated Geometry tile heaps; 32 MiB small-card heaps; sparse unmap; elastic pager shrink; Bind trim | Reduce VRAM fragmentation/waste vs 64 KiB slabs | `ownedslab.rs`, `heaps.rs`, `hostmem.rs`, `texheap.rs`, `pager.rs` | upstream tests; Route77 memory audits identified copy-pool/slab behavior; no direct 3050 gain measured for v1.0.44 | IN v1.0.44 (upstream) |
| DirectStorage plain-ZLIB persistent store + 8 GiB cap, BCPack store, free-space floor | Faster repeat loads / decode reuse | `crates\larp-hle\src\modules\dstorage\store.rs` | upstream tests; Route77 cache growth 386 MB | IN v1.0.44 (upstream) |
| DLSS RR/NGX paths, FSR, XeSS, FSR/DLSS/XeSS FG, Streamline, Frame Warp, Neural Rendering, Reflex | Reconstruction and FG integrations | `crates\larp-gpu\src\{dlss,rr,fsr,ffx,xess,dlssfg,fsrfg,streamline,xefg,framewarp,reflex,dlss\nr}.rs` | upstream tests; BTHW GPU/HLE suites; observed on RTX 3050 (DLSS works; native DLSS-G rejected) | IN v1.0.44 (upstream) |
| FP32/sampler bias: secondary sampler bias default on; `LARP_MIP_BIAS` numeric/auto/auto-soft; RCAS/CAS | Sharpness/quality vs cost | `mip_bias.rs`, `sharpen.rs` | upstream tests; C5/C6 timing; `LARP_SHARPEN_RCAS_TILE` default off | IN v1.0.44 (upstream) |
| Shader translator (0.7.5/0.7.6/0.7.7) and 183 shader-replace files | GFX10→DXIL, water shared include, pixel discard dedup, Wave32 fixes, etc. | `crates\larp-shader\src`, `shaders\replace\`, `shader-replace\` | stock77Build2 compat 5/5, goldens; BTHW build identical 183 active files | IN v1.0.44 (upstream) |
| Settings registry/env surface (`LARP_*` keys), F10 menu, F9 panel, perf alerts, advisor | Runtime controls used by the launcher/docs | `crates\larp-game\src\settings.rs`, `crates\larp-hle\src\settings*`, `overlay\*.rs` | upstream tests; BTHW tests | IN v1.0.44 (upstream) |
| `nvprofile::apply` NVIDIA shader-heap driver setting | Required profile bit on NVIDIA; writes driver DB (admin may be needed) | `crates\larp-gpu\src\nvprofile.rs` | upstream tests; no BTHW change | IN v1.0.44 (upstream; first run may prompt admin) |
| `prepare-shaders`, `translate`, `config`, `nvprofile` CLI commands | Offline preparation / diagnostics / exit codes | `apps\larp\src\{main,translate,report}.rs` | CLI tests 150/2i | IN v1.0.44 (upstream) |
| **BTHW identity** (see release record) | Branding, own dirs, journal palette, titles, honest FPS labels, user-facing strings | 12 files (list in [`../releases/bthw44-preview.md`](../releases/bthw44-preview.md)) | `bthw44Build4` tests; `bthw44Build5` suites; EXE token checks | IN v1.0.44 (BTHW) |

## B. BTHW.VI v1.0.44 packaging / launcher (new)

| Feature | What / why | Where | Validation | Status |
|---|---|---|---|---|
| One-folder CMD launcher layout | Plain C5-style; user rejected GUI | `R:\BTHW.VI\{bthw-launch.cmd,run-performance.cmd,run-quality.cmd,run-native.cmd,run-custom.cmd}`; builders `bthw44_pack1.ps1`, `bthw44_pack_finish1.ps1` | print-only env checks for 4 presets + custom arguments + piped custom prompt (1/2/Y); all 29 publisher files hash-matched; stage/plan tests of WPF only as archive | ACTIVE (v1.0.44 preview) |
| `profile\` self-contained data/cache/logs | No `%LOCALAPPDATA%`/junction; profile stays inside folder; first launch creates dirs | `bthw-launch.cmd` (`PROFILE=%~dp0profile`, `LARP_DATA_DIR`, `LARP_CACHE_DIR`); data path `profile\data\7952987A\settings.ini` auto-created by runtime | print checks show `LARP_DATA_DIR=R:\BTHW.VI\profile\data`; not yet launched | ACTIVE (preview) |
| `run-custom.cmd` interactive 3-question prompt | User request: minimal choices (upscaler, scale, FG yes/no) | `run-custom.cmd` | piped stdin answers 1/2/Y → `MODE=custom FG=fsr2x UPSCALER=dlss SCALE=0.6666666666666666`, env `LARP_FRAME_GENERATION=2x`, `LARP_FRAME_GENERATOR=fsr` | ACTIVE (preview) |
| `bindings.ini` + `LARP_MNK_BINDINGS` | Default keyboard/mouse layout | `bindings.ini`; `bthw-launch.cmd` | file copied from verified default; header env line verified in print output | ACTIVE (preview) |
| `scripts\get-runtimes.ps1` in package | Dependency fetch/verify into the folder | `scripts\get-runtimes.ps1` | ran during pack; downloaded missing licences/D3D12, verified 29/29 pins | ACTIVE (preview) |
| Docs knowledge base in `docs\` | Public engineering record inside package (user direction 18 Dec) | `docs\README.md` etc. | this validation pass | ACTIVE (preview) |

## C. Not in BTHW.VI v1.0.44 (C1–C6 experiments; archive only)

| Experiment / build | Mechanism | Evidence | Why not included |
|---|---|---|---|
| C1 `hwdiag` VRAM floor, compute-PSO release opt-in, memory trace | PSO admission/telemetry | `E:\Vodka\app-3050`; optimization.md | Superseded upstream (v0.7.7 has its own budgets/compaction) |
| C2 runtime discovery + `--profile rtx3050-6gb` | env/folder discovery, hybrid preload | `CYCLE2-BUILD-REPORT.md` | Superseded by upstream v0.7.7 discovery; BTHW launcher sets env explicitly |
| C3 compact retry, precise loss reporting | bounded re-probe, diagnostics | `cycle3` | Not merged (diagnostics/uncertain benefit) |
| C3B host-list iterator, scratch trim, diverse compaction, shadow forecast | CPU allocation, idle GPU scratch | `cycle3\b` | Not adopted; unmeasured causal gain |
| C4 tight placement, Device15 RGB32 views, record lead/loss forecast | memory backing reduction, descriptor fix | `cycle4` | Tide lineage; v0.7.7 has own slab/alias implementation; not benchmarked on 3050 for v1.0.44 |
| C5 Sprint/Stride/Forge/Glide tuned PSO sets | startup-armed exact-state PSO recipes | `cycle5`; Tide `LARP_GLIDE_DIR` | Not in v1.0.44; kept in protected Tide |
| C5 Tide native 0.7.6 integration | robust fallback with Glide optional | `R:\Vodka\app-3050-c5-tide` | Protected fallback, not shipped as BTHW |
| C6 compiler C6R-01/03/05/06/07 | shader translations | research patches | ABI/sidecar missing, live slower, or zero effect |
| C6 Relay/Carry, Beam pairing, Sprint/Stride micro-tunes | start-up replacement bodies | `cycle5/cycle6` | Rejected/slower/unsafe |
| C6 Reef quarter split, Seam telemetry | queue split analysis | `reefwalk2`, `seam1` | Worse presentation; telemetry only |
| C6 Sun/Ray/Glint/Prism/Latch | zero-path predication | `ray_check.py`, `glint1`, `latch1/2` | Live outputs mismatched; zero path never eligible |
| C6 Clock/Chime/Shoal/Breakwater/Tern/Facet/Harbor/Watch | startup/path/driver diagnostics, synthetic D3D12, suspension audit | `clock*`, `harbor1`, `watch` | Knowledge only |
| C6 Route77 (stock .7 + harness) | motion harness, clock, baseline | `route77screen2`, `match2b`, `warm1` | Documented regression; not used as v1.0.44 runtime (v1.0.44 uses stock .7 directly without harness) |
| C6 Berth77 | small-buffer alignment | `berth77*` | Enabled path vetoed (no lifetime proof) |
| C6 Cedar | pixel discard removal (`cedarBuild4`) | `cedarA1/B1/F1` | No matched poses/gain; WIP |
| C6 Delta5 | 5-worker two-queue overlap modes | `delta5Build2` | Experimental, synthetic only; not base |
| BTHW WPF launcher (`launcher-wpf`) | GUI prototype | `runs\bthw44LauncherSelftest2.json`, `bthw44UiSmoke1` | Rejected by user (web-like); archived; not shipped |
| Local stage `stage\bthw44b` (212 files) | launcher+runtime stage | `runs\bthw44StageVerify2\staged.json` | Superseded by `R:\BTHW.VI` CMD layout |

## D. How to reproduce / review / revert each
- **v0.7.7 baseline:** `R:\Vodka-C6\stock77_build2.py` (toolchain Rust 1.98.1, locked offline MSVC, DXC in `tools`, Agility SDK in `runs/witness1/D3D12`; tests + release; records `runs\stock77Build2\built.json`).
- **BTHW identity:** `bthw44_build1.py` / `bthw44_continue5.py` (same flow on `trees\bthw44` with changed 12-file dirty set; `runs\bthw44Build5\built.json`); revert by checking out `6a4f304` files.
- **BTHW CMD package:** `bthw44_pack1.ps1` -> `bthw44_pack_finish1.ps1` (copy runtime, 183 active shaders, D3D12, pinned publisher files from verified copy or get-runtimes, CMDs, README, manifest). To reproduce from scratch, re-run those scripts in a new destination (scripts refuse existing destinations).
- **Protected Tide fallback:** never modify; use `R:\Vodka\app-3050-c5-tide\run-rtx3050-6gb-*.cmd`.
- **Experiments:** each has its own tree under `R:\Vodka-C6\trees\<name>` with source pinned in `evidence\*source*.json`; private launch harnesses under `R:\Vodka-C6\*.py/.ps1` are gated by `hold.ps1` and require a noticed quiet window for gameplay. None should be re-run during production work without a new purpose.

## E. Reverting / disabling in shipped v1.0.44
- No experimental keys are set by the launchers; if you set `LARP_*` manually it can override profile defaults per the stock setting parser.
- To disable an individual setting: edit `bthw-launch.cmd` (launcher-side) or `profile\data\7952987A\settings.ini`. To return to pure upstream stock v0.7.7 behaviour use `R:\Vodka-C6\trees\stock77` build or run `vodka.exe` with env pointing to stock folders; BTHW identity remains in the binary text only.
