# BTHW.VI v1.0.44 · Optimized Preview

**Start with [`run-performance.cmd`](run-performance.cmd).** On the RTX 3050 Laptop 6 GB, this is our recommended starting point for 1080p output. It renders at 960×544, uses DLSS preset K, and starts with frame generation off so you can judge real frame rate and motion clarity.

[Build The Hard Way](https://buildthehardway.org/) · [BTHW.VI on GitHub](https://github.com/NonPopularPoint/BTHW.VI) · [First launch](#first-launch) · [Stutter and restarts](#if-the-first-run-stutters) · [Graphics choices](#graphics-choices) · [Research & charts](#research-and-charts) · [Build record](docs/optimized-build.md)

### ⚠️ Development notice
> Development is **temporarily paused** because of a lack of resources. If this build turns out to be genuinely useful to you and you'd like the work to continue, consider buying me a small coffee — small help from you can become a big help for the project, and it motivates further development:
> **[☕ buymeacoffee.com/kuldipsinht](https://buymeacoffee.com/kuldipsinht)**
> Support is completely optional, only if you find it worth it. Development will continue only if this preview is useful and supported.

## First launch

1. **Use your own installed copy of the game.** Game files are not included. Keep the complete preview together in a writable local Windows folder. Use the same folder on later starts. Leave room for `profile\cache` to grow. The tested machine ran Windows 11 x64 with Direct3D 12 and NVIDIA driver 621.47. The CMDs use Windows PowerShell 5.1.
2. **Set the game path once.** Double-click [`set-game.cmd`](set-game.cmd). Paste the full path to `game_scarlett_master.exe`, or the folder containing it, and press Enter. Check the path it prints. It saves the choice in `profile\game-exe.txt`. Keep `MicrosoftGame.config` beside the game executable. If you move the game, run this step again.
3. **Close other runtime sessions.** Double-click [`run-performance.cmd`](run-performance.cmd). Use the CMD rather than starting `vodka.exe` directly: it sets the rendering options and points the runtime at the correct data and cache.
4. **Let compilation finish.** The first launch and the first load after pressing Start can take several minutes. A menu appearing does not mean the world is ready. Leave the console open and watch the compilation progress. The console also prints the log location.
5. Once in the world, use **F9** to check **BASE FPS** and memory, **F10** for runtime settings, and **Alt+Enter** to toggle window mode. Let the game finish saving before closing normally. A clean process exit alone does not prove the latest progress was saved.

**Optional before step 3:** with the runtime closed, run [`prepare-shaders.cmd`](prepare-shaders.cmd) once. It scans the installation and translates shaders and checks pipelines offline. Check the final skipped/error counts. This can take time and disk space. You still need a normal launch: the game supplies the actual combinations of shaders, formats and draw state.

## If the first run stutters

**Let compilation and loading finish, save normally, close the game, wait for the runtime to exit, then restart once with the same `run-performance.cmd`.** First visits can trigger work the cache has never seen. The next start can use compatible results and the history of what was drawn. Keep `profile\cache` and the installation path intact. Repeatedly closing during compilation can interrupt that work.

| What you see | What to do |
|---|---|
| Long first load, or brief hitches the first time you enter an area | Give it time to finish, then try the restart above. A new build, driver or changed screen effects may require more preparation. |
| Stutters continue on the second trip | Check F9 memory pressure. Test Performance with frame generation off and textures one level down. Full textures, higher render scales and generated frames can add pressure. A cache hit still requires a usable graphics pipeline in memory. |
| Trails or ghosting while moving | Begin with Performance or Quality, motion blur off and frame generation off. Compare the same camera movement. Generated frames can accentuate trails; they are not the only possible cause. |
| A fade briefly looks solid | The default can draw the unmasked base while a new fade mask is prepared. For strict masks, set `BTHW_STRICT_QUADS=1` in a CMD window before starting the same launcher. This may increase stalls. |
| Missing objects, a persistent freeze or repeated failed starts | Keep the two session logs from `profile\logs` and note the mode, scene, driver, whether this was a restart and the F9 reading. See the [log guide](docs/research/pipelines.md). |
| Missing DLL or invalid Direct3D SDK configuration | Check that the complete `D3D12\` and upscaler folders are beside `vodka.exe`. The [runtime helper](scripts/get-runtimes.ps1) lists publisher components and verification steps. |

## Graphics choices

| Double-click | Internal render request → 1920×1080 | Use it for |
|---|---|---|
| **[run-performance.cmd](run-performance.cmd)** | DLSS K, 0.50 → 960×544 | First launch and baseline testing on 6 GB |
| [run-quality.cmd](run-quality.cmd) | DLSS K, ⅔ → 1280×720 | More detail at higher GPU cost |
| [run-native.cmd](run-native.cmd) | DLSS 1:1 / DLAA → 1920×1080 | Native comparison; can fall back to Quality if Series S render pools are unavailable |
| [run-custom.cmd](run-custom.cmd) | DLSS, FSR, XeSS or native DLAA | Choose scale, texture detail, distance, crowds, traffic, blur, cap, sharpening, Reflex, FSR 2×, advanced quality and screen effects. Press Enter to accept each default. |

The three fixed launchers change **only the requested render scale**. All use the same historical test graphics choices, including one level lower textures, draw distance 60%, crowds 65%, traffic 50%, RCAS 0.30, mip bias −0.5, Reflex Boost, a 60 FPS cap, VSync off and frame generation off. [Full settings and trade-offs](docs/research/pipelines.md#the-test-profile).

F9 **Presented** can include generated frames. **BASE FPS** tracks the game's own frames. The cap is a limit, not a promised frame rate. Stable 30 base FPS and a matched improvement over stock VODKA 0.7.7 or Tide 076 have yet to be demonstrated on this package.

**Your profile:** back up `profile\data` while the game is closed. It contains settings, saves and storage. Per-launch INI overrides are temporary; the launcher keeps prior and session copies in `profile\settings-backups`. Environment-controlled options take precedence over F10 for that launch. Logs, backups and caches are local data.

## Research and charts

**[Open the complete research guide →](docs/research/README.md)** The guide follows six cycles of work, including negative results and the checks that changed our conclusions. Start with the question you care about:

| Question | Chapter |
|---|---|
| What hardware, tools and experiments did we run? How did we detect bad comparisons? | [Test bench, automation and measurement](docs/research/methods.md) |
| Why can the first launch take minutes? What did we do about missing draws and warm-cache hitches? | [Pipeline timeline, logs and restart evidence](docs/research/pipelines.md) |
| Why recommend Performance? Did smaller allocations and different shaders help? | [Cycles 1–4: setup, memory, rendering and scaling](docs/research/cycles-1-4.md) |
| Which tuned pipelines, texture and sharpening experiments worked? | [Cycle 5: Tide, shader trials and paired timings](docs/research/cycle-5.md) |
| Why did earlier queue submission, more aggressive allocation and some compiler changes fail? | [Cycle 6: scheduling and memory](docs/research/cycle-6.md) · [Compiler and GPU replay lab](docs/research/compiler.md) |
| Where are the frame times, 1% lows, failed controls and chart numbers? | [Results tables and graphs](docs/research/results.md) · [Chart data](docs/research/figures.csv) |
| What is in this exact executable? | [Build identity, tests, switches and remaining validation](docs/optimized-build.md) |

Independent Windows runtime based on **VODKA by skuza-oss and contributors**, with the Tide 076 integration and Delta5 code. [GPL-3.0-or-later](LICENSE) · [Upstream provenance](docs/upstream/VODKA-0.7.6-README.md) · [Third-party notices](licenses/) · [Local file manifest](BTHW-SHA256.txt). This is a local preview; distribution requires the corresponding modified source and a review of third-party assets.
