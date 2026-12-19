# BTHW.VI v1.0.44 · Local optimized build record

[First launch](../README.md) · [Research and charts](research/README.md) · [All measured frame rows](research/results.md)

## Identity

| Field | Value |
|---|---|
| Runtime build ID | `BTHW.VI-1.0.44-delta5Build3-8f9f043` |
| Lineage | Native VODKA 0.7.6 integration, Tide 076 `8f9f0437f590d9f07365eb060d74d7f591271d1c`, plus a nine-file Delta5 and BTHW.VI source change set |
| Release executable | `vodka.exe`, 30,327,808 bytes, SHA-256 `de7068cf3795b45f606052c3479e202e04c02f79ec73a01d0a7981ac11fc3316` |
| Local PDB digest | `d233b6c593f8d7b7d3f1e844b525e8299a58be33e9d71551af5c9a6ce7039052` |
| Build tools | Rust 1.98.1, MSVC Windows x64, DXC 1.10.2611.19, Agility SDK 620, locked offline release, no PGO |
| Launcher revision | 19 December 2026. CMD front end, Windows PowerShell settings session and full startup policy. Executable identity is unchanged by launcher edits. |

The source changes relative to Tide cover `apps/larp/src/{main,run}.rs`, `crates/larp-gpu/src/{dlssfg,host,host/delta,host/delta/tests,overlay,overlay/perf}.rs` and `crates/larp-hle/src/settings/menu.rs`. The build used `cargo build --locked --offline --target x86_64-pc-windows-msvc --release -p larp` with pinned inputs and path remapping. Rebuilding requires the modified sources and dependencies as well as that command.

## What is active?

| Feature | Current status | Evidence boundary |
|---|---|---|
| C4 tight placement and byte-offset RGB32 views | Inherited through Tide; capability and bounds checks apply | [Earlier hardware tests and allocation results](research/cycles-1-4.md) |
| Tide 6 GB profile | Explicit paths and `--profile rtx3050-6gb`; the CMD sets full replay and guarded Auto retention ahead of the profile's lazy defaults | [Effective profile and pipeline waits](research/pipelines.md) |
| Glide | Local launch offers eight recipes when the full set is present. The runtime checks eligibility; `BTHW_GENERIC=1` selects generic. | Earlier full-start logs observed eight. Count successful preparations and actual use separately. |
| RCAS | Strength 0.30, tiled implementation disabled | [Weave offline measurements](research/cycle-5.md) |
| Queue policy | Five subrender workers, host async enabled, Delta **control**. `BTHW_C6_DELTA=overlap` or `full` selects an experimental arm; `off` disables Delta. | [Synthetic ordering and comparative limits](research/cycle-6.md) |
| Effects and population | Three fixed presets share the same graphics policy except scale. Custom overrides only the selected values. | [Settings list](research/pipelines.md#the-test-profile) |
| C6R compiler passes, Cedar alternatives, Berth and Reef | Outside this binary | [Compiler decisions](research/compiler.md) and [system trials](research/cycle-6.md) |

The separate stock-only 0.7.7 identity preview and the earlier WPF launcher are historical builds. The WPF prototype tested detection, settings, dependency handling and backup flow with 64/64 self-checks. The CMD design keeps per-run choices visible and makes the configuration testable with redirected input. The 0.7.7 documents in `upstream/` record comparison provenance.

## Test receipts

| Test | Result | Scope |
|---|---|---|
| `delta5Build3` GPU library | 1,196 passed, 0 failed, 43 ignored | Physical `rgb32_off_grid_gpu_readback` and `tight_copy_gpu_roundtrip` were ignored in **this** suite. Earlier builds ran separate device checks. |
| HLE library | 465 passed, 0 failed, 4 ignored | Host behavior, independent of route performance |
| Dual-queue synthetic tests | Control, overlap and full each returned 98,304 exact words from 24 dispatches; 0/11/11 splits | RTX 3050, debug-layer tests. No gameplay timing inference. |
| Replacement files | 196 files compared between source and build output | File count includes metadata. A prior launch reported `usable=95 with_structure_views=64 with_interface=6 refused=0`; those categories overlap. |
| CMD fixtures | 17 checks with empty game/runtime stand-ins and explicit print-only mode | 44 normalized settings matched the historical reference at each requested scale. Includes Custom defaults and advanced settings, dependency paths, strict masks, preparation preview, retired mode and invalid input. |
| Settings transaction | New profile, four byte-preserving round trips, F10 edit, return code, stale block, interrupted run and three malformed sources checked | Private fixture using the actual INI helper; no gameplay or saves required. |
| CLI test double | Successful Full summary, empty scan, warning, process failure and simulated game exit checked | Exit codes 0, 5, 5, 22 and 17; 25 temporary INI entries present during simulated play; restored afterward. No GPU compilation in this check. |

## What remains to validate

The earlier executable launched and produced both missing-draw and severe-stall evidence under different policies. [The incident report](research/pipelines.md) specifies those settings. The current launcher needs an actual offline preparation pass, two same-path startups, a visual pass, an A/A check and matched gameplay. No current 30 FPS, ghosting cure or comparative gain has been established. Allow saves to finish before closing; the [suspension timeout](research/cycle-6.md) is unresolved.

The [SHA-256 inventory](../BTHW-SHA256.txt) excludes itself, Git metadata and the personal profile. This is a local engineering preview. Publisher runtimes have separate terms. Public packaging requires the corresponding GPL source, review of redistribution rights and exclusion of private build records, tuned artifacts, title-derived caches, personal files and captures.

[Build The Hard Way](https://buildthehardway.org/) · Based on VODKA by skuza-oss and contributors · [GPL-3.0-or-later](../LICENSE) · [Upstream 0.7.6](upstream/VODKA-0.7.6-README.md)
