# Documentation Maintenance, Separation & Coverage

## A. Public / private separation

The user directed (18 Dec 2026) that the engineering knowledge base be placed **inside the public package** (`R:\BTHW.VI\docs\`) and shared publicly: "now since we build public you can share everything engineering test, result etc. fully into main public folder". Therefore the `docs\` folder in this package is public-facing approved content. Rules that still apply:

1. **Never include:** game files/saves/data, private title shader inventories, personal caches/profiles, credentials/tokens/keys, private session logs containing personal paths, raw runtime logs (they can include crash URLs, local paths and title details), captured frames/screenshots of the title, PDBs/symbols, private research captures. None of these are in `R:\BTHW.VI`.
2. **Keep personal paths minimal:** this docs set references the build machine's workspace paths (`R:\Vodka-C6\...`, `E:\Vodka\...`) for traceability. Do not expand that with new home-directory contents or credentials.
3. **Licensing:** upstream VODKA attribution, GPL-3.0-or-later source obligations, `LICENSE`, `docs\upstream\VODKA-0.7.7-*.md`, per-runtime licences and `licenses\` remain. Confidentiality is never a reason to omit required notices.
4. **Private-only material remains outside the package:** actual repair/recovery scripts, gated harnesses, historical evidence trees, protected Tide/profile, research workspace, unfinished experiments and raw logs under `R:\Vodka-C6` and `E:\Vodka` are NOT part of `R:\BTHW.VI`. Docs describe them for reproducibility but do not ship them.
5. The local `docs\` copy inside `R:\BTHW.VI` is authoritative for release; the pre-move copy under `R:\Vodka-C6\docs\engineering` is the same source kept as the private master (superseded once the public copy is edited).

## B. Maintenance procedure
- After any change to `R:\BTHW.VI`: regenerate `BTHW-SHA256.txt` (hash all files, exclude itself) and update `docs\releases\bthw44-preview.md` + `runs\<build>\built.json` references + `CYCLE6-WORK.md` ledger line.
- New experiments: add a row to `docs\experiments\registry.md` (ID, date, hypothesis, evidence path+hash, result, status) and, if Cycle-level, a line in `history\cycles-1-6.md` + `decisions\decision-log.md`; never delete prior conclusions — mark `SUPERSEDED`.
- Numbers: always copy from the source record with original precision; link the run/evidence file; if a later audit changes the conclusion, annotate both (see corrections list in `performance\methodology.md`).
- Every claim should be traceable to a path and (where available) SHA-256 in `evidence\inventory.md`.
- Documentation version string: `EB-1.0` (18 Dec 2026). Increment on each revision; note changes in the release record.
- Do not use old organisation words ("agent", "handover", "primary", "recon") in public docs; use "main team / research team / reconstruction team / team". Raw historical files keep their original names/paths (listed for traceability only).

## C. Coverage report (what is documented / incomplete / missing)

| Area | Status | Notes |
|---|---|---|
| Cycle 1–6 chronological history | RECOVERED | From C1,C2,C3,C3B,C4,C5 ledgers/reports + C6 ledger (all 215 lines read), C6 research record, coordination notes. |
| Experiment registry | RECOVERED (broad) | All named experiments from ledgers incl. failures/deferred/vetoed; some early C1–C4 micro-runs listed only in cycle reports (not every one has its own row). |
| Performance history | RECOVERED (main rows) | All matched/unmatched gameplay rows, C4 diagnostics table, memory/startup; some C5 `world-*` 30+ folders not individually read (only ledger-cited values). |
| Architecture | RECOVERED | Runtime code map + launcher/overlay/install from v0.7.7 source layout and BTHW edits. |
| Research knowledge | RECOVERED | C6 research log (693 lines + addendum) and C5 refs; external SDK/refs folders listed. |
| Implementation registry | RECOVERED | In-build vs excluded, with reasons/validation. |
| Infrastructure/ops | RECOVERED | Gate, guards, builds, harnesses, recovery procedures. |
| Team sessions / records | PARTIAL | Engineering ledgers, cycle reports, research log, coordination notes and review notes are recovered. Raw long session transcripts are preserved on the build machine but not re-read or indexed line-by-line (not shipped). |
| Decisions | RECOVERED | D-01..D-22 from ledgers/user instructions/conversation evidence. |
| Evidence identity | PARTIAL | Key SHAs/build IDs listed; many C5/C6 nested evidence files not individually hashed (large, numerous); paths given for traceability. |
| Current v1.0.44 record | COMPLETE as of local preview | Source/build/test/package/launcher state, saves merge and game-path detection documented; world gameplay validation outstanding (blocker). |
| Manual saves across C1–C5 profiles | RECOVERED/MERGED | 15 containers merged newest-per-container into BTHW profile; `data-save-merge.json`; original saves-backup-* dirs not copied. |
| Raw C1–C2 session logs | PRESENT (private build machine) | Preserved for audit; not transcribed line-by-line here and not shipped. |
| Old failed build logs (many `runs\*` `.log`/`.err`) | PRESENT | Not individually opened; referenced via ledgers/build records. |
| Original screenshots from user (GUI feedback) | NOT ON DISK in project | Build assistant could not ingest images; visual feedback inferred from user text only. |

**Not claimed:** complete coverage of every raw artifact. The ledger is authoritative for any dispute; this docs set is a navigable synthesis with traceability, built from the records listed in `history\cycles-1-6.md`, `evidence\inventory.md` and the root ledgers.

## C2. Documentation assets and hygiene
- `assets/bthw-logo.png` (the BTHW.VI brand wordmark, cropped from the user-supplied 2048×2048 logo) and `assets/buy-me-a-coffee.svg` (support badge) are embedded in `README.md` and `docs/README.md`; `BTHW-README.txt` carries a text notice+link.
- Top notice (README, docs README, BTHW-README.txt): development temporarily paused due to limited resources; optional support https://buymeacoffee.com/kuldipsinht "only if you find it worth it"; small help → big help.
- `.gitignore` excludes `profile\`, logs, temp files, symbols, editor/build caches and credential files; `.gitattributes` sets `* -text` so Git preserves exact file bytes (manifest stays valid); release files are kept.

## D. Validation checks performed for this documentation
- All Markdown links checked to resolve inside `R:\BTHW.VI\docs\`; files exist for linked targets after this pass (validate before shipping: `test -f` loop or PowerShell check).
- `BTHW-SHA256.txt` regenerated after moving upstream docs, renaming CMDs, adding docs and new README.
- Public package `R:\BTHW.VI` contains no `profile\`, no `.log`, no `.pdb`, no game files, no private keys.
- CMD print-only checks still pass after rename (run after final edits).
