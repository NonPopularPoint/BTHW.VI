# Experiment Registry (all cycles)

Format: ID · Cycle/date · problem → hypothesis → approach → evidence (artifacts) → result → decision/status. Status labels per master README. Where an experiment failed, the reason is stated. "Presents/s" numbers are single-run or single-pair observations unless marked otherwise. Every ID can be searched in the raw ledgers/runs cited.

## A. Rendering, shaders, compiler

| ID | Cycle/Date | Hypothesis & approach | Evidence | Result & why | Status |
|---|---|---|---|---|---|
| X-C3-fieldprobe | C3B/C4 14–15 Dec | Tuned alternate shaders for `a53a7977fe762268` (irradiance indirect) faster | `cycle3/b/evidence`, C3B report; C4 report | All three alternates slower than production on live inputs; output equality only on inactive/different scopes → reject | REJECTED |
| X-C4-VRS | C4 15 Dec | VRS/tier-2 rate could reduce shading | `cycle5` ledgers; C4 report | Game `vrs_enabled` does not submit D3D12 shading rates; no RSSetShadingRate call → no effect | REJECTED |
| X-C4-traceRT | C4 15 Dec | Trace/RaytracingResolve shaders contain real trace calls | `rtmap.py`, diagnostic-40 | 109 DXIL disassembled, 64 with trace sites; replacement program stretches 0.55/0.48 ms; not all RT cost | CLOSED (scope knowledge) |
| X-C4-KvsM | C4 15 Dec | DLSS preset M cheaper than K with acceptable quality | series 40 | K 2.13 ms vs M 4.16 ms (first sweep); later 1.318 vs 2.121 ms different sequence; no image equivalence | REJECTED (keep K) |
| X-C5-earlyalloc | C5 15 Dec | Move reservations into producing straight-line region (phase 67) | `cycle5` `early.ps1`, `meshearly1/2`, commit `efff900` | meshnull qualified 2 shaders; meshearly1 51 trials/36 active/55 indirect omissions invalid; ABBA −9.6%, BAAB +9.9% no gain → stop | REJECTED |
| X-C5-beam | C5 15 Dec | Pair guest lanes into one host thread for irradiance/shadows | `beam`, `wavesame1/2` | Forced pairing unqualified: empty-first window refused 6/6; corrected `473a7c4` passed tests; wavesame2 armed once but no output file, 17 indirect losses → no result; full pairing later broken (Relay) | REJECTED |
| X-C5-export | C5 15 Dec | Move vertex write region to producing edge in phase-67 meshes | `gxnull1`, `exports.ps1`, `verify_exports.py` | 10 eligible shaders; gx null run: 64/64 armed, 2.9 GB compared, no mismatch, but 46 direct omissions invalidated; no timing pass | REJECTED |
| X-C5-materialforecast | C5 15 Dec | Predict missing material PSOs from creation inventory | `materialworld1`, `material2`, `a310745` | Off 0 / on 46 prepared; no first request logged, no new drawn keys, live run not matched; retrospective selection | DEFERRED (opt-in only) |
| X-C5-relay-carry | C5 16 Dec | Carry masked half-OR via uniform phi to eliminate Wave64 mailbox | `relaywalk1`, `relay_proof.py`, commit `16c089a` | 72 arms zero mismatch; carry +3.42% faster? no — slower (+3.42% Δ); full pair +123.94% → reject | REJECTED |
| X-C5-weave-rcas | C5 16 Dec | Tiled HDR RCAS (groupshared 10×10) faster than direct | `R:/Vodka-C5/runs/weave1` | 560 checks exact; tiled 198.256 µs vs direct 221.184 µs, tiled won 64/64 pairs; existing `LARP_SHARPEN_RCAS_TILE` default off | DEFERRED (opt-in; still in v0.7.7) |
| X-C5-glide | C5 15–16 Dec | 8 startup-armed tuned PSOs (Forge recipes) improve pacing | `world-glideon1/off1`, `glide-pair1.json` | ON 23.8157 vs OFF 23.2007/s, GPU-active +0.48 ms, routes differed → no causal gain | NOT PROMOTED (kept as Tide optional `generic` bypass) |
| X-C5-stride | C5 15–16 Dec | 8 tuned PSO recipes (stride/indexed/direct mesh) | `world-stridewalk1`, `f8cb196` | GPU-active −0.418 ms significant in 52 quartets; pacing −0.223 not significant; no delivered-FPS claim | REFERENCE ONLY (not adopted) |
| X-C5-sprint | C5 15 Dec | 3 startup-armed tuned states (indexed material selection, 2 mesh) | `SPRINT-PREVIEW.md`, `4401cac` | Micro: 80.78→62.63, 369.97→261.22, 78.85→67.01 µs; live 23.4328 vs 23.1444/s, routes apart → no gain | REFERENCE ONLY |
| X-C5-tuner/compiler-lab | C5 15 Dec | Various compiler micro-optimisations (tuner, light, beam, exports, relay) | `cycle5\CYCLE5-WORK.md` | All stopped at offline/live gates; no integration | REJECTED/DEFERRED |
| X-C5-restore | C5/C6 16 Dec | Restore/reuse cached BC textures from mip release instead of re-decode | `restore2`, `restore_plan.py`, `restore_check.py` | 13 cases, 7.74 GB checked, exact; but restore takes ~12.7–13 GB/s, host sampling 1.2–1.24 ms ≥ possible gain; FIFO 64 MiB hits only ~13.3k/30.9k opportunities in trace | DEFERRED (no exposed savings shown) |
| X-C6-canopy | C6 16 Dec | Hot foliage shaders hide a missed CSE / wasted work | `canopy.py`, `canopy1`, `review01` | 22 bodies extracted; 51/128 changed candidate (C6R-01) failed loader sidecar validation 44/44 additions; no runtime substitution | CLOSED (negative for C6R-01) |
| X-C6-prism-latch | C6 16 Dec | Remove provably-never-taken shadow branches / hardware predication | `prism2`, `latch1/2`, `glint1`, `ray1` | Graph proof OK but natural run all DWORD 0x40800000 (zero path not eligible); live nonzero variant (Sun/Ray) mismatched 32/32 ⇒ reject | REJECTED |
| X-C6-sun-ray | C6 16 Dec | Nonzero variant of the 4 NE tests removes branch | `sun_check.py`, `ray_check.py`, `ray.ps1` | 32/32 active trials mismatched (2,094 stable R8 diffs) → reject | REJECTED |
| X-C6-glint | C6 16 Dec | Live A/B of Prism zero-path with guards | `glint1`, `glintwalk1` | Guard routing overhead +0.77–2.3 µs; all active trials zero so no nonzero branch; 1.0 GB compared exact; not eligible | CLOSED |
| X-C6-C6R-01 | C6 16 Dec (research) | Fast-math reciprocal / FMax denominator elimination in hot shaders | `research` patches; `review01-1.json`, `review356-1.json`, `quotient1` | 51/128 changed; 44/44 staged additions lack required promoted-binding declarations; fast-vs-strict GPU quotient 134,217,728 pairs equal but 13.2% one-ULP off exact nearest; sidecars missing → reject | REJECTED |
| X-C6-C6R-03 | C6 17–18 Dec (research) | Exact-address guarded widening of shared-view-clamped scalar loads | `patches/c6r03-widening-exact-v2.patch`, `evidence/c6r03`, `combined` | 37/128 shaders, +309 wide loads, 33 windows, 64 blocks, DXV/ABI 64/64, tests 300/7i; still unapproved for runtime | DEFERRED (unapproved) |
| X-C6-C6R-05 | C6 16–17 Dec | Exact reciprocal rounding at final residual only (NVIDIA-gated) | `patches/c6r05-rcp-final.patch`, `residual1`, `facet1`, `harbor1` | Static: 27/128; all 2^32 bit patterns checked (≤1 ULP raw errors corrected vs nearest-even); live Harbor replay on `a53a`: 96/96 exact outputs but +21.95 µs (+5.81%) slower, 45/48 slower | REJECTED (live slower) |
| X-C6-C6R-06 | C6 17–18 Dec (research) | Sink 64-bit truncation (i64 elimination) | `patches/c6r06-trunc64-v2.patch` | 9/128 shaders, live i64 −849; DXV/ABI 9/9; combined run validated; never run on title | DEFERRED (unapproved) |
| X-C6-C6R-07 | C6 17–18 Dec (research) | Dominating/common-subexpression lane-read CSE | `c6r07-lane-cse` broad patch, then `c6r07-lane-cse-sameblock.patch` | Broad version unsafe (dominance doesn't preserve lane values under divergence); corrected same-block version changed **0/128** top shaders → no effect | DROPPED |
| X-C6-mipfix/restore | C6 16 Dec | Mip cache page policy (Ember) / restore | `ember.py`, `phase` analyses, `refs1` | Scope: mip-copy layer 0.238 ms/frame only; Ember no extra hits under observed-byte envelope | REJECTED as FPS target |
| X-C6-route77 | C6 17–18 Dec | Stock v0.7.7 with motion harness vs Tide lineage | `route77screen2`, `match2b`, `warm1`, `quality1` | Screen2 22.81 vs Grove2 24.54/s (−7.2%, slower 8/8, phases 0/1); warm 26.39/s not comparable (0 poses, level 4, null-view warning) | UNRESOLVED / NOT ADOPTED |
| X-C6-cedar | C6 18 Dec | Remove 15 repeated same-block SSA discards across 7 exact mesh/pixel states | `cedarA1/B1/F1`, `cedarAnchor1` | A 23.6461, B 24.0215, F1 26.239/s; no matched poses (0/180), route divergence before first stick, F1 compute lists 45,747 vs 0, draws −24% → no gain proven | EXPERIMENTAL / NOT PROMOTED |
| X-C6-delta5 | C6 18 Dec | Five-worker async compute with separate upload fence / reduced covered waits | `trees/delta5`, `delta5Build2`, synthetic tests | Control/overlap/full synthetic dual-queue 24 dispatches/98,304 words exact; split=0 vs 11; no packaged gameplay | EXPERIMENTAL / NOT PROMOTED |

## B. Memory, allocation, resources

| ID | Cycle/Date | Hypothesis & approach | Evidence | Result | Status |
|---|---|---|---|---|---|
| X-C1-PSO-floor | C1 14 Dec | Stop graphics PSO retention when DXGI usage within 384 MB of target | `hwdiag.rs`, optimization.md | Implemented; later superseded by C4/tight placement/budget analysis; `gpu_wait_ms` mislabel corrected | SUPERSEDED |
| X-C2-hybrid-preload | C2 14 Dec | Drawn-only + lazy + preload no-depth | C2 logs | selected 5,021 + 743 quad; 5,768 kept; compute 2,682 → baseline policy | ADOPTED (Tide; BTHW Performance profile) |
| X-C3-compact-retry | C3 14 Dec | Bounded re-probe of refused compaction pools | `aacb979`, C3 report | Implemented off-by-default; not measured in gameplay | OPT-IN |
| X-C3B-scratch-trim | C3B 14 Dec | Retire idle upload scratch when card over target | C3B report | 41.25 MiB in-window / 98.50 MiB session gross releases; no causal gain | PART OF C3B (not shipped) |
| X-C3B-diverse-compact | C3B 14 Dec | Avoid repeated failed probes of same heap/size | C3B report | synthetic test reaches alternative fit; no live evidence | OPT-IN |
| X-C3B-shadow-forecast | C3B 14 Dec | Pre-queue 11 correlated shadow states | C3B report | off by default; not measured | OPT-IN |
| X-C4-tight-copies | C4 15 Dec | Small eligible DEFAULT copies use 4 KiB placements not 64 KiB | C4 report, tight pair | Pool backing 337.94 vs 777.94 MiB; placed 106.95 vs 444.75 MiB for 65.9 vs 67.1 useful; GPU-active legacy lower → memory placement gain, not FPS | ADOPTED IN TIDE (and v0.7.7 has its own slabs) |
| X-C4-RGB32-view | C4 15 Dec | Bounded byte-offset RGB32 SRVs on Device15 | `5ceae30`, C4 report | Live example recovered offset 8,704 bytes/405 elements; not full fix | ADOPTED IN TIDE (v0.7.7 has own path) |
| X-C4-loss-forecast / recordPSO | C4 15 Dec | Off-by-default pre-request of 2 loss states / earlier preparation when recording actual deferred command | C4 report | off; no measured elimination | OPT-IN |
| X-C5-alignment-Berth | C6 17–18 Dec | Tiny copies should use smaller aligned placement widths | `berth77Source1`, `berth77Check2`, `berth77Queue1`, `berth77Bounds1b` | Library tests pass; live root-read lifetime not bounded → **enabled arm vetoed** | VETOED (reference only) |
| X-C5-vram-round-1 | C1–C2 | 512 MB shader-heap cut arithmetic | optimization.md | Wrong: 6,363−512 = 5,851 > 5,233; heap ≠ committed; corrected | REJECTED (arithmetic) |

## C. Queue, scheduling, diagnostics

| ID | Cycle/Date | Hypothesis | Evidence | Result | Status |
|---|---|---|---|---|---|
| X-C4-series40-diag | C4 15 Dec | Phase-cost ledgers show where frame time goes | `diagnostic-40`, `rtx3050-design` | Lighting 11.64/10.60 ms, phase 67 8.85/6.70, DLSS 2.13/2.13, K-vs-M, scale fits; content noise 5.1 ms active / 10.1 ms queue between K controls | CLOSED (knowledge) |
| X-C4-associated-loss | C4 15 Dec | Loss states (2 measured) explain missing objects | C4 report, `meshearly1` | Forecast admitted in tests; live losses not eliminated | DEFERRED |
| X-Clock | C6 16–17 Dec | Executable path affects driver compilation time | `clockpath`, `clockfull2/series1`, `clockCS1` | Fresh path 5.83 s vs revisit 0.48 s median; cohort first 115–119 s vs later 16–17 s wall; mesh creation dominates (467 s first vs 20 s warm) | CLOSED (knowledge) |
| X-Seam | C6 16 Dec | Quantify unsent submission gap | `seam1`, `seam-pairs1` | 8.30 ms unsent (before Host::submit 4.69 ms, pre-prep 0.18, uploads 0.93, runs/preludes 1.10, snapshots 0.10, card 1.23, touch/send 0.05); gaps not savings | CLOSED |
| X-Reef | C6 16 Dec | Earlier fixed quarter split reduces wait | `reefwalk2`, `reef_mechanism` | 29 quartets interval +0.52 ms worse [0.06,1.04], only 7/29 faster; first-signal lead not delivered | REJECTED |
| X-Send-audit | C6 16 Dec | Bound submissions 2–3.4 splits/frame, early lead 2.0–4.1 ms | `send-audit1` | Lead is not time saved; readback vetoes 817/84/276/0/188/88 present | CLOSED |
| X-C6-delta-synth | C6 18 Dec | Two queue submission order change exact under synthetic | `delta5Build2` tests | 24 dispatches/98,304 words exact each; split=0 vs 11 | SYNTHETIC OK; no gameplay |
| X-C6-suspend-watch | C6 17 Dec | Suspension timeout after close hides save failure | `watch`, `commits`, `harbor1` | 1,004 ms timeout; callback entered +4.4 ms but none returned before deadline; 13 containers structurally complete; 47 files; no semantic progress | UNRESOLVED (all builds) |

## D. Platform, packaging, launcher, identity

| ID | Cycle/Date | Approach | Evidence | Result | Status |
|---|---|---|---|---|---|
| X-BTHW-runtime-identity | C6 18 Dec | Rebrand stock v0.7.7 to BTHW.VI v1.0.44, own data/cache dirs, journal overlay, honest FG/FPS labels, BTHW user-facing strings | `trees/bthw44` diff (12 files), `runs/bthw44Build5/built.json` | Builds+tests pass; EXE `7a6d1754…` | ACTIVE (preview) |
| X-BTHW-wpf-launcher | C6 18 Dec | Independent WPF launcher (hardware detection, profiles, config JSON, dependencies) | `trees/bthw44/launcher-wpf`, `runs/bthw44LauncherSelftest2.json` 64/64, `bthw44UiSmoke1`, `bthw44DepsTest1` | Worked and tested; **user rejected the web-like GUI** → deprecated for v1.0.44 | SUPERSEDED (kept archive) |
| X-BTHW-cmd-folder | C6 18 Dec | Plain C5-Tide-style one-folder CMD layout in `R:\BTHW.VI`, 5 CMDs incl. interactive custom | `R:\BTHW.VI`, `runs/bthw44Pack2/3`, print-only checks | 226 files; publisher files 29/29 SHA match; print checks pass; custom prompt works with redirected stdin; not yet gameplay-tested | ACTIVE (preview) |
| X-C5-tide-package | C5 16 Dec | Native Tide 076 Preview 1 source+binary ZIPs | `R:\Vodka\packages\Tide-076-preview1`, relocation runs | Delivered; protected fallback | PROTECTED |
| X-C6-stock77-review | C6 17 Dec | v0.7.7 change-family review before adoption | `stock77-review1.md`, `stock77-source1.json`, `stock77Build2` | Targeted adoption only; unprofiled clean build passes 2,750/70i | ADOPTED AS BASE (BTHW.VI) |

## E. Infrastructure / process (successful)

| ID | Cycle/Date | Approach | Evidence | Result | Status |
|---|---|---|---|---|---|
| X-gate | C6 16 Dec | Exclusive shared resource gate for all heavy work | `R:\Vodka-C6-Coord\hold.ps1`, `periods.jsonl` | Enforced; concurrent acquire fails closed; ticket archiving procedure on interruption | ACTIVE |
| X-cache-retire | C6 18 Dec | Verified retirement of 122,752 duplicate historical R test-cache files with independent references | `cachePlan1`, `cacheTrial1`, `cacheRetire1` | 26.29 GB freed after SHA/CRC checks of both references; excluded 157,436 untouched | DONE (no further cleanup authorized) |
| X-cargo-dedupe | C6 16 Dec | Retire 764 redundant generated static compiler files keeping 92 holders | `cargo-retired1`, `cargo-verified1` | +2.78 GB R observed; documented restore path | DONE |
| X-quiet-windows | C6 16–18 Dec | Timed full-team silence for scored sessions | `primary-quiet-*`, `research-quiet-*`, `CEDAR-Q01` | R05-02 ack used; H01/CEDAR-Q01 ack/window used; now expired; fresh ack required before scored run | PROCESS |
| X-bthw-pack3-recover | C6 18 Dec | Recover hung print-only CMD check | `evidence/bthw44Pack3-interrupted-ticket.json`, `bthw44_pack3_recover.ps1` | Ticket archived SHA `6c8c9004…`; no live children | DONE |
