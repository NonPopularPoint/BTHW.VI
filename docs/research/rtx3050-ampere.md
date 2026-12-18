# RTX 3050 Laptop / Ampere findings (dedicated)

Machine: Acer Aspire 7, Intel Core 7 240H (10 cores/16 threads, hybrid 6P+4E), 24 GB RAM, Windows 11 build 26200, NVIDIA GeForce RTX 3050 Laptop **6 GB** `10de:25ac` (`subsys 1900 1025`), Ampere GA107, CC 8.6, Wave32, 20 SMs, 65,536 registers/SM, 1.5 MiB L2, 96-bit bus, driver 621.47 (Windows 32.0.16.2147).

## Verified capability results
- **DLSS Super Resolution works** with preset K at 960×544→1920×1080 and 1280×720→1080; 8528 cached creation calls, 0 misses in warm runs; NGX core path + model folders `dlss\`, `streamline\` recognised.
- **DLAA (1.0)** works at 1080p and 1440p when Series S pools allow; it costs ~1.5× the frame time of Quality and heavy VRAM.
- **DLSS-G native is rejected** by Streamline on this card (`not supported` warning), regardless of driver; MFG-Unlocker 1.7.3 (third-party) is not included in BTHW.VI and unverified.
- **FSR upscaling and FSR 2× FG** runtime-reported available (FidelityFX SDK 2.4.0); no verified performance claim on this card.
- **XeSS** loads (libxess 3.0.2); XeSS FG requires `libxess_fg`/`libxell` and is 2× on non-Intel GPUs.
- **D3D12 Agility SDK 1.620 needed**: the host binary exports `D3D12SDKVersion=620`; without `D3D12\D3D12Core.dll` beside the exe, device creation fails with the "SDK version configuration invalid" message. Enhanced barriers required (0x887A0004 if missing). Byte-offset views need the Device15 runtime that 620 provides.
- **HAGS on**, pagefile present, 5,233 MiB DXGI budget / 5,069 target; physical 6,144 MiB.

## Performance envelope on this card (game, verified runs; not a ladder)
- Performance 960×544 K: ~23–26.4 presents/s at 33–43 ms frame times; GPU-active ~33–39 ms; 5,000–5,400 MiB card usage; 1,800/1,800 over 5,069 target under standard route in C6 scope/moving runs; p95 51–57 ms; slowest-1% ~14–16 FPS; >40 ms frames 1,200–1,800 per 120 s.
- Quality 1280×720 K: ~22.6 FPS user estimate (C6 handover); formal matched row not obtained.
- Native 1080p DLAA: 16.75 presents/s (median 59.73 ms, active 57.03 ms) in moving1/native1.
- Cap 60/VSync off/FG off in all rows; best observed single row 26.39 (warm, not quality-matched) and 26.24 (Cedar F1, route-divergent 5-worker test) — neither is an attributable gain.
- Thermal/power: 62.66 W / 76 °C / 1,897 MHz under load; no clock/power throttling explanation for slow bins (warm slowest six: 1,841 vs 1,845 MHz, 58.33 vs 58.51 W, 71.5 vs 71.3 °C, but 85 vs 81.5% util).
- PCIe Gen4 x8 during load; not a known limiter.
- VRAM pressure level 4 (over target band) common at 1080p; pressure levels 0–4 in `cardmem.rs`; textures `1 level down` drops ~3/4 of nearest texture memory.

## Hypotheses that were tested and failed here
- Larger texture/wider load narrowing (safety/upstream), discard hoisting (safety), forced lane pairing (safety/slower), Relay carry (slower), RCAS tiled (faster offline, tiny), quarter splitting (slower), zero-branch removal (not eligible live; nonzero mismatched), mip restore/page policy (no exposed time), heap cuts (wrong arithmetic), warm path (not FPS), driver cache purge (not allowed).
- Stock v0.7.7 PGO claim is from an RTX 3070 8 GB 6C/12T; no 3050 gameplay evidence for stock v0.7.7.

## What to measure next on this card (future work)
1. BTHW.VI v1.0.44 launcher-driven runs vs Tide 076 fallback with the same route and pose-matching gates (A/A first; 1 ms active gate; counterbalanced).
2. Whether `run-performance.cmd`'s stock v0.7.7 policy (tight slabs + PGO-less build) matches or beats Tide's tuned PSO path; specifically the copy-slab/Bind/RT memory differences seen in Route77.
3. Native DLAA feasibility at 30 FPS after any queue/memory work (currently ~1.5× gap).
4. FSR 2× FG as presentation-rate option with honest "Presented" measurement; input latency still unmeasured.
5. Delta5 two-fence queue only after packaged gameplay with matched controls.
