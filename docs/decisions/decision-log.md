# Engineering Decision Log

Each entry: date · decision · why (evidence) · alternatives rejected · status. `ACTIVE` = shipped in BTHW.VI v1.0.44 Preview; `PROTECTED` = Tide fallback baseline; `SUPERSEDED`/`REJECTED`/`EXPERIMENTAL`/`UNRESOLVED` as labelled.

## D-01 (14 Dec) — Use the launcher's data/cache and runtime folders; verify effective values from logs
- Why: C1 direct CMD bypassed DLSS path/cache; logs showed `LARP_DLSS_PATH unset`, `SuperSampling.Available Some(0)` and 3,828 shader misses (`CYCLE2-REPORT.md`).
- Decision: runtime permanently discovers DLSS/FSR/XeSS/Streamline/bindings/shader-replace and launcher data/cache; every comparison verifies effective settings and input/output sizes from logs/PM, never from `settings.ini`.
- Status: ACTIVE in architecture (Tide/v0.7.7); superseded in detail by stock v0.7.7 discovery paths.

## D-02 (14 Dec) — Trace only after the host is published
- Why: `hwdiag::trace` inside `Host::create` (via `streamline::init`) re-entered `host()` and deadlocked; mistaken for crash.
- Decision: no trace during host creation; event traces after publication only. Tests keep GPU test host free of NV API writes.
- Status: ACTIVE (invariant).

## D-03 (14 Dec) — Drawn-only hybrid pipeline preload is the middle ground
- Why: `LAZY_PIPELINES=1` alone kept 632 PSOs; `=0` queued 93,990; hybrid `LAZY_PIPELINES=1` + `LAZY_DRAWN_REPLAY=1` + `PRELOAD_NO_DEPTH=drawn` kept ~5,000 drawn + 740 quad, loaded 8,450.
- Status: ACTIVE in C2–C5 profiles and Tide launchers (BTHW.VI Performance profile sets `LARP_LAZY_PIPELINES=1`, `LAZY_DRAWN_REPLAY=1`, `PRELOAD_NO_DEPTH=drawn`; Quality/Native use runtime defaults in stock v0.7.7).

## D-04 (15 Dec) — C3 not promoted; C4 memory candidate not promoted
- Why: C3 18.65 vs C2 19.14 presents/s with 23.6% more draws; C4 series-42 B1 +38.9% vs B2 −15.9% raw, flagged stall, content mismatch. The only defensible C4 claim was smaller GPU backing (tight placement −440 MiB pool in a single unscored pair).
- Decision: keep C2 as everyday fallback until C5; record negative results.
- Status: historical.

## D-05 (16 Dec) — Measurement rules (benchmark contract)
- Why: repeated confounding in C3–C4 (content, route, startup warmth); research team and main team independently reached the same standards.
- Decision: PresentMon intervals, full raw series with no slow-frame removal; p50/p95/p99/max; slowest-1% reciprocal; ≥60 s warmup; 120 s captures; movement >ε bins; A/A repeatability (e.g. 1 ms median active) before A/B; counterbalanced order; unmatched runs descriptive only; no microbenchmark→FPS conversion; GPU/CPU/queue time never added; 55/65 GiB planning gate for full warm pair (later superseded on 18 Dec by user: keep only protective 24 GiB floor + hold guards).
- Status: ACTIVE (methodology binding).

