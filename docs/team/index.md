# Team Records & Roles Index

The project was developed across several working sessions and three team roles. Raw working records exist on the build machine outside the public package (design notes, measurement ledgers, coordination notes, review notes); this index lists the kinds of records and what they cover. They are not shipped here.

## Team roles (used throughout the docs)

| Role | What it did | Where its records are (build machine, not shipped) |
|---|---|---|
| Main team (called "primary" in old raw files) | hardware builds, gameplay runs, gate ownership, integration, packaging | workspace `R:\Vodka-C6\` (ledger `CYCLE6-WORK.md`, runs, evidence, build trees) |
| Research team | device-free compiler/shader/cache/telemetry research, synthetic GPU experiments, reviews | `R:\Vodka-C6-Research\` (`CYCLE6-RESEARCH.md`, patches, candidates, evidence) |
| Reconstruction team | visual fidelity, counter semantics, quality checks | coordination notes `R:\Vodka-C6-Coord\recon-status-01.md` |
| All teams | shared gate, quiet windows and review messages | `R:\Vodka-C6-Coord\` (`hold.ps1`, `periods.jsonl`, `primary-*.md`, `research-*.md`) |

## Record kinds

| Record | Coverage | Notes |
|---|---|---|
| Engineering ledger (C6) | 16–18 Dec, every build/run/ticket | `R:\Vodka-C6\CYCLE6-WORK.md`; the authoritative chronological source |
| Working record (C6) | 16–17 Dec, source/build map and experiment positions | team handoff document |
| Research log | 16–18 Dec, C6R-01..07 + dead ends + addenda | `R:\Vodka-C6-Research\CYCLE6-RESEARCH.md` |
| C1–C5 reports | 12–16 Dec | cycle directories `E:\Vodka\app-3050`, `cycle3`, `cycle4`, `cycle5` (Markdown + logs) |
| Coordination notes | 16–18 Dec | quiet windows, review requests, acknowledgments, reviews |
| Raw session transcripts | 14–18 Dec | preserved on the build machine for audit; not part of the public package and not indexed line-by-line here |

## User directives captured in the ledger
- No microbenchmark-only veto for plausible mechanisms that pass safety/visual gates (18 Dec); safety/output failures do block.
- Waived the 55/65 GiB planning margin; keep the protective 24 GiB floor plus hold/health guards; no cleanup to satisfy a planning number.
- Keep the stock v0.7.7 overlay (brand only).
- Plain one-folder CMD launcher (C5 Tide style) instead of a GUI.
- Public BTHW.VI README/docs with team wording; engineering knowledge base inside the public package.
- `run-custom.cmd` asks upscaler/scale/frame-generation; CMD names without "rtx 3050".
- Copy the user's manual (non-test) saves from VODKA/C1–C5 into BTHW.VI; game path must work for new users.
- Optional support link: https://buymeacoffee.com/kuldipsinht ; top notice about temporarily limited development resources.
