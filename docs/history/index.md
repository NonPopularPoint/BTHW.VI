# Cycle index (quick reference)

Full narrative: [`cycles-1-6.md`](cycles-1-6.md). Dates are IST (UTC+5:30) unless marked Z.

| Cycle | Dates | Main focus | Key artifacts / identities | Outcome | Record |
|---|---|---|---|---|---|
| C1 | 12–14 Dec | First optimised build; VRAM-aware PSO admission; memory tracing; fix frame-line wording | `rtx3050-6gb-202612141934`; `E:\Vodka\app-3050`; `vodka-rtx3050-6gb-optimization.md`; C1 report | Working menu build; no gameplay score | [`cycles-1-6.md`](cycles-1-6.md) §C1 |
| C2 | 14 Dec | Effective DLSS/caches/pipeline middle-ground; genuine native source build; fix trace deadlock | `rtx3050-c2-202612141850` EXE `98299e68…`; `CYCLE2-BUILD-REPORT.md` | DLSS + 5,021 drawn records + 8,450 loaded PSOs; menu valid; gameplay not | §C2 |
| C3 | 14 Dec | Host flag fast path, compact retry, precise loss reporting | `aacb979…` EXE `8b302861…` | Test build only (C2 19.14 vs C3 18.65 presents/s, opposite draws) | §C3 |
| C3B | 14–15 Dec | Streaming host-list iterator, scratch trim, diverse compaction, shadow forecast | `8c53c24…` EXE `85f1593b…` (portable `df9e7b3e…`) | 21.27 vs 20.04/s single pair; not promoted | §C3/3B |
| C4 | 15 Dec | Tight small-buffer placement, Device15 RGB32 views, loss diagnostics, phase ledgers | `ec0994d…` EXE `02946d33…` | Memory backing −440 MiB pool; series-42 directions disagree; not a speedup | §C4 |
| C5 | 15–16 Dec | Integrate v0.7.5, Sprint, Stride, Relay/Carry, Forge/Glide, Tide 076 | `e1ec139…`; `4401cac…`; `f8cb196…`; `8f9f043` Tide EXE `b0ea04ef…` | Tide adopted as **protected fallback**; no 30 FPS; C5 tests | §C5 |
| C6 | 16–18 Dec | Mechanism-level research (Scope/Moving/Native/Witness/Canopy/Ember/Restore/Prism/Latch/Sun/Ray/Glint/Seam/Reef/Clock/Slate/Soundings/Harbor/Watch/Chime/Shoal/Breakwater/Tern/Facet), v0.7.7 stock intake, Route77, Berth77, Cedar, Delta5 | `CYCLE6-WORK.md`; team working record; research team log; runs/evidence tree | No approved optimisation; mechanisms rejected/vetoed/deferred; routes provided evidence | §C6 + `experiments/cycle6-detail.md` |
| C6 → BTHW.VI | 18 Dec | Production preparation: BTHW.VI v1.0.44 on stock v0.7.7; branding, overlay, CMD layout, one-folder package | `trees/bthw44`; EXE `7a6d1754…`; `R:\BTHW.VI` 226 files | Local preview package ready for review; **no gameplay/visual validation yet; not published** | [`../releases/bthw44-preview.md`](../releases/bthw44-preview.md) |

## Where the raw records are

- **C1 notes:** `E:\Vodka\app-3050\vodka-rtx3050-6gb-optimization.md`, `OPTIMIZED-BUILD.txt` (in `E:\Vodka\c1-session-notes`); session transcripts preserved on the build machine only.
- **Cycle dirs:** `E:\Vodka\app-3050`, `E:\Vodka\cycle3`, `E:\Vodka\cycle4`, `E:\Vodka\cycle5`.
- **C5 world evidence:** `E:\Vodka\cycle5\evidence\world-*` (30+ diagnostic/gameplay folders and logs) — not individually re-read for this documentation beyond what the ledgers cite.
- **C6 ledger/evidence:** `R:\Vodka-C6\CYCLE6-WORK.md` (215 lines), the C6 team working record (200 lines), `R:\Vodka-C6\evidence\` (20 dirs + json/sh), `R:\Vodka-C6\runs\` (70+ build/test dirs), `R:\Vodka-C6\build\` (targets), `R:\Vodka-C6\profiles\`, `R:\Vodka-C6\stage\`, `R:\Vodka-C6\trees\` (22 worktrees).
- **Research team:** `R:\Vodka-C6-Research\{CYCLE6-RESEARCH.md, evidence, patches, candidates, scripts, src}`.
- **Coordination:** `R:\Vodka-C6-Coord\` (notes + `periods.jsonl` 150 KB).

## Timeline anchors (UTC)

- 14 Dec: C1 first build/report; C2 build IDs 18:50; C3 build 22:20 IST.
- 15 Dec: C3B 23:45 IST; C4 10:01 IST report 11:55.
- 16 Dec: C5 work (0.7.5 integration, Sprint, Stride, Relay, Forge/Glide, Tide 07:27–09:02 IST); C6 begins with the 16:13 IST team working record.
- 17 Dec: C6 research decomposed into tracks; v0.7.7 intake; Route77 screens 18:49–19:12 IST; Berth77 later.
- 18 Dec (UTC): CEDAR-Q01 06:10–07:10Z; Cedar A 05:54/06:03; Cedar F1 06:14; Delta5 build 06:56–07:03Z; BTHW.VI source 08:09Z; BTHW builds 09:12–12:00Z; BTHW.VI pack stages 11:52–12:05Z; docs EB-1.0 written after 12:05Z.
