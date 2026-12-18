# Experiment detail — Cycle 6 mechanisms (A–G)

Complements the tabular [`registry.md`](registry.md). All numbers from `R:\Vodka-C6\CYCLE6-WORK.md`, `R:\Vodka-C6-Research\CYCLE6-RESEARCH.md` (research team), run artefacts listed. Status labels per master README. Do not treat any mechanism here as shipped.

## A. Scope → Moving1/Native1 (16 Dec)

`trees/scope` = Tide `f07c341…`, instrumented phase-cost clone. Purpose: collect first complete phase/program GPU-time partition and paging/mip data on 960×544 Performance and true 1920×1080 DLAA.

- Moving1: 23.8313 presents/s, median 41.41 ms, queue 33.06 ms (graphics 15.82 / compute 13.02 / other 4.22), gaps 8.99 ms (unsent 7.0). Lighting 7.86, post 4.54 (DLSS 2.14), trees 4.28, phase 67 2.87, grass 1.82 ms. DxgKrnl (8.5 s, 406,968 records): no paging/trace anomalies; card 4,962–5,000 MiB vs 5,233.
- Native1: 16.7488/s, median 59.73, active 57.03 ms; lighting 17.78, queue 54.81; native RT work: 7,924 TLAS builds, 14,294 refits, 454 rehydrates; card 5,328–5,386 vs budget.
- Mip/cache: 67 pages, 417k events, 37,068 logical misses; **mip-copy layer only 0.238 ms/frame**; a fixed-policy replay suggested better retention policies (e.g. farthest-future 15,301 vs 10,349 in-window hits at 16 MiB) but that is a heuristic on trace, not an exposed saving.
- Ember fit (aging frequency+value): no policy added an in-envelope hit; deferred.
- Verdict: no multi-ms page/copy/sampler target; focus on lighting/geometry/queueing and scheduling gaps.

## B. Witness → Canopy → Prism → Glint/Latch (16 Dec)

- `trees/witness` `f046c3b4…`: 93,998 creation records; natural history 5,078→5,085 base (+7), quads 756 unchanged; 42/42 loaded, 39 blobs, 0 fresh, 49 hits. Found 7 missing drawn states (first-use gaps) covering previously "indirect warning" draws; Goilde 8 tuned blobs cover the 7 historical states at startup.
- `canopy`: 24 exact pre-link shader inputs; 4 leading foliage pairs ≈4.05 ms moving / 6.13 ms native across their program stretches (not PSO-specific).
- `prism`: exact two pinned hot-shader inputs; static constraint shows a zero table entry view (`b129`, table 1 entry 7) whose X steering clips to zero — graph rewrite possible with 66 defs/4 blocks removed, but **natural runs never take the zero path** (glint: every DWORD 0x40800000). Add hardware predication (`latch`) would need 64-bit suppression with a zeroed 8-byte slot, zero-extending only the low dword; grouped inserts cost 6.1–8.4 µs per 32 slots; per-use transitions 133–662 µs.
- `glint` live run: 25.2189/s (diagnostic), guard routing overhead small; zero path not eligible; `ray` nonzero replay: 32/32 mismatches on active `be6c`, 17/26 alpha; 2,094 stable R8 diffs → **REJECT**.
- Verdict: branch feasibility established, runtime benefit not; do not substitute.

## C. Seam → Reef → Watch (16–17 Dec)

- Seam: 22 windows / 2,801 frames on Tide; 29.642 ms timed + 10.377 ms gap = unsent 8.297 + sent-but-not-begun 1.505 + inside 0.574 ms/frame. Before `Host::submit` 4.69 ms; pre-prep 0.18; early uploads 0.93; runs/preludes 1.10; snapshots 0.10; card side 1.23; touch/send 0.06. Copy-queue wait tag common (1.25 ms moving). Not savings; dependency/contention can overlap.
- Reef: CPU-only planner preflight + paired build (`LARP_C6_REEF=paired`); earlier fixed quarter cut at a list boundary. `reefwalk2`: 29 quartets, mean PM interval +0.52 ms [0.06,1.04] (worse), only 7/29 faster → reject. First-signal CPU lead 1.09 ms did not translate to presentation.
- Watch: close-time suspension callback audit; callback entered +4,448 µs then not observed to return before 1,004 ms deadline; 121/150/179/208 save tickets applied/published in FIFO before suspension; 13 containers/47 files structurally complete; semantic progress NOT verified.

## D. Clock → Chime → Soundings → Shoal → Breakwater (16–17 Dec)

