<p align="center">
  <img src="assets/bthw-logo.png" alt="BTHW.VI — Build The Hard Way" width="520">
</p>

<p align="center">
  <img src="assets/buy-me-a-coffee.svg" alt="Buy me a coffee — buymeacoffee.com/kuldipsinht" width="240">
</p>

> ### ⚠️ Development notice
> Development is **temporarily paused** because of a lack of resources. If this build turns out to be genuinely useful to you and you'd like the work to continue, consider buying me a small coffee — small help from you can become a big help for the project, and it motivates further development:
> **[☕ buymeacoffee.com/kuldipsinht](https://buymeacoffee.com/kuldipsinht)**
> Support is completely optional, only if you find it worth it. Development will continue only if this preview is useful and supported.

# BTHW.VI v1.0.44 — Build The Hard Way

**Build The Hard Way** is an independent Windows x64 runtime package built on the open-source **VODKA 0.7.7** codebase (GPL-3.0-or-later, [skuza-oss/vodka](https://github.com/skuza-oss/vodka)) with its own brand, identity, self-contained `profile\`, plain CMD launchers and full engineering documentation. Website: **https://buildthehardway.org/**

Everything lives in this one folder — no installer, no background service, no account. Game files are **not** included (you supply your own installed copy).

## Quick start

1. Put the complete `BTHW.VI` folder anywhere on a local drive — keep the folder together.
2. **First time only:** run `set-game.cmd` and enter the full path to your `game_scarlett_master.exe` (or its `game` folder). The launchers also auto-detect `E:\Games\Grand Theft Auto VI\game\game_scarlett_master.exe`, a `game\` folder inside BTHW.VI, and `…\Games\Grand Theft Auto VI\game\` on E:/C:/D:/F:/G:. **No game files are bundled** — you must own an installed copy.
3. Double-click a launcher:

| Launcher | Upscaler | Render scale (→1920×1080) | Notes |
|---|---|---|---|
| `run-performance.cmd` | DLSS K | 0.50 → **960×544** | Lighter texture detail (1 level down), mip bias −0.5, lazy drawn preload. **Recommended default / verified target policy.** |
| `run-quality.cmd` | DLSS K | 0.667 → **1280×720** | Full textures. |
| `run-native.cmd` | DLSS 1:1 (DLAA) | 1.0 → **1920×1080** | Falls back to Quality if Series S render pools are unavailable. |
| `run-custom.cmd` | DLSS / FSR / XeSS / Native DLAA | 0.50 / 0.667 / 0.58 / 1.0 | Asks each run: upscaler, scale, **FSR 2× frame generation Y/N**. |

All launchers use: 1920×1080 output, Series S console model, stream budget 2400 MB, RCAS sharpening 0.30, frame cap 60, VSync off, async compute on, frame generation off unless chosen. Game path can also be set with `BTHW_GAME_EXE` (or legacy `VODKA_GAME_EXE`).

4. `profile\` (`data`: saves, settings.ini, storage · `cache`: shaders, pipelines, DirectStorage · `logs`) lives inside this folder. Nothing is written to `%LOCALAPPDATA%` or the game folder. **Your saved games and logs are personal data** — back up `profile\data` and remove `profile\` before sharing this folder publicly; `BTHW-SHA256.txt` and `.gitignore` exclude `profile\`.
5. In game: **F9** cycles the performance overlay (hidden → compact → detailed), **F10** opens the in-game settings, **Alt+Enter** toggles fullscreen.

> **Numbers to trust:** the F9 headline is **BASE FPS** — the title's real rendered frames. When frame generation runs, a separate **Presented** row shows the observed swap-chain rate (generated frames included). Never judge performance by the generated number; a 30 FPS base target was **not reached or claimed** in this release.

## Folder contents

```
vodka.exe                 BTHW.VI v1.0.44 runtime (VODKA 0.7.7 base + BTHW identity)
bthw-launch.cmd           core launcher: validates files, resolves game path, builds clean env, starts runtime
set-game.cmd              one-time helper: saves your game_scarlett_master.exe path to profile\game-exe.txt
run-performance.cmd       DLSS 0.50, lighter textures — the verified RTX 3050 profile (recommended)
run-quality.cmd           DLSS 0.667, full textures
run-native.cmd            DLSS 1:1 DLAA (falls back to Quality where pools are limited)
run-custom.cmd            ask: upscaler, render scale, FSR 2x frame generation yes/no
bindings.ini              keyboard/mouse bindings (loaded via LARP_MNK_BINDINGS)
profile\                  created on first launch: data (saves/settings/storage), cache, logs  [excluded from git]
D3D12\                    Microsoft Agility SDK 1.620 runtime (D3D12Core.dll + licences)
dlss\ fsr\ xess\ streamline\   publisher upscaler/FG runtimes (verified by scripts\get-runtimes.ps1)
SDL3.dll + sdl3-license.txt    gamepad runtime (extended pads)
shader-replace\           replacement shaders shipped with the runtime (183 active files)
scripts\get-runtimes.ps1  re-downloads & SHA-256/Authenticode-verifies publisher runtime files
licenses\                 D3D12MA licences + VI-Ultrawide credits
LICENSE                   GPL-3.0-or-later (upstream VODKA and this package)
docs\                     complete engineering knowledge base (history, architecture, benchmarks, experiments, research, decisions)
assets\                   logo + coffee badge for these docs
BTHW-SHA256.txt           SHA-256 of every file in this folder (excluding itself and profile\)
BTHW-README.txt           plain-text quick start for offline reading
.gitignore                keeps profile\, logs, caches, symbols and secrets out of any repository
.gitattributes            disables line-ending conversion so every file keeps its exact bytes (BTHW-SHA256.txt stays valid)
```

## Engineering documentation (`docs\`)

- [`docs/README.md`](docs/README.md) — master index: Cycle 1–6 history, architecture, experiment registry (including every rejected/vetoed/deferred idea and why), performance history + measurement rules, research (RTX 3050/Ampere facts), implementation registry, infrastructure/operations, decisions, evidence inventory, current BTHW.VI release record, limitations, maintenance.
- [`docs/releases/bthw44-preview.md`](docs/releases/bthw44-preview.md) — exact build identity, test counts, effective profile settings, included/excluded changes and remaining validation.
- [`docs/architecture/saves-and-game-path.md`](docs/architecture/saves-and-game-path.md) — save container format, what the saves merge did, and how the launcher finds the game.
- `docs/upstream\VODKA-0.7.7-*.md` — upstream VODKA 0.7.7 README/CHANGELOG/CONTRIBUTING kept verbatim for provenance and attribution.

## Engine & settings summary

- Runtime: VODKA 0.7.7 commit `6a4f304a73eb96a7ba3504a956ec93f4d6527614`, clean build + 12-file BTHW identity edit. Base architecture, caches and all mechanisms are stock v0.7.7 — **no experimental Cycle 1–6 optimisation is inside this binary** (no Delta queue modes, no Cedar pixel alternates, no Berth77, no compiler C6R patches, no MFG-Unlocker, no Tide Glide/Sprint/Stride PSO sets). Full reasoning in the docs.
- Overlay: stock v0.7.7 F9 panel with BTHW branding: `journal` dark-teal palette, title `BTHW.VI`, `BASE FPS`, observed-only `Presented`, `Upscaler` + `RR` only when last evaluation used Ray Reconstruction. `LARP_PANEL_SCALE` 75–200 %; themes `journal` (default), `ember`, `obsidian`, `paper`, `zinc`, `chalk`, `ink` via `LARP_OVERLAY_THEME`.
- Launchers set only real stock keys: `LARP_RESOLUTION`, `LARP_UPSCALER`, `LARP_UPSCALER_SCALE`, `LARP_FRAME_RATE`, `LARP_VSYNC`, `LARP_ASYNC_COMPUTE`, `LARP_SHARPENER`, `LARP_SHARPENING`, `LARP_TEXTURE_DETAIL`, `LARP_DLSS_PRESET`, `LARP_MIP_BIAS`, `LARP_LAZY_PIPELINES`, `LARP_LAZY_DRAWN_REPLAY`, `LARP_PRELOAD_NO_DEPTH`, `LARP_FRAME_GENERATION`, `LARP_FRAME_GENERATOR`, plus paths (`LARP_DATA_DIR`, `LARP_CACHE_DIR`, `LARP_SHADER_REPLACE`, `LARP_DLSS_PATH`, `LARP_FSR_PATH`, `LARP_XESS_PATH`, `LARP_STREAMLINE_DIR`, `LARP_MNK_BINDINGS`) and `LARP_LOG=info`, `NO_COLOR=1`. Command line: `vodka.exe run <game> --execute --console series-s --stream-budget 2400 -- -skipToIIS`.
- F10 opens the in-game menu (title `BTHW.VI / Settings`). `vodka.exe` may add the NVIDIA shader-heap profile bit on first use (admin prompt possible; `nvprofile` CLI documented upstream).

## Verification & trust

- Check `BTHW-SHA256.txt` against the downloaded files (the manifest covers every file except itself and `profile\`). The release is the **complete folder**.
- Publisher runtimes (D3D12, DLSS/RR, Streamline, FSR, XeSS, SDL3) are fetched/verified by `scripts\get-runtimes.ps1` from official publisher sources with pinned SHA-256 and Authenticode checks; their licences sit beside them and in `licenses\`. You are responsible for their terms.
- No game files, saves, caches, PDBs or private evidence are included in a public copy (the local working folder currently has your merged saves under `profile\` — remove `profile\` before sharing).

## Known limitations (read before judging performance)

- **Validation status:** build, unit/integration suites (GPU 1484/53 ignored, core 30, game 90, HLE 507/5 ignored, CLI 150/2 ignored, shader 290/7 ignored, shader_output 3/3), clean launcher print checks and a **menu-only** user launch (60 fps, 16.7 ms median, 18 draws/frame, 0 dropped draws) passed. **No world gameplay, visual, save-reload, stability or performance run of v1.0.44 exists yet**; no sustained 30 FPS claim. Historical benchmarks and every failure are documented in `docs\performance\` and `docs\experiments\`.
- The title logs a suspension timeout after closing on every build so far — exit 0 does not by itself prove a save completed. Let the game finish saving normally.
- `run-custom.cmd` needs interactive input; when piping answers use a redirected file (`run-custom.cmd < answers.txt`). `-skipToIIS` skips the intro (edit `bthw-launch.cmd` to remove).
- MFG-Unlocker is not included; native DLSS frame generation is unsupported on RTX 30 in Streamline; FSR 2× is the offered 2× option (cost/benefit unmeasured here).
- Tested only on the RTX 3050 6 GB Laptop / Core 7 240H / 24 GB / Windows 11 / driver 621.47 target. Other GPUs use conservative defaults; `run-quality`/`run-native` may need lower scale on 6 GB cards.
- First cold launch compiles many shaders/pipelines (can take minutes); `profile\cache` grows with use and regenerates if removed.

## Notice & optional support

Development is temporarily paused due to limited resources. If you find BTHW.VI useful and want the work to continue, a small optional coffee helps a lot: **https://buymeacoffee.com/kuldipsinht** — only if you find it worth it. Work will continue when this preview is useful and supported.

*Build The Hard Way — https://buildthehardway.org/* · GPL-3.0-or-later · Based on VODKA 0.7.7 by skuza-oss and contributors.