## D-06 (16 Dec) — Reject candidates without proven lifetime bounds (Berth77-style) and never guess descriptor widths
- Why: `berth77Bounds1b` showed root descriptors read title-shared allocations with no per-allocation lifetime bound; widening/packing small widths would read out of bounds. Also C3/C4 history: `raw_at_fast`/promoted CBV paths can serve direct, cached, GPU-written or deferred-fill memory.
- Decision: require reference width for shared producers; enabled Berth path blocked; keep code only as reference.
- Status: VETO ACTIVE (don't re-try without a positive lifetime proof).

## D-07 (16 Dec) — Do not use isolated microbenchmark direction as a gameplay veto (user direction)
- Why: user raised screening-bias concern; some transforms flip sign per state; safety/visual failures block an implementation, not a slower µs result.
- Decision: safety/visual/correctness failures disqualify; plausible whole-frame mechanisms with mixed or slower micro-timings may get one controlled gameplay test.
- Status: ACTIVE policy. (However most candidates later failed *safety or output-equality*, not only timing: Sun/Ray 32/32 nonzero mismatches, Relay carry +3.4% slower with equal outputs, C6R-05 Harbor +5.8% slower.)

## D-08 (16 Dec) — Mip-copy/page rewriting not pursued
- Why: Scope moving1 67 page events, 417k events: 37,068 logical misses but mip-copy layer only 0.238 ms/frame; restore synthetic showed host sampling (1.2–1.24 ms) dominates GPU (1.7–2.9 µs); Ember policy added no in-envelope hits.
- Status: REJECTED as a multi-ms target; reference only.

## D-09 (16 Dec) — Reject Relay/Carry and forced wave-lane pairing
- Why: Relay live: 72 arms zero mismatches but carry +3.42%, full pair +123.94% slower; C5 Beam forced pairing: unqualified/incomplete cases, no B.
- Status: REJECTED.

## D-10 (16 Dec) — Reject Reef earlier quarter-cut; keep Seam diagnostics
- Why: Reef 29 quartets: interval +0.52 ms worse, only 7/29 faster; first-signal lead didn't translate to presentation.
- Status: REJECTED.

## D-11 (16 Dec–17 Dec) — Startup/warm-path effect: do not purge or change driver caches; report first vs revisit separately
- Why: Clock experiments: fresh executable path median 5.83 s vs 0.48 s revisit; cohort A,A,B,B,A 115.3/17.4/119.0/17.2/16.1 s. Not FPS, not production attribution.
- Status: ACTIVE guideline.

## D-12 (16 Dec) — Keep Tide 076 as protected fallback and clean baseline (C5)
- Why: natively integrated v0.7.6 (1,193 GPU + 767 app + 5 compat tests); two clean walks 23.28/25.68 presents/s; reproducible packages with checksums; best-documented robust build. No causal gain proven but safest.
- Status: PROTECTED (never overwrite; AppData junction is not a backup; never rerun prepare-tide.ps1 on live profile).

## D-13 (16–17 Dec) — Research candidate compiler transforms require full ABI/sidecar/live validation; none integrated
- Why: C6R-01 snapshot failed 44/44 staged promotion declarations; C6R-03 had missing compiler source/guard issues (v2 fixed feature gate, still unapproved); C6R-06 unapproved; C6R-07 broad superseded, same-block 0/128 changed → dropped; C6R-05 Harbor live replay 0 mismatches but +5.81% slower → rejected.
- Status: REJECTED/DEFERRED; corrected union C6R-03 v2+05+06 = 64/128 shaders (not for use).

## D-14 (17 Dec) — v0.7.7 stock intake: targeted adoption only; never wholesale merge
- Why: `stock77-review1.md`: new default secondary sampler bias, opt-in lighting/P11, PGO unverified on this card, `run --profile` absent, input-script clock differs; default RT compaction & copy-slab reuse may overlap Tide benefits; PGO release comparison only on RTX 3070.
- Decision: keep stock77 as clean reference & basis for unprofiled build; no claim it beats Tide on RTX 3050.

## D-15 (17–18 Dec) — Route77 second-screen regression and warm anomaly documented, no causal claim
- Why: screen2 22.81 presents/s slower than nearest prior-root Grove2 (22.77 vs 24.54, −7.2%, 8/8 blocks, phase 0 and 1 both slower); warm revisit 26.39/s but 0 comparable poses/groups + pressure level 4 + buffer-view null warning.
- Status: UNRESOLVED; evidence retained; not adopted.

## D-16 (18 Dec) — Cedar pixel-discard alternates not adopted
- Why: A 23.6461, B 24.0215, F1 26.239 presents/s, but 0 matched poses, differing draw/dispatch counts (−24%/+14.6% F1), 45,747 compute lists vs 0, recurring null-view warning, suspension timeout.
- Status: EXPERIMENTAL / UNVERIFIED.

## D-17 (18 Dec) — Delta5 overlap/full not adopted into production; no packaged gameplay
- Why: synthetic tests exact, but only 3 controlled tests; no in-title data; user production brief requires verified behaviour.
- Status: EXPERIMENTAL (trees/delta5 only).

## D-18 (18 Dec) — BTHW.VI production base = clean upstream v0.7.7 (not Tide, not delta5)
- Why: user specification (production quality, own brand, stock overlay acceptable, verified settings); stock v0.7.7 is newest upstream, 2,750 tests pass, unprofiled build reproducible; Tide has custom preloaded PSO/Glide lineage that is a separate protection concern; delta5 contains unvalidated queue code.
- Excluded: Delta queue modes, Cedar pixel alternates, Berth77, MFG-Unlocker, Tide-only env keys (`KEEP_COMPUTE_PSO`, `PSO_VRAM_FLOOR_MB`), unmeasured claims.
- Status: ACTIVE foundation (`trees/bthw44`).

## D-19 (18 Dec) — Keep stock v0.7.7 overlay (user direction), brand only
- Why: user offered "you can use default overlays like in vodka 0.7.7"; avoids a large untested UI rewrite and alpha-blending/copy-path risks.
- Decision: default palette `journal`, panel title `BTHW.VI`, `BASE FPS` headline, separate observed-only `Presented` row; never credit configured FG multiplier during re-arm; RR label only when last evaluation used RR. F9 cycles Off→Simple→Full as stock. Position/opacity/3-mode expansion was dropped.
- Status: ACTIVE.

## D-20 (18 Dec) — BTHW.VI launcher: plain one-folder CMD layout like C5 Tide, not a GUI (user direction)
- Why: user rejected the WPF GUI draft as "looks like a website, poor launcher", asked to follow the C5 Tide folder pattern (multiple CMD launchers calling one core script), one proper folder, everything packed, plus fifth interactive custom CMD asking upscaler/scale/FG.
- Decision: `R:\BTHW.VI` one folder; `bthw-launch.cmd` core; `run-rtx3050-6gb-{performance,quality,native,custom}.cmd`; profile under `R:\BTHW.VI\profile\{data,cache,logs}`; `profile\data` holds saves/settings; all publisher DLLs present and hash-verified; `BTHW_GAME_EXE`/`VODKA_GAME_EXE` env override (default `E:\Games\Gross Theft Auto VI\game\game_scarlett_master.exe`). WPF prototype (`trees/bthw44/launcher-wpf`, `stage/bthw44b`) is deprecated for this release, kept as archive.
- Status: ACTIVE for v1.0.44 (local preview only).

## D-21 (18 Dec) — No publication without explicit user approval and larger validation
- Why: production brief; v1.0.44 has no launcher-driven gameplay, visual check, clean-install rehearsal, or measured FPS. Distribution of third-party runtimes must follow their terms; private docs, evidence and research never enter a public package.
- Status: BLOCKING gate.

## D-22 (18 Dec) — Documentation system is private and separate
- Why: user instruction #13–14 (knowledge-base request); `R:\Vodka-C6\docs\engineering\` is outside `R:\BTHW.VI`; `maintenance/separation.md` lists what may never be published.
- Status: ACTIVE.