- Clock: startup/executable-path/driver-create experiments (see performance history). `clockfull2/series1`: 5 processes, same 8 tuned keys/blobs, first paths 84.77–85.65 s any-mesh, mean concurrent creators 5.40 vs warm 2.15–2.20 with max 825–1,065 ms per create; series A,A,B,B,A 115.3/17.4/119.0/17.2/16.1 s. No FPS.
- `clockCS1`: all 2,682 compute identities mapped; six highest warm before-gap medians are exactly the six interface cases (largest 3,257.5 ms before-gap); creation median leader 912.5 ms; before-gap includes other work/wait.
- Chime/translate/build micro-tools: offline translator/library experiments (see registry).
- Soundings: GPU-map program budget analysis of Schedule/route; used to prioritize C6R candidates by workload coverage (top three native1 budgets touched by C6R-03/05/07 candidates).
- Shoal/Breakwater: synthetic D3D12 checks of specific transforms/flags; no title.

## E. Harbor → Tern → 0.7.7 → Route77 (17–18 Dec)

- Harbor: C6R-05 replay on `a53a7977fe762268` actual indirect dispatch: 96/96 landed and writing; 3,785,490,432 bytes compared, 0 mismatches; original vs clone +2.39 µs (+0.61%); clone vs Facet +21.95 µs (+5.81%) slower, 45/48 → **reject** (exact but slower).
- Tern: shutdown-only diagnostic build `cdfa5795…` (466 HLE tests, 465/5i; no title result). `ternclose1` replays/predicates analysis (see research record).
- v0.7.7/Stock77: see registry `X-C6-stock77-review`; built `stock77Build2` unprofiled (EXE `9e948197…`), 2,750 passed/70 ignored; no gameplay.
- Route77: stock v0.7.7 + scheduling/observability + motion trajectory script; `route77screen2` = 22.81/s slower than prior-root Grove2 (22.77 vs 24.54, −7.2%, 8/8 blocks; phase 0 and 1 both slower). Warm revisit 26.39/s not comparable (0 close poses/groups, VRAM level 4, stderr null view). `match2b` = retrospective phase check (22.774 vs 24.543, slower 8/8; phase 1 23.354 vs 24.873; controls passed). Lead = tight small-copy placement/slab occupancy (Route 450–452 live of 460 slabs; copy pool 670 vs 337 MiB) → Berth77.
- Berth77: v0.7.7-only alignment/veto track; library tests and synthetic queue ordering pass; `bounds1b` says root-read lifetime cannot be inferred → enabled arm vetoed (see registry).

## F. Berth77 (17–18 Dec) detail

- Source `trees/berth77` (detached .7); `berth77Check2` (RTX 3050; 1,487/55i + five GPU invocations; 768 resources/20,935,168 useful bytes; placed 52→27.5 MiB, heap 56→32 MiB; complete reads incl guards, dirty-neighbor/COM hold, clear/partial upload) and `berth77Queue1` (copy-queue ordered waits, split 12+20/24+8, sentinels, retiring slot) both pass at the allocation/synthetic level.
- `berth77Bounds1b` (CPU-only stats/review): .7 additions contain 1,757 direct title SRV entries, 1,900 computed-offset promoted CBV registers; root reads have no per-allocation lifetime bound; cannot infer width from refresh/read-only/first-use; reference width required for shared producers. **Enabled path blocked**; the reference code is documentation only.
- Do not repeat without a positive lifetime read-extent proof.

## G. Cedar → Delta5 → BTHW (18 Dec)

- Cedar (`trees/cedar`, Tide base): 7 exact mesh/pixel pairs with 15 repeated same-block SSA discards removed; 21 DXV-valid. `cedarBuild4`: GPU 1197/43i, HLE 465/5i, two driver preflights (7 original + 7 new blobs), 16 byte-exact RCAS comparisons. A1 23.6461/s, B1 24.0215/s (6/7 alternates used; 0/180 near poses; 1,744/1,800 over target), F1 (5-workers native compute) 26.239/s (0/1800 over target; +45,747 compute lists vs 0 in A/B; route diverged before first stick; draws −24%, dispatches +14.6%). All runs: suspension timeout, pre-capture null-UAV count=0 warning, 13 containers/47 files. **No gain proven.**
- Delta5 (`trees/delta5`, Tide base): `host/delta.rs` irreversible `LARP_C6_DELTA` modes; `delta5Build2` (EXE `9a3b956a…`): GPU 1196/43i, HLE 465/4i; synthetic dual-queue tests exactly 24 dispatches/98,304 words with split 0 (control) vs 11 (overlap/full). **No packaged gameplay**; contains BTHW dev identity and queue code, not production.
- BTHW.VI: see [`../releases/bthw44-preview.md`](../releases/bthw44-preview.md). Builds `bthw44Build4` (GPU 1484/53i, core 30, game 90, HLE 507/5i, CLI 150/2i, shader 290/7i) and `bthw44Build5` (+ shader_output 3/3, final identity EXE `7a6d1754…`). Local CMD package `R:\BTHW.VI` (226 files at time of packaging) assembled with pinned publisher files.
