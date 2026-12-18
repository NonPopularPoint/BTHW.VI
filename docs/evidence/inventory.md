# Evidence & Artifact Inventory (integrity references)

Original evidence is never modified; this file lists locations and pinned SHA-256 / IDs to trace claims. Large private artifacts stay where they are; do not copy them into documentation. All paths are on the build machine; only public-safe release material is in `R:\BTHW.VI`.

## BTHW.VI v1.0.44 Preview (current public package)
| Artifact | Location | SHA-256 / identity |
|---|---|---|
| Runtime EXE | `R:\BTHW.VI\vodka.exe` | `7a6d1754e45c722363e7c53a1ebb86df7c1af5116a98988e5a5d1d7020ddab63` (33,793,536 B, PDB `f8c55fb6…`) |
| Build record | `R:\Vodka-C6\runs\bthw44Build5\built.json` | `f8dca0e4b602553816e4cbbb2bd6f6be556eaec5279e44a1be8988919ae5096e` |
| Test suites (same run) | `runs\bthw44Build5\{gpu,core,game,hle,cli,shader,shader_output,release}.log` | GPU 1484/53i, core 30, game 90, HLE 507/5i, CLI 150/2i, shader 290/7i, shader_output 3/3 |
| Source tree | `R:\Vodka-C6\trees\bthw44` @ `6a4f304a73eb96a7ba3504a956ec93f4d6527614` + dirty set | per-file SHA in `built.json.dirty` (12 files) |
| Source proof | `R:\Vodka-C6\evidence\bthw44-source1.json` | `98f296137ebc80d42eaa34b1ba472474561241b3aa5bc7c5a443ac1c31acfd1b` |
| Package folder | `R:\BTHW.VI` | `BTHW-SHA256.txt` lists every file (recompute after last edits) |
| Publisher runtime pins | `R:\BTHW.VI\scripts\get-runtimes.ps1` | 29 files in D3D12, DLSS/RR, Streamline, FSR, XeSS, SDL3 verified at pack time (19 copied from C5 reference, rest fetched+verified) |
| 183 active shader files | `R:\BTHW.VI\shader-replace\` | identical to stock77Build2 local (`runs\stock77Build2\replacements.json`: 197 local = 183 active + 14 retired extras; 86 same / 97 checksum-payload vs published) |
| Prior BTHW build (before string rebrand) | `build\bthw44Build4\…\release\vodka.exe` | `fa0034d0732af63c5bbe480dd373d0e053c297b7200ec6ce18b39f8dbaa88894` |
| WPF launcher archive | `trees\bthw44\launcher-wpf`; `runs\bthw44LauncherSelftest2.json`; `runs\bthw44Plan1\plan.txt`; `runs\bthw44DepsTest1`; `runs\bthw44UiSmoke1` | 64/64 self-tests; not shipped |
| Earlier stage | `stage\bthw44b`; `runs\bthw44StageVerify2\staged.json` | `f2c6aa132032c3811d7c8c12a3fb848fc2f2536e5b4e14a9367841a10065ffb3` (212 files, 108.1 MiB) |
| Pack runs | `runs\bthw44Pack2\packed.json`; `evidence\bthw44Pack3-interrupted-ticket.json` | ticket archive SHA `6c8c9004ce52b96e3d2c86c9982b009debd238b2dc1144a08e45c542d21c0fd2` |

## v0.7.7 baseline / stock
| Artifact | Location | SHA-256 |
|---|---|---|
| Source proof | `R:\Vodka-C6\evidence\stock77-source1.json` | `08bf7dd6…`; `trees\stock77` clean 1,308 files |
| Published assets | `runs\stock77Assets1\{verified.json,vodka-win64.zip,SHA256SUMS.txt}` | zip `33adef9b…`, sums `863f7611…`, verified.json `b1ebff87…` (183 files) |
| Build2 | `runs\stock77Build2\built.json` | `5bcce2323878fa1a36476788832622311753bfc560eb9d9a19d85d7b21b2d7c5`; EXE `9e948197489d9d481ebfe9e619911b4d03fa0dc5e1b67910aba77c1704d23a96`, PDB `7d6a96f7…` |
| Review | `R:\Vodka-C6\stock77-review1.md`; `stock77-plan1.md` | — |
| Probe | `runs\stock77Probe1\verified.json` | `7bfae7b8…` (device 10de:25ac, Wave32, v3 keys/canaries) |

## Protected Tide 076 fallback
| Artifact | Location | Identity |
|---|---|---|
| Source | `R:\Vodka-C5\trees\tide` (`c5-tide`) | `8f9f0437f590d9f07365eb060d74d7f591271d1c` |
| EXE | `R:\Vodka\app-3050-c5-tide\vodka.exe` | `b0ea04efaec8f0058e590839b318a57917b7415ebe7702126aab3ce4639f354b` |
| Profile | `R:\Vodka\profiles\Vodka-C5-Tide-076-1` | AppData junction is NOT a backup |
| Packages | `R:\Vodka\packages\Tide-076-preview1\` | binary zip `be53cfaf95ef049acd296f32fe74ce753fdb23e942f6c358dcf7857266f9deed` (335,260,155 B); source zip `311efeae…` |
| Pre-move backup | `E:\Vodka\cycle5\private\tide-relocation1\profile-before-move.zip` | `3c667f1de33f30594990d46b8a65e960f3c11066e949a62e7ae39ada82ecdc3a` |
| Evidence | `E:\Vodka\cycle5\evidence\world-tidewalk{1,2}\*`, `R:\Vodka-C5\runs\relocate-tide1\*`, `tide-pack1.json`, `tide-start1.json` | — |

## C1–C5 key artifacts
- C1: `E:\Vodka\app-3050\vodka-rtx3050-6gb-optimization.md`; `OPTIMIZED-BUILD.txt`; build IDs `rtx3050-6gb-202612141934`, `rtx3050-c2-202612141850`.
- C2: `E:\Vodka\app-3050\CYCLE2-REPORT.md`, `CYCLE2-BUILD-REPORT.md`; EXE `98299e68…`; C2-VALIDATION.log.
- C3: `E:\Vodka\app-3050-c3-build\CYCLE3-REPORT.md`; `E:\Vodka\cycle3\{ENGINEERING.md,evidence,evidence/engine.patch}`; EXE `8b302861…`.
- C3B: `E:\Vodka\cycle3\b\CYCLE3B-REPORT.md`; EXE `85f1593b…` (local) / `df9e7b3e…` (portable, same .text).
- C4: `E:\Vodka\cycle4\{CYCLE4-REPORT,ENGINEERING,GPU-INVESTIGATION}.md`; `E:\Vodka\app-3050-c4-build\`; EXE `02946d33…`.
- C5: `E:\Vodka\cycle5\CYCLE5-WORK.md`; `SPRINT-PREVIEW.md`; `SPRINT-BUILD.md`; `E:\Vodka\cycle5\evidence\world-*` (30+); `R:\Vodka-C5\{trees,runs,stage,delivery,evidence}`; `R:\Vodka\app-3050-c5-tide\{TIDE-PREVIEW.md,TIDE-INTEGRATION.md,prepare-tide.ps1,tide-launch.cmd,VODKA-SHA256.txt}`.

## Cycle 6 key artifacts (by run tree)
- Ledgers: `R:\Vodka-C6\CYCLE6-WORK.md`; `MASTER-HANDOVER.md`; `CYCLE6-RESEARCH.md`.
- Scope/Moving/Native: `runs\scope1`, `evidence\moving1`, `evidence\native1`, `evidence\restore-plan.json`, `evidence\commits1.json`, `evidence\restore2` (runs), `refs1\index.json`, `evidence\ember*`.
- Witness/Canopy/Prism/Latch: `runs\witness1`, `runs\canopy1`, `runs\prism1\|2`, `evidence\latch1-pair.json`, `evidence\glintwalk1`, `evidence\raywalk1` (dirs in `evidence\`).
- Seam/Reef: `evidence\seamwalk1`, `runs\seam1.json`, `runs\reef1`, `evidence\reefwalk1\|2`, `evidence\reefwalk2\mechanism1.json`.
- Clock: `runs\clockfull1\|2`, `runs\clockCS1`, `runs\clockpath1\|2`, `evidence\clockcheck1.json`, `evidence\clocklogs1.json`.
- Harbor/Watch: `runs\harbor1`, `evidence\harborwalk1.json`, `evidence\watch*`.
- Research: `R:\Vodka-C6-Research\{CYCLE6-RESEARCH.md,patches\c6r0*.patch,evidence\c6r07\analysis128.json,evidence\combined\*,evidence\licm_header1.json,...}`; `runs\residual1\audit1.json`, `runs\facet1`, `runs\timing-R05-02`, `evidence\review*-*.json`, `evidence\facetIR1\ir1.json`.
- Route77: `runs\route77Build1`, `evidence\route77screen1`, `evidence\route77screen2\{audit1,cross1,match1,match2b,controls1,turnover1,space1,bodies1}`, `evidence\route77-coverage1.json`, `runs\route77Keys3\compared.json`, `runs\route77Pixel1\pixel.json`, `evidence\route77warm1\{warm1,quality1,run}.json`.
- Berth77: `trees\berth77`, `trees\berthpair77`, `runs\berth77Check1\|2\|Queue1\|Meter1\|Seed1`, `evidence\berth77-bounds1b.json`, `berth77-bounds1.md`.
- Cedar: `trees\cedar`, `runs\cedarSource3\verified.json`, `runs\cedarBuild4\built.json`, `evidence\cedarA1\|B1\|F1\audit1.json`, `runs\cedarA1\|B1\|F1\*`.
- Delta5: `trees\delta5`, `runs\delta5Build2\built.json` `f0c29572…`, EXE `9a3b956a…`; `evidence\delta5-source1.json` `f3a6966f…`; `delta5Build1` archived ticket `d911790a…`.
- Cache cleanup: `runs\cacheRecovery1\{manifest,verified}.json`; `evidence\cache-refs*.json`; `cache-placement1.md`; `cache-scope*.json`; `evidence\cargo-*.json`.
- Coordination: `R:\Vodka-C6-Coord\periods.jsonl` (573+ entries), notes, `README.md`, `hold.ps1`.

## Integrity notes
- SHA-256 reproducibility: PE timestamps/CodeView GUIDs differ on rebuild; compare build ID, source, `.text` and PDB pair (C3B portable normalisation example).
- Never treat a directory junction as a backup (`%LOCALAPPDATA%\Vodka-C5-Tide-076-1`).
- Large raw evidence (private caches, profiles, title shader inventories, PDBs) stays under `R:\Vodka-C6\{profiles,trees,runs,build,stage,evidence}` and `E:\Vodka\...`; nothing private/sensitive should be copied into public packages (except this approved docs set per user direction — see [`../maintenance/separation.md`](../maintenance/separation.md)).
