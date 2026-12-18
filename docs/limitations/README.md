# Known Limitations & Future Research

## 1. Current BTHW.VI v1.0.44 Preview limitations
- **Validation gap:** the CMD launchers were checked in print-only mode and one user test launch reached the menu only (18:18 IST, `profile\logs\bthw-custom-off-8376-9776.log`, ~60 fps/16.7 ms median/18 draws per frame, 0 dropped draws, 3.5 min in menu, no world entry, suspension timeout after close). No world gameplay, visual, save-reload, stability or performance run of v1.0.44 has been performed. Merged saves are in `profile\`: they are user data and must be removed before any public copy.
- **Performance:** no sustained 30 real FPS on any configuration; best verified rows are ~23–26 presents/s on differing routes/workloads. No claim that v1.0.44 (stock v0.7.7, unprofiled) matches or beats Tide on this GPU.
- **Frame generation:** native DLSS-G is unsupported on RTX 30 by Streamline; MFG-Unlocker not included (third-party/unverified); FSR 2× FG is offered in `run-custom.cmd` but its cost/benefit, latency and quality are unmeasured in this package. Base vs presented FPS are shown separately by design.
- **Save/exit:** runtime logs `title: ending (did not finish suspending in time)` after close in every build tested; exit 0 does not prove save completion (Watch analysis). Treat saves with care.
- **Null-view warning:** pre-capture count=0 UAV / buffer-view offset 31216 element 12 left null seen in several Tide/Route77/Cedar runs; may be benign in warm-up but unproven — declared rendering concern.
- **No installer / GUI / automated hardware detection** in v1.0.44: plain CMD layout and fixed defaults; `BTHW_GAME_EXE` must be set if the game is not at the default path. The WPF GUI prototype with hardware detection is archived, not shipped.
- **Overlay:** stock v0.7.7 F9 panel (hidden/compact/detailed) only; no configurable position/opacity; top-left corner fixed.
- **Single hardware target:** all validation done on one Acer Aspire 7 / RTX 3050 6 GB Laptop / Core 7 240H / 24 GB RAM / Windows 11 / driver 621.47. Unknown hardware may need different scale/preset/upscaler; launcher defaults are conservative (FG off, DLSS K, Performance).
- **Runtimes/licensing:** publisher DLLs redistributed as verified copies; their own licences apply; the package must remain GPL-3.0-or-later compliant with upstream attribution.
- **Cache growth:** `profile\cache` grows during use; first launch may compile many shaders/driver pipelines (cold startup can take minutes).
- **Docs:** this knowledge base was assembled from the engineering ledgers, cycle reports, research log and coordination notes; long raw session transcripts were not re-read line-by-line; some artifact hashes are only partially recorded.
- **Build host:** screenshots could not be read by the image-limited build assistant; visual layout decisions were made from text descriptions/user requirements.

## 2. Why 30 FPS was not reached (evidence summary)
- GPU-active time at 960×544 K is ~33–39 ms; to hit 30 FPS (33.33 ms) needs ~6–12 ms/frame removed *before tail margin* (C4 report: 45.66 ms active → ≥12.33 ms to 30 Hz). Diagnostics show lighting ~10–12 ms, phase 67 ~7–9 ms, post ~5 ms, with many smaller contributors; no isolated micro-optimisation (predication, reciprocal rounding, lane pairing, carry, widening, tiling, slab caps) moved delivered FPS in matched controls.
- CPU/scheduling: queue gaps ~2.4–8 ms measured but not proven removable; unsent submission ~7 ms not a saving; talent work overlaps GPU.
- Memory: VRAM pressure (level 4) constant at 1080p; tight placement/in-place slabs reduced backing in one C4 pair without throughput gain; Route77 showed copy-pool/slab regression.
- Confounders: route/pose mismatch, content/draw variation and driver warmth dominate small deltas; no two different builds ever passed pose-matching gates.

## 3. Open research questions & future directions (do not repeat rejected ones without new evidence/safety)
1. **Packaged gameplay of v1.0.44 vs Tide 076** with A/A gate and pose-matching; measure stock v0.7.7 CPU paths on this GPU (Waves 1–3 untested on 3050).
2. **Queue/scheduling:** Delta5 two-fence overlap/covered waits (only after synthetic proof expands to packaged matched runs); five vs six recording threads and the title's own async switch (`LARP_SUBRENDER_WORKERS=5`), per-title startup; sendprep lead only if dependency-closed.
3. **Tiered memory:** vet Berth77 alignment only with a positive lifetime read-extent proof; revisit copy slabs/Bind caps with route-matched memory traces (not Route77 warm, which was not comparable).
4. **Lighting/phase67:** any new algorithmic/compiler idea must pass sidecar ABI, DXIL validation, full output equality and live replay before whole-frame tests; C6R-03/06 remain unapproved, C6R-05 live-slower, C6R-07 dead.
5. **Reconstruction/visual quality:** matched visual captures for DLSS K vs M, RCAS tile on/off, FSR/XeSS paths; acceptable image equivalence must be established before trading quality for time; user-reported vehicle outlines/highlights were never fixed.
6. **Native DLAA feasibility** (16.75/s at 1080p): likely requires the same multi-ms reductions plus dedicated RE workload.
7. **FG honesty:** presented vs base rates, input latency, artifacts; FSR 2× only; DLSS-G on RTX 30 requires third-party unlocker (not shipped).
8. **Suspension/save timeout:** find why callbacks/exit linger ~1 s after close; verify save durability with restoration/back-up tests.
9. **Clean install / portability:** fresh-folder rehearsal; optional `get-runtimes.ps1` install path; ensure `bindings.ini`/profile defaults for new users.
10. **Visual docs mismatch:** if more UI features are requested, design a native-looking compact UI, not a web-like page (user feedback).

## 4. What must not be repeated (with reason)
- Microbenchmark-only shader transforms without ABI/sidecar validation; broad CSE under divergence; forced lane parity; nonzero-branch removal with output diffs; any write/reordering that touches shared roots without lifetime bounds; shrinking heap arithmetic; lowering production resolution/texture quality to claim 30; using warm or single-run unmatched numbers as gains; disabling worker waits/readback vetoes; touching the protected Tide installation/profile; deleting evidence/caches without explicit authorization.
