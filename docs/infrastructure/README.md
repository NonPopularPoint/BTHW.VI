# Infrastructure & Operations

How the team builds, gates, measures and keeps evidence. This is a description of working infrastructure, kept for reproducibility; nothing here is needed to play BTHW.VI.

## 1. Toolchains and SDKs (where they live on the build machine)
- Rust 1.98.1 MSVC toolchain (`rustup toolchain 1.98.1`, `rustc 1.98.1 (48a229cea 2026-05-25)`, `cargo 1.98.1`), VS 2022 Build Tools x64 + Windows SDK 10.0.26100, LLVM/Clang (`C:\Program Files\LLVM\bin`, `LIBCLANG_PATH`), CMake/Ninja.
- DXC `E:\Vodka\build-tools\dxc\bin\x64\{dxc.exe,dxil.dll}` (SHA pins kept in build scripts), Agility SDK 620 files `R:\Vodka-C6\runs\witness1\D3D12\{D3D12Core.dll, d3d12SDKLayers.dll, LICENSE.txt}`.
- Python `E:\Vodka\tools\python-env\Scripts\python.exe -B` (3.11), PowerShell 7 (`pwsh`), Windows PowerShell 5.1, Git, `node` 22+ for JS test scripts, `dotnet` 10.0.301 only for the archived WPF launcher.
- Cargo registry cache offline (`--locked --offline`); every build uses a **fresh** `CARGO_TARGET_DIR` under `R:\Vodka-C6\build\<name>` and a fresh `runs\<name>` (scripts refuse existing destinations).

## 2. Shared resource gate (`hold.ps1`)
- Location: `R:\Vodka-C6-Coord\hold.ps1` + `ACTIVE.json` (exclusive CreateNew, never break a foreign stale ticket) + `periods.jsonl` (append-only acquire/complete/failed records with owner/kind/task/pid/start_utc/R_GiB/C_GiB/ticket).
- Usage: `& R:\Vodka-C6-Coord\hold.ps1 -Owner primary -Kind heavy|hardware|gameplay -Task <unique> -RGiB n -CGiB n -Work { $env:C6_HOLD_TICKET = (Get-Content ACTIVE.json -Raw|ConvertFrom-Json).ticket; ... }`. Work must be synchronous, detached children forbidden; script errors throw; native exit code checked.
- Guards at acquire: R free ≥ 24+RGiB, C ≥ 20+CGiB (gameplay 16+CGiB), E ≥ 12 GiB; `E:\Vodka\cycle5\guard-r.ps1` checks R NTFS/health/not-dirty and workspace base, and refuses if other vodka/cargo/rustc/pix/PM etc. processes run; `witness_inputs.py::guard()` (used by `tern_check2.check`) additionally requires C>20 GiB, E>12 GiB, R>28 GiB at the moment of `check()` — builds that leave R between 24 and 28 GiB fail this tighter Python guard and need a continuation script with a lighter guard (as happened at `bthw44Build5`).
- Kinds: primary may run hardware/heavy/gameplay; research only heavy; GPU/gameplay primary-only. Quiet windows: for scored gameplay the whole team must stop local operations; acknowledgment JSON (`research-quiet-*.json`) + `primary-quiet-*.md`; CEDAR-Q01 (18 Dec 06:10–07:10Z) acked and used, now expired.
- Interrupted ticket recovery: verify owner PID and descendants gone, last journal line is acquire, outputs stable, then append a failed record and move only your own ACTIVE.json to `evidence\<task>-interrupted-ticket.json` (examples: `berth77_recover1.ps1`, `cache_scope2_recover.ps1`, `delta5_recover1.ps1`, `bthw44_pack3_recover.ps1`).
- The shared 55/65 GiB planning gate from C6 was superseded on 18 Dec by user direction: keep only the protective 24 GiB floor plus hold/health guards; do not delete caches to satisfy a planning number.

