## Saves (`profile\data\7952987A`)

- **Where saves live:** `profile\data\7952987A\saves\0009000000000001\<guid>\<container>~<hash>\v<N>\{0,1,manifest,blobs}`. The runtime treats the **highest complete `v<N>`** of each container as the current save; older versions are pruned on write. `profile\data\7952987A\settings.ini` holds settings; `storage\` holds persistent local storage (cloud/settings blobs).
- **Merged manual saves (18 Dec):** the four manual profiles used across VODKA/C1–C5 — `%LOCALAPPDATA%\larp` (C1/C2 direct), `%APPDATA%\app.skuza.vodka` (VODKA launcher), `%LOCALAPPDATA%\Vodka-C5-Sprint-4401cac` (C5 Sprint) and `R:\Vodka\profiles\Vodka-C5-Tide-076-1` (C5 Tide) — were merged per container: for each of 15 containers the **newest content** (latest mtime, then highest version) was copied into `R:\BTHW.VI\profile\data\7952987A\saves`, one chosen version per container. Original profiles were not modified. `storage` was taken from the VODKA launcher/C5 lineage (12 files, identical in Roaming/Sprint/Tide).
- **Record:** `R:\BTHW.VI\profile\data-save-merge.json` lists chosen versions, sources, mtimes, blob counts and bytes. Validated 15/15 containers against the runtime layout rules (FNV-1a folder hash, manifest container-name match, blob indices, single version per container, blobs count file where present).
- **New user:** no saves are included. `profile\data\...\saves` is created empty on first launch. To import saves: copy a `0009000000000001` tree into `profile\data\7952987A\saves\` (keep `v<N>` folder names and same container folder). The game's own save backups (`saves-backup-*` in old profiles) were **not** copied.
- **Privacy:** saves are the user's personal game data. They are excluded from `BTHW-SHA256.txt` and must never be packed into a public release; delete `profile\` (after backing up saves) before sharing the folder.

## Game files and how a new user launches

- BTHW.VI does **not** include game files. The player must own an installed copy of the game (`game_scarlett_master.exe` + its data folder, ~209 GiB locally).
- `bthw-launch.cmd` resolves the game in this order: `BTHW_GAME_EXE` env → `VODKA_GAME_EXE` env (legacy) → saved `profile\game-exe.txt` → `game\game_scarlett_master.exe` or `game\game\game_scarlett_master.exe` inside the BTHW.VI folder (a user-supplied portable copy) → drive scan `E: C: D: F: G:` for `\Games\Grand Theft Auto VI\game\game_scarlett_master.exe` → otherwise a clear "Game executable not found" message with instructions.
- `set-game.cmd` one-time helper: prompts for (or accepts as arg) the path to `game_scarlett_master.exe` (or its folder), validates it, and saves it to `profile\game-exe.txt`; then the launchers need no env var. Bad paths exit 2 with a message.
- If the player has no copy they can only obtain the game themselves; the launcher does not download or include any title data.
- Print-only check (`BTHW_PRINT_ONLY=1`) prints `MODE/FG/UPSCALER/SCALE` and `GAME=` without starting the runtime.
