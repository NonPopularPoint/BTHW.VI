# VODKA → BTHW.VI Private/Public Engineering Knowledge Base

> **Development notice:** Development is temporarily paused due to limited resources. If BTHW.VI or this documentation is useful to you, you can support continued work with an optional coffee — small help, big motivation: **https://buymeacoffee.com/kuldipsinht** (only if you find it worth it).
>
> <img src="../assets/bthw-logo.png" alt="BTHW.VI — Build The Hard Way" width="360"> <img src="../assets/buy-me-a-coffee.svg" alt="Buy me a coffee" width="200">

**Public engineering documentation** (per user direction 18 Dec 2026). It ships inside the BTHW.VI package under `docs\`. Personal saves under `profile\` and raw working session transcripts are excluded — see [`maintenance/separation.md`](maintenance/separation.md).

**Documentation version:** `EB-1.0` (18 Dec 2026) · **Current product:** BTHW.VI v1.0.44 Preview (local, not published) · **Runtime base:** VODKA v0.7.7 `6a4f304a73eb96a7ba3504a956ec93f4d6527614` · **Game:** local copy of GTA VI Xbox/Series build (`E:\Games\Grand Theft Auto VI\game\game_scarlett_master.exe`, SHA-256 `e95020b2…`).

This knowledge base consolidates the whole engineering history of the project from Cycle 1 (12 Dec 2026) through cycle 6 and the BTHW.VI v1.0.44 Preview build (18 Dec 2026). It is assembled from the authoritative on-disk records; every section links to its source artifacts. Where the record is incomplete or a claim was corrected later, that is stated explicitly.

---

## 0. Read this first (30-second orientation)

- **Goal:** maximise *real* rendered gameplay FPS, visual correctness and stability on one laptop: Acer Aspire 7, Intel Core 7 240H (10C/16T), 24 GB RAM, Windows 11, NVIDIA RTX 3050 Laptop **6 GB** `10de:25ac` (Ampere CC 8.6, 20 SMs), driver 621.47. Milestone: a stable **30+ real presented FPS** in demanding driving before frame generation. **Never reached**; best matched evidence is ~23–26 FPS on varying workloads.
- **What exists:** a long series of private test builds (C1→C6: Tide/Glide/Route77/Stock77-Delta5/Berth77/Cedar), a protected fallback runtime **Tide 076** (`R:\Vodka\app-3050-c5-tide`, EXE SHA `b0ea04ef…`), and the **BTHW.VI v1.0.44** rebranded build on stock v0.7.7 (`R:\BTHW.VI`, EXE SHA `7a6d1754…`) with a plain one-folder CMD launcher layout.
- **What is not true:** no approved production optimisation, no measured >30 FPS result, no finished cross-hardware launcher, no visual-parity proof for any shader experiment, no publication approval.
- **Measurement rules (non-negotiable):** match active workload *and* camera/pose; PresentMon intervals; p50/p95/p99/max, slowest-1% reciprocal, rolling floors; keep every slow frame and every lost/undisplayed present visible; never convert microbenchmark µs or theoretical savings into FPS; CPU time, GPU-active time, queue span and gaps are different populations and are not added; A/A repeatability gates any A/B; counterbalanced A/B/B/A; visual check separate.
- **Safety rules:** preserve descriptor validity, ABI, GPU virtual addresses, lane masks, floating-point semantics, lifetimes and ordering; no unbounded/guessed views; never build an untested PSO synchronously on a gameplay thread; behavioural veto ≠ microbenchmark direction veto.
- **Collaboration/resource rules:** shared gate `hold.ps1` (owner/kind/task/RGiB/CGiB) for any compile, heavy analysis, bulk I/O, GPU or game; floors C 20 GiB (16 during gameplay), R 24 GiB, E 12 GiB; no staging on E; scored gameplay needs explicit user notice and a verified quiet acknowledgment covering the whole team; 55/65 GiB planning gate for R before a matched full warm pair (superseded on 18 Dec by user direction to keep only the protective 24 GiB floor plus hold guards; do not delete anything to make room).

## 1. How to navigate this knowledge base

| Topic | File |
|---|---|
| Chronological Cycle 1–6 history | [`history/cycles-1-6.md`](history/cycles-1-6.md) |
| Cycle-by-cycle index (dates, identities, links) | [`history/index.md`](history/index.md) |
| Engineering decision log (why, not only what) | [`decisions/decision-log.md`](decisions/decision-log.md) |
| Experiment registry (all results incl. failures) | [`experiments/registry.md`](experiments/registry.md) |
| Cycle 6 experiment detail (C6 A–G) | [`experiments/cycle6-detail.md`](experiments/cycle6-detail.md) |
| Performance & benchmark history | [`performance/history.md`](performance/history.md) |
| PresentMon / frame-time conventions & pitfalls | [`performance/methodology.md`](performance/methodology.md) |
| Runtime architecture (actual code map) | [`architecture/runtime.md`](architecture/runtime.md) |
| Saves merge, game-path detection for new users | [`architecture/saves-and-game-path.md`](architecture/saves-and-game-path.md) |
| Launcher / config / overlay / installation | [`architecture/launcher-overlay-install.md`](architecture/launcher-overlay-install.md) |
| Research knowledge base (incl. team hypotheses) | [`research/README.md`](research/README.md) |
| RTX 3050 / Ampere findings | [`research/rtx3050-ampere.md`](research/rtx3050-ampere.md) |
| Implementation registry | [`implementations/registry.md`](implementations/registry.md) |
| Infrastructure & operations | [`infrastructure/README.md`](infrastructure/README.md) |
| Build, test, gameplay scripts & gate | [`infrastructure/gate-and-test.md`](infrastructure/gate-and-test.md) |
| Team records & roles index | [`team/index.md`](team/index.md) |
| Evidence & artifact inventory (integrity, paths) | [`evidence/inventory.md`](evidence/inventory.md) |
| Current BTHW.VI v1.0.44 Preview technical record | [`releases/bthw44-preview.md`](releases/bthw44-preview.md) |
| Known limitations & future research | [`limitations/README.md`](limitations/README.md) |
| Documentation maintenance & coverage report | [`maintenance/coverage.md`](maintenance/coverage.md) |
| Public/private separation rules | [`maintenance/separation.md`](maintenance/separation.md) |

Authoritative root records (not duplicated here; read them for raw detail):
`R:\Vodka-C6\CYCLE6-WORK.md` (ledger, 215 lines), the C6 team working record (200 lines), the research team log, `E:\Vodka\cycle5\CYCLE5-WORK.md`, `E:\Vodka\cycle4\CYCLE4-REPORT.md`, `E:\Vodka\cycle3\b\CYCLE3B-REPORT.md`, `E:\Vodka\app-3050\CYCLE2-REPORT.md` + `CYCLE2-BUILD-REPORT.md`, `R:\Vodka-C6\bthw44-review1.md`.

## 2. Active vs historical at a glance

- **Active runtime (public-facing, local preview):** BTHW.VI v1.0.44 at `R:\BTHW.VI` — stock v0.7.7 + 8-file identity/branding edit (see `releases/bthw44-preview.md`). Overlay = stock v0.7.7 F9 panel with BTHW title/journal palette; no custom overlay engine.
- **Protected fallback:** Tide 076 Preview 1 (`R:\Vodka\app-3050-c5-tide`), never overwrite; `%LOCALAPPDATA%\Vodka-C5-Tide-076-1` is a junction to the live R: profile, not a backup.
- **Retired/shelved candidates:** C1–C5 builds (C2 remains the historical everyday fallback), Glide/Stride/Sprint/Forge/Source/Beam/Relay, C6 Scope/Moving/Native/Witness/Canopy/Restore/Ember/Prism/Latch/Sun/Ray/Glint/Seam/Reef/Slate/Soundings/Harbor/Watch/Clock/Chime/Shoal/Breakwater/Tern/Facet/Quill, Route77, Berth77 (vetoed enabled path), Cedar (unproven), Delta5 (experimental, not promoted), Stock77 (adopted as base only).
- **Experiments excluded from BTHW.VI v1.0.44:** Delta `overlap`/`full`, Cedar pixel-discard alternates, Berth77 enabled paths, MFG-Unlocker 1.7.3, any `KEEP_COMPUTE_PSO`/`PSO_VRAM_FLOOR_MB`/`LAZY_*`-experiment launcher switches not in stock v0.7.7, unmeasured PSO-preload claims.

## 3. Directory structure of this knowledge base

```
BTHW.VI\docs\
  README.md                     ← this master file
  history\        chronological record and index (note: experiment records are in experiments\)
  decisions\      engineering decision log
  experiments\    experiment registry (all outcomes)
  performance\    measurements, methodology, corrections
  architecture\   runtime + launcher/overlay/install architecture
  research\       research knowledge base incl. RTX 3050 findings
  implementations\ what changed, where, status in v1.0.44
  infrastructure\ toolchains, scripts, gate, team workflow, ops
  team\         team session archive & records index
  evidence\       artifact inventory and integrity references
  releases\       BTHW.VI v1.0.44 Preview technical record
  limitations\    known limitations & future research
  maintenance\    coverage report, separation rules, doc maintenance
