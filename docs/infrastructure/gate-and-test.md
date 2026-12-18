# Build, Test, Gameplay Automation & Gate — quick reference

See [`README.md`](README.md) for the full narrative. This file lists commands/scripts by purpose.

## Building BTHW.VI v1.0.44 runtime (from clean v0.7.7)
```powershell
# prerequisites: R:\Vodka-C6\trees\bthw44 (detached 6a4f304 + 12-file BTHW dirty set),
# python E:\Vodka\tools\python-env\Scripts\python.exe -B, toolchain 1.98.1, DXC/Agility/GDK pins in stock77_build2.inputs
& R:\Vodka-C6-Coord\hold.ps1 -Owner primary -Kind hardware -Task bthw44BuildN -RGiB 5 -CGiB 1.5 -Work {
  $env:C6_HOLD_TICKET=(Get-Content R:\Vodka-C6-Coord\ACTIVE.json -Raw|ConvertFrom-Json).ticket
  python -B R:\Vodka-C6\bthw44_build1.py bthw44BuildN     # tests (GPU/core/game/HLE/CLI/shader) then release
}
```
- Build helpers: `bthw44_build1.py` (tests+release; ends at final guard), `bthw44_continue5.py` (CLI/shader/shader_output + release in existing target), `bthw44_release1.py`, `bthw44_finalize1.py`.
- Verification after build: EXE token checks (`BTHW.VI`, `1.0.44`, `BTHW-BUILD-ID:`, `BTHW.VI  /  Settings`, `BASE FPS`, `BTHW.VI could not initialize Direct3D 12`, ` | BTHW.VI `, and absence of `VODKA-Setup.exe`/`Reinstall with VODKA`), 197 shader-replace files identical to stock77Build2 local outputs, PDB hash, `runs\<name>\built.json`.
- Rebuild from stock: `bthw44_source1.py` clones detached v0.7.7 → `trees\bthw44` and writes `evidence\bthw44-source1.json`. Apply the 12-file diff listed in the release record.

## Packaging `R:\BTHW.VI`
- `bthw44_pack1.ps1`: creates `R:\BTHW.VI` (refuses existing), copies `vodka.exe` (hash-checked `7a6d1754…`), 183 active shaders (`retired_shaders.rs` excluded), `D3D12\`, upstream docs, licences, `get-runtimes.ps1`; copies verified publisher files from `R:\Vodka\app-3050-c5-tide` where SHA matches, otherwise lets `get-runtimes.ps1 -Components D3D12,DLSS,DLSSRR,Streamline,FSR,XeSS,SDL3` download/verify the rest; writes CMDs + README; writes `BTHW-SHA256.txt` + `runs\bthw44Pack*\packed.json`.
- `bthw44_pack_finish1.ps1`: README, manifest, print-only CMD checks (see below).
- `bthw44_pack3_recover.ps1`: archive an interrupted pack ticket.
- Manual post-pack steps done on 18 Dec: renamed `run-rtx3050-6gb-*.cmd` → `run-performance|quality|native|custom.cmd`, moved upstream `README.md/CHANGELOG.md/CONTRIBUTING.md` to `docs\upstream\VODKA-0.7.7-*.md` with new BTHW `README.md`, created `docs\` knowledge base, re-hashed `BTHW-SHA256.txt`.

## CMD self-check without launching the game
```powershell
$env:BTHW_PRINT_ONLY='1'; Push-Location R:\BTHW.VI
cmd /d /c run-performance.cmd        # prints MODE=/FG=/UPSCALER=/SCALE= and all LARP_*
cmd /d /c run-quality.cmd ; cmd /d /c run-native.cmd
cmd /d /c "bthw-launch.cmd custom fsr2x dlss 0.5"
# interactive custom prompt with redirected stdin (reliable form):
"1`r`n2`r`nY`r`n" | Set-Content -NoNewline $env:TEMP\ans.txt; cmd /d /c "run-custom.cmd < $env:TEMP\ans.txt"
Pop-Location; Remove-Item Env:BTHW_PRINT_ONLY
```
Expected: `MODE=performance|quality|native|custom`, `FG=off|fsr2x`, `UPSCALER=dlss|fsr|xess`, `SCALE=...`, and `LARP_UPSCALER_SCALE` equal, `LARP_FRAME_GENERATION=2x`/`LARP_FRAME_GENERATOR=fsr` only for `fsr2x`, `LARP_DATA_DIR=R:\BTHW.VI\profile\data`, `LARP_CACHE_DIR=R:\BTHW.VI\profile\cache`, `LARP_*_PATH=R:\BTHW.VI\<sub>`, `LARP_MNK_BINDINGS=R:\BTHW.VI\bindings.ini`. **Never** run a launcher without `BTHW_PRINT_ONLY` unless you intend to start the game.

## Gate examples
```powershell
& R:\Vodka-C6-Coord\hold.ps1 -Owner primary -Kind heavy -Task name -RGiB 0.5 -CGiB 0.1 -Work { ... }
& R:\Vodka-C6-Coord\hold.ps1 -Owner primary -Kind gameplay -Task name -RGiB 4 -CGiB 4 -Work { ... }   # only after user notice + quiet ack
```
- Floors: R 24+RGiB; C 20+CGiB (gameplay 16+CGiB); E 12 GiB. Python `tern_check2.check()` also asserts C>20, E>12, R>28 GiB — plan budgets or continuation accordingly.
- Ticket recovery: append failed row + move ACTIVE.json to `evidence\<task>-interrupted-ticket.json` only when owner PID and descendants are gone, last journal line is the acquire, and outputs are stable (see `berth77_recover1.ps1`, `bthw44_pack3_recover.ps1`).

## Gameplay / diagnostic runs (historical harnesses)
- Standard warm pair recipe (from C5/C6): `prepare_*.py` verifies frozen data/cache copies (`R:\Vodka-C6\profiles\<run>`), launcher under `hold.ps1 -Kind gameplay`, scripted virtual pad + camera poll (`walk.py`), PresentMon 2.6.1 (`PresentMon-2.6.1.exe`), nvidia-smi 1 Hz sensors; audit with `*_audit*.py`; pose-match with `cedar_anchor1.py`/`route77_match2*.py`.
- Never start a run without: user notice, fresh quiet acknowledgment from the whole team, ticket, verified input hashes, and adequate R (a fresh warm pair needs ~4 GiB per profile + cache growth; CEDAR-Q01 budget was R14 C4).
