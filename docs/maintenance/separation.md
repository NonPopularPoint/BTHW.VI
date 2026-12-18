# Public / Private Separation

Per user direction (18 Dec 2026) the engineering knowledge base lives **inside the public package** at `R:\BTHW.VI\docs\` and is approved for public sharing. The historical evidence trees outside the package remain private working material: `R:\Vodka-C6\{runs,evidence,build,profiles,stage,trees}`, `R:\Vodka-C6-Research`, `R:\Vodka-C6-Coord`, `R:\Vodka\profiles`, `E:\Vodka\cycle*` and raw working session records. They are referenced by path in docs for traceability but are NOT copied into `R:\BTHW.VI`.

## Never in the public package
- The `profile\` folder of this local preview: it contains **personal saves** merged from C1–C5 profiles and runtime logs. Back them up, then delete `profile\` before sharing/uploading the folder. `BTHW-SHA256.txt` excludes `profile\` for this reason.
- Game files, saves, user `profile\data` contents, title shader inventories (`VICPSHD1`/`VICPSOS1`/`VICBLOB1`), caches, raw runtime logs, captured frames/screenshots of the title, PDBs/symbols, crash dumps, credentials/tokens/keys, personal paths beyond the build-machine traceability references in docs.
- Protected Tide installation/profile (`R:\Vodka\app-3050-c5-tide`, `R:\Vodka\profiles\Vodka-C5-Tide-076-1`, AppData junction is not a backup).
- Private research patches/candidates not marked as part of the release.

## Always in the public package
- `LICENSE` (GPL-3.0-or-later), upstream attribution `docs\upstream\VODKA-0.7.7-*.md`, `README.md`, `BTHW-README.txt`, per-runtime publisher licence files, `licenses\D3D12MA-*`, `VI-Ultrawide-CREDITS.txt`.
- `BTHW-SHA256.txt` regenerated after every file change (excludes itself and `profile\`). `.gitignore` excludes `profile\` (personal saves/cache/logs) and temp/log files.
- `docs\` knowledge base (this directory). Do not use old org words (agent/handover/primary/recon) in public docs; use team wording. Raw historical files keep their original names on the build machine, not shipped. Do not mention assistant/tool names in public docs; describe roles and records only.

## Repository hygiene (`.gitignore`)
`R:\BTHW.VI\.gitignore` excludes: `profile\` (saves/settings/storage/cache/logs — personal data), `*.log`, `*.tmp`, `*.part`, `*.pdb`, `*.dmp`, `*.bak`, editor/IDE and `target/` folders, Python caches, and common credential files (`*.pem`, `*.key`, `*.pfx`, `.env*`, `credentials*.json`). It does **not** ignore the runtime DLLs, shaders, docs, assets or launchers (they belong to the package); `BTHW-SHA256.txt` is explicitly kept. Rule of thumb: `profile\` never ships, everything else in the folder is release material. `.gitattributes` sets `* -text` so Git never converts line endings; every tracked file keeps its exact bytes and `BTHW-SHA256.txt` stays valid on any platform.

## Release checklist
1. Re-run launcher print-only checks (`BTHW_PRINT_ONLY=1`) after any CMD/README change (prints `MODE/FG/UPSCALER/SCALE` and `GAME=`).
1b. Before sharing: delete `profile\` (personal saves/logs/cache) and re-check `BTHW-SHA256.txt` (exclude `profile\`).
2. Recompute `BTHW-SHA256.txt`; verify `vodka.exe` SHA `7a6d1754…`.
3. Confirm no `profile\`, `.log`, `.pdb`, `.dmp`, title files, personal saves or secrets exist under `R:\BTHW.VI`.
4. Update `docs\releases\bthw44-preview.md`, `docs\maintenance\coverage.md`, `docs\evidence\inventory.md`, and the private ledger `R:\Vodka-C6\CYCLE6-WORK.md`.
5. Explicit user approval before any upload/distribution. No auto-publish.