## 3. Build & test harnesses (R:\Vodka-C6\*.py)
- Common modules: `tern_check2.py` (`check(kind)`, `ordinary()` no-reparse/single-link, `sha`, `write`), `witness_inputs.py` (guard floors), `upstream77.py` (git/tree/walk helpers), `stock77_build2.py` (baseline: compile larp GPU tests with `/EXPORT:D3D12SDKVersion` link args, copy `checks.exe`, run serial, parse libtest summaries, cargo test per crate, release, compare 197 shader-replace files), `bthw44_source1.py`, `bthw44_build1.py`, `bthw44_continue5.py`, `bthw44_release1.py`, `bthw44_finalize1.py`, `bthw44_stage1.py`, `bthw44_stageverify1.py`, `bthw44_pack1.ps1`, `bthw44_pack_finish1.ps1`, `bthw44_pack3_recover.ps1`.
- Typical build: python wrapper asserts ticket/source/dirty-set; creates isolated `runs/<name>/{tmp,data,cache,D3D12}`; `cargo rustc --locked --offline --target x86_64-pc-windows-msvc -p larp-gpu --lib --profile test ... -C link-arg=/EXPORT:D3D12SDKVersion,DATA ...`; `checks.exe --test-threads=1`; crate tests; `cargo build --release -p larp` with `RUSTFLAGS=--remap-path-prefix=<user>=C:\Build\Sources --remap-path-prefix=<src>=C:\Build\Vodka\source --remap-path-prefix=<target>=C:\Build\Vodka\targets`; record hashes in `runs/<name>/built.json`. Time: ~2–3 min for tests, ~4–5 min release; target uses ~1.2–2 GB R.
- Gameplay harnesses: `walk.py`, `reuse.py`, `moving1.ps1`, `prepare_scope.py` and descendants; two classes —
  - **Route77/cedar harnesses** (`route77_screen*.ps1`, `route77_inputs*.py`, `route77_audit2.py`, `route77_match*.py`, `route77_keys*.rs/py`, `route77_pixel1.py`, `cedar_*`): VR-controller script with elapsed/clocked inputs, camera sampling, PresentMon + nvidia-smi, sensors, budgets/profiles; run under gameplay hold; outputs `run.json`, `frames.csv`, `stderr.log`, audit json.
  - **Synthetic/offline** (`*_check.py`, `prism/latch/sun/ray/quotient/restore/weave`): standalone D3D12 or CPU replays under hardware/heavy holds; results `.json` in `evidence/` or `runs/`.
- Python often requires `python -B` to avoid writing `__pycache__` into the workspace; use `OPENBLAS_NUM_THREADS=1` for array work (EA policy). Do not write outside R:\Vodka-C6 and explicit profile/temp destinations.

## 4. Caches, profiles, storage (historical)
- Protected fallback: `R:\Vodka\app-3050-c5-tide` + `R:\Vodka\profiles\Vodka-C5-Tide-076-1`; `%LOCALAPPDATA%\Vodka-C5-Tide-076-1` is a junction (not backup); `E:\Vodka\cycle5\private\tide-relocation1\profile-before-move.zip` SHA `3c667f1d…` is the only pre-move backup.
- C6 working profiles under `R:\Vodka-C6\profiles\<run>`; frozen inputs under `R:\Vodka-C6\stage`, `evidence`, `runs`; 19 historical R test-cache duplicates (122,752 files, 26.29 GB) were verified and retired on 18 Dec after dual-reference checks (`runs/cacheRecovery1/verified.json` e90353da…); 764 redundant cargo static files retired earlier. No further cleanup is authorized.
- `R:\Vodka-C6\trees`: 22 worktrees (`stock77`, `bthw44`, `delta5`, `cedar`, `berth77`, `berthpair77`, `route77`, `clock`, `witness`, `glimmer…` etc.) each detached/pinned to a commit; `trees/stock77` and `trees/bthw44` are the production references; `trees/bthw44` has the 12-file dirty set.
- Assessment of cycle storage grades: never stage on E; keep C reserve; record sizes in ledger.

## 5. Evidence and hashing conventions
- SHA-256 for files/artifacts; git blob SHA-1 for source-tree verification (`upstream77.tree/walk`); `built.json` records ticket, source, inputs, command argv+log hashes, suite counts, EXE/PDB hashes, dirty-file hashes.
- Do not modify original evidence; append corrections in ledgers; `periods.jsonl` is append-only; ticket archive after interruption.
- Do not duplicate large artifacts; reference paths and hashes.

## 6. Current state at documentation time (18 Dec 2026, after 12:05Z)
- No `ACTIVE.json` (gate free), no vodka/game process. R ≈ 25.9 GiB, C ≈ 23.6 GiB, E ≈ 14.6 GiB at last check.
- `R:\BTHW.VI` holds the BTHW.VI v1.0.44 preview package (see [`../releases/bthw44-preview.md`](../releases/bthw44-preview.md)); `%LOCALAPPDATA%\BTHW.VI` not used by the CMD package; `profile\` not yet created.
- Local `E:\Vodka\cycle5` etc. remain as historical evidence; never delete.
