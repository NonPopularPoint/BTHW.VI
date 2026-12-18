# Launcher, Overlay, Configuration and Installation (current v1.0.44)

## Current launcher: plain CMD one-folder layout (ACTIVE, `R:\BTHW.VI`)

History: the first BTHW.VI launcher attempt was a WPF GUI (`trees\bthw44\launcher-wpf`, ~64 headless self-tests, hardware detection, profiles, JSON config with backup, dependency download, `--plan` output). It was rejected by the user as looking like a website. A second attempt (`trees\bthw44\stage\bthw44b`, 212 files) was likewise shelved. The current layout follows the C5 Tide style: one folder, plain CMDs, all publisher runtime files packed.

| File | Role |
|---|---|
| `bthw-launch.cmd <mode> <fg> <upscaler> <scale>` | core: validates args, verifies files (game exe via `BTHW_GAME_EXE`/`VODKA_GAME_EXE`/`profile\game-exe.txt`/`game\` in folder/drive scan; `vodka.exe`, `D3D12\D3D12Core.dll`, `shader-replace\002e93a6cc2aa355.compute.dxil`, upscaler DLL, FSR-FG DLL), cleans inherited `LARP_*`/VODKA test vars, sets paths + settings, refuses if a `vodka.exe` is running, creates `profile\logs`, launches `vodka.exe run "<game>" --execute --console series-s --stream-budget 2400 -- -skipToIIS`, logs to `profile\logs\bthw-<mode>-<fg>-<rand>.log`. `BTHW_PRINT_ONLY=1` prints resolved settings and exits before any launch. |
| `run-performance.cmd` | `bthw-launch.cmd performance` → DLSS K, scale 0.5, `TEXTURE_DETAIL=1 level down`, `MIP_BIAS=-0.5`, lazy pipelines + drawn replay, preload `drawn`, FG off. Any argument → exit 2. |
| `run-quality.cmd` | DLSS, scale 0.6666666666666666, full textures, FG off. |
| `run-native.cmd` | DLSS 1.0 DLAA at 1080p (runtime falls back to Quality if pools unavailable), full textures, FG off. |
| `set-game.cmd` | one-time helper: validates your `game_scarlett_master.exe` path (arg or prompt) and writes `profile\game-exe.txt`; no game files included |
| `run-custom.cmd` | Interactive `set /p`: upscaler (1 DLSS / 2 FSR / 3 XeSS / 4 Native DLAA), scale (1 0.5 / 2 0.6667 / 3 0.58), FG 2× Y/N (FSR). Calls `bthw-launch.cmd custom <fg> <ups> <scale>`. Piped input works when redirected from a file (`run-custom.cmd < answers.txt`); interactive `echo |` piping only answers the first prompt reliably. |
| `profile\` | data (saves/settings/storage; local preview has merged manual saves), cache (shaders, pipelines, dstorage), logs; created by launcher if missing. |

### Environment set by `bthw-launch.cmd` (only real stock v0.7.7 keys)
`LARP_DATA_DIR=%PROFILE%\data`, `LARP_CACHE_DIR=%PROFILE%\cache`, `LARP_SHADER_REPLACE=%~dp0shader-replace`, `LARP_DLSS_PATH=%~dp0dlss`, `LARP_FSR_PATH=%~dp0fsr`, `LARP_XESS_PATH=%~dp0xess`, `LARP_STREAMLINE_DIR=%~dp0streamline` (if `sl.interposer.dll` present), `LARP_MNK_BINDINGS=%~dp0bindings.ini`, `LARP_LOG=info`, `NO_COLOR=1`, `LARP_RESOLUTION=1920x1080`, `LARP_UPSCALER`, `LARP_UPSCALER_SCALE`, `LARP_FRAME_RATE=60`, `LARP_VSYNC=0`, `LARP_ASYNC_COMPUTE=1`, `LARP_SHARPENER=rcas`, `LARP_SHARPENING=0.3`, `LARP_DLSS_PRESET=K` (DLSS only), `LARP_TEXTURE_DETAIL` (full default; performance=1 level down), `LARP_MIP_BIAS=-0.5` (performance only), `LARP_LAZY_PIPELINES=1` + `LARP_LAZY_DRAWN_REPLAY=1` + `LARP_PRELOAD_NO_DEPTH=drawn` (performance only), `LARP_FRAME_GENERATION=2x` + `LARP_FRAME_GENERATOR=fsr` (FG=fsr2x only). No `LARP_MFG_UNLOCKER`, `LARP_C6_DELTA`, `LARP_RT_COMPACT_PREBUILT`, `KEEP_COMPUTE_PSO` or other removed/private keys.
Exit codes: 0 ok, 2 bad args/game missing/upscaler off with FG, 3 missing runtime file, 4 runtime already running.

## Overlay (stock v0.7.7 F9 panel, BTHW themes only — ACTIVE)

- `LARP_PERF_OVERLAY` = 0/off | mini/small/simple | 1/full (startup state); F9 cycles Off → Simple → Full. Two visible modes (compact/detailed) + hidden; no custom third mode, no position/opacity settings were implemented (the earlier "three modes/position/opacity" plan was cancelled by user direction to keep the stock overlay).
- Panel: top-left corner; `LARP_PANEL_SCALE` percent 75–200 (parsed `%` or factor), reserved at 100%.
- Rows (stock): title `BTHW.VI` (v1.0.44 / F9 right), large **BASE FPS** + frame ms, `Presented` row only when FG counters show generated frames (observed presents only; never the configured multiplier during re-arm/focus), `Upscaler` + preset (+ `RR` only when last DLSS eval was RR), `Render` sizes, frame-time bars, 1% / 0.1% low, longest, Limiter, GPU busy + copied MB/frame, CPU process/PC + busiest thread, RAM, VRAM used/target/DXGI budget + per-pool memory rows, shared memory, Frame Warp rows if active, pipeline counts, 1% low compact mode. Sampling is 4 Hz on the overlay worker; while hidden each present does one atomic read.
- Palette: default `journal` (dark teal ink, warm paper text, terracotta/teal stripe); `ember`, `obsidian`, `paper`, `zinc`, `chalk`, `ink` still parse via `LARP_OVERLAY_THEME`; `journal;fg=#xxxxxx` token overrides work; non-ASCII tokens guard.
- F10 settings menu title `BTHW.VI / Settings`; F9 = perf HUD; F11 = perf alerts (stock).

## Runtime identity in BTHW.VI v1.0.44

`apps\larp\src\main.rs`: `about` = "Build The Hard Way | BTHW.VI, based on VODKA 0.7.7 (GPL-3.0-or-later)", name `BTHW.VI`, version `1.0.44`; `BTHW-BUILD-ID` marker + upstream `VODKA-BUILD-ID` retained; startup log `BTHW.VI build` with upstream provenance. `crates\larp-core\src\config.rs`: defaults `%LOCALAPPDATA%\BTHW.VI\1.0.44\{data,cache}` (portable beside-exe still honoured). User-facing messages renamed in `host.rs`, `shader_replace.rs`, `streamline.rs`; window class/title `BTHW.VI`; caption suffix `| BTHW.VI …`. `config` / docs / launchers use `vodka.exe` as the binary filename (upstream tooling and `samples` depend on it).

## Installation and dependencies (public package `R:\BTHW.VI`)

- Required: `vodka.exe`; `D3D12\D3D12Core.dll` (Agility SDK 1.620.2; binary exports `D3D12SDKVersion=620` / `D3D12SDKPath=".\D3D12\"`); `shader-replace\` 183 active shader files (sources: `shaders\replace\*.hlsl` + sidecars, compiled by build.rs DXC; 14 retired extras excluded via `retired_shaders.rs`).
- Optional upscalers: `dlss\nvngx_dlss.dll` (+ `nvngx_dlssd.dll` for RR, `nvngx_latewarp.dll` for Frame Warp), `fsr\amd_fidelityfx_{loader,upscaler,framegeneration}_dx12.dll`, `xess\{libxess,libxess_fg,libxell}.dll`, `streamline\{sl.interposer,sl.common,sl.dlss_g,sl.reflex,sl.pcl,nvngx_dlssg}.dll`, `SDL3.dll`.
- `scripts\get-runtimes.ps1`: downloads from publisher URLs (Microsoft NuGet, NVIDIA DLSS/Streamline GitHub, AMD GPUOpen, Intel XeSS, libsdl) into this folder; verifies pinned SHA-256 for archive + every file, Authenticode signer on DLLs (Microsoft/NVIDIA/AMD/Intel), atomic replace. Components: D3D12, DLSS, DLSSRR, DLSSLATEWARP, DLSSINT8, Streamline, MFG (not bundled/used by BTHW.VI), FSR, XeSS, SDL3. Licences saved beside binaries.
- `bindings.ini`: keyboard/mouse map (upstream default copy; read via `LARP_MNK_BINDINGS`).
- Third-party licenses: `licenses\D3D12MA-LICENSE.txt`, `D3D12MA-NOTICES.txt`, `VI-Ultrawide-CREDITS.txt`, per-runtime `LICENSE*`/`license*.txt` from get-runtimes, `LICENSE` (GPL-3.0), `docs\upstream\VODKA-0.7.7-*.md`.
- Local preview data in this folder: `docs\` (this knowledge base), `BTHW-SHA256.txt`, `BTHW-README.txt`.

## Recovery / rollback / removal

- Rollback to the protected Tide fallback: `R:\Vodka\app-3050-c5-tide\run-rtx3050-6gb-{performance,quality,native}.cmd` (separate profile). BTHW.VI never modifies it.
- Repair: delete nothing; run `scripts\get-runtimes.ps1` to refetch/verify missing runtime files; `BTHW-SHA256.txt` lists every file for comparison.
- Remove: the folder is self-contained. Back up `profile\data` first, then delete the folder. No registry, driver profile or `%LOCALAPPDATA%` data is written.
- Reset settings: delete or edit `profile\data\7952987A\settings.ini` (runtime writes defaults on next launch); cache can be removed by deleting `profile\cache` (it regenerates).
- `vodka.exe` may write its own NVIDIA driver profile setting the first time (shader-heap bit; `nvprofile::apply`, admin-rights path documented upstream). Manual removal via Profile Inspector or driver settings.

## Superseded WPF launcher prototype (archive only)

`trees\bthw44\launcher-wpf` (BthwLauncher.csproj, App.xaml(.cs), Config.cs, Hardware.cs, RuntimePlan.cs, SelfTest.cs, Print.cs, MainWindow.xaml(.cs), app.manifest): independent WPF .NET 10 app; hardware detection (registry GPU vendor/device/VRAM/driver 621.47 mapping, CPU cores via GetLogicalProcessorInformationEx, RAM, OS build, display, HAGS); verified target = RTX 3050 6GB `10de:25ac`; profiles Performance/Balanced/Quality/Fidelity/Native/Custom mapped to real stock v0.7.7 env; JSON config `%LOCALAPPDATA%\BTHW.VI\1.0.44\launcher-config.json` with BOM tolerance, `.bak` backup, atomic `File.Replace`, corrupt-primary recovery, reparse-point refusal, `BTHW_LAUNCHER_HOME` override; dependency list and `get-runtimes.ps1` invocation; `--selftest` 64/64 checks passed (`runs\bthw44LauncherSelftest2.json`), UI smoke passed, real `--plan` output produced, D3D12+SDL3 download test passed. Not shipped for v1.0.44; do not revive as "website-style" UI without a new user request.