```

## 4. Status labels used throughout

`ACTIVE` (shipped in BTHW.VI v1.0.44 Preview) · `PROTECTED` (Tide fallback / baseline, do not modify) · `EXPERIMENTAL` (built/tested privately, not shipped) · `REJECTED` (do not repeat without materially new mechanism) · `DEFERRED` (unfinished, resumable) · `SUPERSEDED` (replaced by a later correction) · `UNVERIFIED` (claim/screen unproven) · `MISSING` (evidence not recoverable on this machine).

## 5. Glossary (quick)

- **C1…C6:** development cycles, 12–18 Dec 2026 (see history).
- **Tide / Glide / Forge:** C5 native integration lineage: Forge (offline PSO recipe generator from local cache), Glide (startup-armed tuned PSOs), Tide (native 0.7.6 integration with guarded mesh/material PSOs, 8f9f043).
- **Stock77:** clean upstream v0.7.7 tree `R:\Vodka-c6\trees\stock77` @ `6a4f304` (PGO release, 50 commits above 0.7.6).
- **BTHW.VI:** Build The Hard Way brand/runtime v1.0.44; base stock v0.7.7; journal palette; `R:\BTHW.VI` one-folder CMD layout.
- **Route77 / Berth77 / Cedar / Delta5:** C6 experiment trees (see experiments).
- **LARP_* / VODKA_*:** runtime environment switches (130+); `BTHW_GAME_EXE`/`VODKA_GAME_EXE` override the launcher's game path.
- **VSH5 / VICPSHD1 / VICPSOS1 / VICBLOB1:** cache formats (translated shaders, guest shader inventory, PSO inventory, driver PSO blobs).
- **PresentMon (PM):** ETW tool recording per-process presented intervals; 2.6.1 v1 metrics used throughout C3+.
- **A/A, A/B/B/A, BAAB/ABBA:** counterbalanced run orders; A/A is the repeatability gate.
- **Quiet window / CEDAR-Q01:** timestamped agreement from the whole team to stay silent during a scored run.
- **hold.ps1 / ACTIVE.json / periods.jsonl:** shared resource gate, exclusive ticket, append-only log in the team coordination folder.

> End of master navigation. Continue with [`history/cycles-1-6.md`](history/cycles-1-6.md).
