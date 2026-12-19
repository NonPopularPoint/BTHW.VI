# 2 · First launch, missing objects and warm-cache hitches

[Research index](README.md) · [Start here](../../README.md#first-launch) · [Test methods](methods.md)

**For a first run:** use `run-performance.cmd`. Let compilation and world loading finish. If the first trip stutters, save, close normally, wait for the process to exit and restart once using the same folder and CMD. Repeat the same short trip. That gives the runtime a chance to use both the cached results and the history of which pipelines were actually drawn.

This advice has a limit: a known area can still be too expensive for the card, the next area can request new effects, or a cached pipeline can require driver work. The measurements below explain how to tell these apart.

## What gets prepared?

```text
Game shader container → translator + current effects → compiled shader cache
                                                           │
Draw state, formats, root layout, other shader stages ──────┤
                                                           ▼
Previous creations + drawn / quad history → linked pipeline description
                                                           │
                         compatible disk blob ─────────────┤
                                                           ▼
                                     driver creates an in-memory PSO
                                          │                │
                                    kept for use     released if unasked
                                          │                │
                                      ready now      may wait on first draw
```

A **pipeline state object (PSO)** joins program stages and fixed graphics state into something the driver can execute. The same pixel shader can participate in many PSOs. Changing the output formats, depth behavior or quad mask can require another one.

- `prepare-shaders.cmd` uses the Full offline mode. It discovers containers, translates shaders with the baseline screen effects, and checks eligible pipelines using helper stages. A nonzero prepared count and a clean summary mean that pass ran. Skipped shaders and unsupported checks matter. It cannot predict every combination the game will create.
- At startup the game supplies its creations. The runtime can replay earlier descriptions from `created-pipelines.bin` and `created-shaders.bin`; `drawn-pipelines.txt` records requests, and `quad-pipelines.txt` identifies base states used for masks. A large creation list can coexist with very little useful draw history.
- A warm manifest can skip describing a state when a compatible blob is already on disk. Its identity includes the runtime, translation settings, replacements and other relevant inputs. A changed configuration can miss the manifest and still reuse individual blobs. Do not rename blobs or copy histories between unrelated builds.
- Memory limits prevent keeping every variant resident. `warmed=true` can mean a state was already checked or compiled and released. A later draw still needs a live PSO. `being_made=0` at the end of a wait tells you the queue state **then**, not how long the caller waited.

## Clock: did revisiting a path matter?

**Hypothesis.** Two machines or launch folders with the same disk blobs can have very different driver creation costs. We separated serial creation probes from a larger five-process startup cohort. The order A, A, B, B, A distinguishes revisiting a known executable path from merely running later in the sequence.

![Clock: 115.342, 17.407, 118.990, 17.194 and 16.105 seconds across A A B B A](clock.svg)

| Clock series | A first | A revisit | B first | B revisit | A return |
|---|---:|---:|---:|---:|---:|
| Wall seconds | 115.342 | 17.407 | 118.990 | 17.194 | 16.105 |
| User CPU seconds across threads | 1,268 | 188 | 1,326 | 181 | 168 |

The first revisits were about **98 s** and **102 s** shorter in this cohort. Separate serial probes had medians of 5.83 s on fresh paths (3.76–6.06) and 0.48 s on revisits (0.31–0.59). Summed mesh creation work was about 467 worker-seconds initially versus about 20 warm. Parallel workers explain why the sum exceeds elapsed time. Even warm individual creation calls reached about a second. We observed a path-associated warm-up effect; these timings are not predictions of game load time.

**ClockCS and Chime.** Mapping 2,682 compute identities showed that the six largest median gaps *before* creation were the six interface cases. The largest gap was 3,257.5 ms; the leading median creation itself was about 912.5 ms. In a forced retry probe all six initial translations failed before the miss counter incremented. Five involved descriptors used as data and one a divergent wave barrier. Interface reconstruction reproduced the recorded metadata and bytecode. The release probes' isolated failure medians summed to about 596 ms, but other work occupied the gaps. No blanket translation skip was justified.

## Incident reconstruction · 18–19 December

The following sessions used the same Delta5 executable but **earlier launcher policies**. They explain the changes; none validates the new policy in gameplay. Examples below reproduce selected fields from the log, with timestamps in UTC and local paths omitted.

### Missing geometry: the cache existed but the selection was tiny

Quality, full textures, FSR 2× and Delta Full used lazy, drawn-only replay. The runtime found 60,619 descriptions but selected three. An earlier Cedar fixture had selected 5,078 bases plus 756 quad variants. In the incident no Glide state was prepared or recorded. Across 2,531 title frames over 150.0452 seconds after first DLSS, the rate was **16.868 base frames/s**. The audit counted 557,982 direct and 999,626 indirect losses; 120 of 121 intervals contained losses. Those are command counters, not frame counts.

```text
16:19:08.081715  listed=60619 drawn_only=true selected=3 stored_shaders=6
                 queued=3 quad_mask_variants=0 drawn_preloads=3
16:34:26.179072  made=2708 kept_compute=2682 kept_preloaded=14
                 preload_ram_skipped=0 preload_vram_skipped=0
```

**Follow-up:** an isolated RTX replay with a richer preserved history took 122,479 ms and had 8,520/8,520 inventory states ready at its fence, including 13/13 sampled missing keys, all eight tuned states and candidates for three indirect signature families. It recorded 8,512 blob loads and 16 fresh creations, counting additional variants. Signature matches are weaker than exact historical draw identity. This was drawn-only inventory replay without gameplay. The prepared profile was never activated in the player folder.

### Waiting fixed one symptom and exposed another

With geometry and variant waits enabled on a cold Performance run, 51 reporting intervals showed zero drops. The session still registered **42,730.7, 16,765.2 and 4,772.4 ms** stalls. After first DLSS there were 827 stall notifications for 552 distinct keys. Including startup, all 554 unique slow keys appeared in both the cold and preserved draw histories. We found 2,048 same-name blobs whose payloads differed. That ruled out treating a filename match as permission to merge caches.

### Full replay: what did the next starts actually reuse?

| Label and configuration | Listed / extra masks | Shader hits / misses | Loaded with blob / made without | Manifest skips | Kept graphics / compute |
|---|---:|---:|---:|---:|---:|
| `full-q1` · Quality, FSR 2× | 0 / 0 | 0 / 8,823 | 140 / 58,423 | 0 | 11 / 2,682 |
| `full-q2` · Quality, FSR 2× revisit | 83,500 / 7,051 | 8,244 / 2,272 | 4,223 / 5,903 | 79,403 | 1,541 / 2,682 |
| `full-p1` · switched to Performance, FG off | 83,512 / 11,214 | 21,665 / 1,811 | 4,634 / 3,691 | 0 | 1,942 / 2,682 |

![Elapsed log windows: Quality first 274.319 s, Quality revisit 165.497 s, Performance switch 204.767 s](startup.svg)

The clock starts at the log message that previous creations have been queued and stops at `startup queue drained`. It excludes startup before that message and may include game-controlled delays and work submitted later. **It is not time to interactive play.** The first run had no previous list and compiled live creations. The percentage change between rows cannot be attributed to caching alone.

| UTC event pair | Queue report | Drain | Measured seconds |
|---|---|---|---:|
| `full-q1` · 18 Dec | 18:02:23.777802 | 18:06:58.096394 | 274.319 |
| `full-q2` · 19 Dec | 04:48:25.293638 | 04:51:10.790306 | 165.497 |
| `full-p1` · 19 Dec | 05:07:30.336448 | 05:10:55.103067 | 204.767 |

`full-q2` loaded 80,948 manifest entries. A useful checkpoint is the split between 80,433 blob skips in total and the 79,403 skips via the manifest. The latter are a subset. `full-p1` found no matching manifest, yet still skipped 86,410 states with blobs. A zero manifest count alone is not a reason to clear the cache.

```text
full-q2 · selected log fields
04:51:10.790306  made=90551 skipped_with_blob=80433 manifest_skipped=79403
04:52:32.270871  card_mb=5101 budget_mb=5233 target_mb=5069 budget_samples=900
                 over_target_samples=900 at_budget_samples=414 min_headroom_mb=-226
04:53:14.180507  ms=153 kind="graphics_no_depth" rts=2 quad=false tier=3 warmed=true
04:53:24.463352  ms=727 kind="graphics_depth" rts=3 quad=true tier=0 warmed=false
04:53:25.127856  ms=1367 kind="graphics_depth" rts=1 quad=true tier=0 warmed=false
```

The last variant had multiple waiting threads. Summing their durations would overstate the time visible on screen. This session also reached memory pressure level 4. Frame generation accounted for 82 MiB in an earlier sample, but neither that figure nor the hitches isolate FG as the cause of ghosting.

## Current policy and trade-offs

| Decision | Mechanism | Cost or remaining risk |
|---|---|---|
| Full startup, persistent cache | `LARP_LAZY_PIPELINES=0`, `LARP_LAZY_DRAWN_REPLAY=0`, `LARP_WARM_MANIFEST=1` override the built-in lazy profile. | Front-loads work. Unseen states and changed effects can still compile later. |
| Wait for base geometry | `LARP_WAIT_PIPELINES=1` includes world geometry on the tested build with extended watchdog-fed waits. Cull and lasting work retain their dedicated checks. | A required state can pause a frame. Check that the extended-waits log actually says `on=true`. |
| Let non-lasting masks finish on workers | `LARP_QUAD_VARIANT_WAIT=0` allows the already available base to draw while a specialized mask is pending. | LOD fades or partially covered pixels may briefly be drawn whole. `BTHW_STRICT_QUADS=1` requests the strict wait for comparison. |
| Retain selected graphics states | `LARP_PRELOAD_NO_DEPTH=auto` adds eligible zero-color-target shadows to drawn/bake/cull states. The original `drawn` policy missed this class. | Unseen-state RAM and commit floor 4 GiB, drawn floor 2 GiB, 512 MiB recovery margin, 384 MiB card headroom gate when figures exist. More resident work can cost startup and memory. It does not cover every depth-tested state. |
| Keep compute PSOs | `LARP_KEEP_COMPUTE_PSO=1`. First-use dispatches can seed results that later frames require. | Memory cost. Releasing them is an unproven experiment. |

These are launcher changes to `delta5Build3`. Inspect `pipeline/make.rs` (`listed`, `Pending::make`, `release_if_unasked`, `wait_until_ready`), `draw.rs` (`quad_pipeline`) and `pipeline/manifest.rs` for the code paths. The new `auto` and mask choices still need a full two-start, moving-scene and visual comparison. The earlier zero-drop result belongs to a different wait policy.

## The test profile

The Cedar F1 startup line recorded 42 file choices plus environment overrides. The file alone requested 30 FPS, 2× FG, Quality and textures two levels down. The effective launch overrode those. Normalizing the line gives **44 distinct settings** including resolution and sharpening method. `exposure` was not a recognized option. The launchers use the effective choices below, preserving other user options.

| Group | Requested values |
|---|---|
| Output and render | Series S, stream budget 2400, 1920×1080, DLSS K at 0.5 / 0.6666666666666666 / 1.0, RCAS 0.3, mip bias −0.5 |
| Pacing | 60 cap, VSync off, sync interval 1, Reflex Boost, FG off (inactive generator DLSS), frame warp off |
| Effects | Motion blur, depth of field, vignette, aim vignette, dark edges, heat haze, ray reconstruction and neural rendering off |
| Detail and population | Texture detail one level down, draw distance 60%, crowd 65%, traffic 50%, object LOD 0.5 |
| Streaming | Medium, 20 texture upgrades/frame, vehicle and people limits Ultra, weapon High |
| Shadows and light | BVH Low, ray-traced directional/local Low, dynamic RT shadows off, sun shadows Low, particle shadows off, soft shadows Medium, global illumination Medium |
| Other quality | Mirrors, particles, subsurface scattering Low; volumetrics and water High; VRS on, SSRO sample count 1 |

Several quality keys are listed as **untested** by the runtime. Recorded intent does not guarantee a physical change. For example, [VRS did not produce shading-rate commands](cycles-1-4.md). Five subrender workers and the host async queue are runtime choices. The current Delta mode is `control`.

### How to check a launch

Run these in a separate CMD window from the preview folder to **print settings only**. Close that window afterwards. This checks configuration and dependencies without starting the game.

```bat
set "BTHW_PRINT_ONLY=1"
run-performance.cmd
run-quality.cmd
run-native.cmd
run-custom.cmd
```

The CMD resets inherited `LARP_*` options. `scripts\launch.ps1` accepts menu choices, checks the dependencies, and forwards supported environment options. The other 25 keys use a marked last-value block in the title INI. The launcher stages a sibling file, checks for a conflicting edit, keeps backups and removes unchanged tagged entries at exit. F10 rewrites an edited entry without the tag, so it survives. If interrupted, the next launch can recognize a complete stale block. Damaged markers stop launch for inspection. Preparation and print-only mode do not apply this block.

For a real comparison, check the log's `settings` line, actual upscaler dimensions, `hardware profile`, `extended draw and dispatch waits`, `startup cache reuse`, `startup queue drained`, `stall on draw/dispatch`, lost commands and the card-memory windows. If losses recur, diagnose those before interpreting FPS. If stalls persist without compile events, examine frame pacing and memory before retrying the cache.

[Next: recovering the baseline and testing smaller allocations →](cycles-1-4.md)
