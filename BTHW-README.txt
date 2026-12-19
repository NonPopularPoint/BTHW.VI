BTHW.VI 1.0.44 Optimized Preview | Build The Hard Way
https://buildthehardway.org/
Project: https://github.com/NonPopularPoint/BTHW.VI

FIRST START - use run-performance.cmd
1. Keep this folder together on a writable Windows drive. You need your own
   installed game. The CMD launchers use Windows PowerShell 5.1.
2. Open set-game.cmd, paste the full path to game_scarlett_master.exe or its
   folder, and press Enter. Keep MicrosoftGame.config beside the game.
3. With other sessions closed, run run-performance.cmd. Leave the console
   open. Wait for pipeline compilation, including after pressing Start.
4. If the first visit stutters, let compilation finish. Save, close normally,
   wait for the process to exit, then restart once with the same CMD. Leave
   profile\cache in place. New areas and memory pressure can still hitch.
5. F9 shows BASE FPS, Presented and memory. F10 opens settings. Back up
   profile\data with the runtime closed. A close timeout has been observed;
   allow saving to finish before exiting.

Performance (960x544), Quality (1280x720) and Native (1920x1080 DLAA request)
use the same 1080p test profile apart from scale. Native can fall back to
Quality. Textures: one level down. Draw/crowds/traffic: 60/65/50 percent.
Motion blur and frame generation are off. A 60 FPS cap is not a guarantee.
run-custom.cmd offers texture detail, scale, effects and advanced controls.
If trails appear, check with frame generation off. A new mask can briefly
use an unmasked draw. BTHW_STRICT_QUADS=1 waits instead and can hitch.
prepare-shaders.cmd is optional. Its offline scan cannot prepare all linked
game states. Keep profile\logs for diagnosis. Session settings backups are
in profile\settings-backups. Personal data and caches stay private.

Open README.md for navigation or docs\research\README.md for experiments,
graphs, results and test methods. docs\optimized-build.md identifies the
Tide 076 + Delta5 runtime. Delta defaults to control. Matched tests pending.
Based on VODKA by skuza-oss and contributors. GPL-3.0-or-later; see LICENSE.

Development is temporarily paused because of a lack of resources.
Optional support: https://buymeacoffee.com/kuldipsinht
