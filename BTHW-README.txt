BTHW.VI v1.0.44 - Build The Hard Way  (https://buildthehardway.org/)
===================================================================
NOTICE: Development is temporarily paused due to limited resources. If this build is
genuinely useful to you and you want the work to continue, consider buying a small
coffee - small help from you becomes a big help for the project:
  https://buymeacoffee.com/kuldipsinht  (optional, only if you find it worth it)
===================================================================
Self-contained one-folder public preview built on the open-source VODKA 0.7.7 runtime.

Double-click one of:
  run-performance.cmd   DLSS, 0.50 scale (960x544 at 1080p), lighter streaming/texture settings, cap 60   [recommended]
  run-quality.cmd       DLSS, 0.67 scale (1280x720 at 1080p), full textures
  run-native.cmd        DLSS 1:1 DLAA at 1080p (falls back to Quality if render pools are unavailable)
  run-custom.cmd        asks: upscaler (1 DLSS/2 FSR/3 XeSS/4 Native DLAA), render scale, frame generation 2x Y/N (FSR)
  set-game.cmd          one-time: enter the path of your game_scarlett_master.exe (game files are NOT included)
  bthw-launch.cmd       core launcher used by all of the above (mode, fg, upscaler, scale)

All use the same vodka.exe, 1920x1080 output, Series S console model, stream budget 2400 MB,
RCAS sharpening 0.30, cap 60, VSync off, frame generation off by default.
Game files are NOT included. BTHW.VI tries, in order: BTHW_GAME_EXE env, VODKA_GAME_EXE, profile\game-exe.txt (written by set-game.cmd),
  game\game_scarlett_master.exe (or game\game\...) inside this folder, then E:/C:/D:/F:/G:/Games/Grand Theft Auto VI/game/.
If not found, run set-game.cmd once and point it at your game_scarlett_master.exe.

Everything lives in this single folder:
  profile\data     saves, settings.ini and local storage (this local preview includes merged manual saves; delete profile\ before sharing)
  profile\cache    shader/pipeline caches (created on first launch)
  profile\logs     per-session logs
  shader-replace\  replacement shaders shipped with the runtime (183 active files)
  D3D12\, dlss\, fsr\, xess\, streamline\, SDL3.dll   publisher runtime files, all verified
  scripts\get-runtimes.ps1   re-downloads and SHA-256/Authenticode-verifies the publisher runtime files
  bindings.ini     keyboard/mouse bindings (mouse and keyboard support enabled by default)
  docs\            engineering knowledge base: history, architecture, benchmarks, experiments, research, decisions
  BTHW-SHA256.txt  SHA-256 of every file in this folder (excluding itself)

F9 in game: performance overlay (BASE FPS is the title's real rate; Presented is the displayed rate when FG is on).
F10: in-game settings. Alt+Enter toggles fullscreen.
Saves are under profile\data - back up before deleting anything.
The title logs a suspension timeout after close in every build so far; let the game finish saving normally.
No installer, no background launcher and no account needed. GPL-3.0-or-later; upstream VODKA 0.7.7 credit in LICENSE and docs\upstream.
MFG-Unlocker is not included. Supports DLSS, FSR, XeSS, Streamline, D3D12 and SDL3 runtimes.
Notice: development is being pushed forward temporarily with limited resources. Support is optional: https://buymeacoffee.com/kuldipsinht
