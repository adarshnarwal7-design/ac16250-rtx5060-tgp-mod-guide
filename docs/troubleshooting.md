# Troubleshooting — Verified Pitfalls on `AC16250`

Every issue below was actually encountered and verified during testing on the `AC16250` (`RTX 5060 Laptop`, `98.06.2a.80.47`).

## 1. GPU Stuck at `~60–65 W` (`~2,166 MHz` avg) Even at Stock `80 W`
- **Symptom:** Time Spy drops to `~10,685` or aborts/runs far below `11,557`; GPU averages `~2,163–2,166 MHz` at `99–100%` load with `Current Power Limit: 60–65 W`.
- **Root cause observed:** Battery was below `100%` (e.g., `68–69%` or `94%`, `Charging = 0`), causing Dell's EC / `NVPCF` to cap Dynamic Boost.
- **Fix:** Charge the battery back to `100%` on AC (or leave plugged in until full) and restart/re-check `nvidia-smi -q -d POWER`.

## 2. Disabling `NVPCF` Locks GPU to `~1,447–1,455 MHz` (`~30 W`)
- **Symptom:** GPU immediately latches at `~1,447–1,455 MHz` / `~29–31 W` even while `nvidia-smi` reports `100.00 W` ceiling.
- **Root cause:** Dell's EC expects the `ACPI\NVDA0820\NPCF` (`NVIDIA Platform Controllers and Framework`) Dynamic Boost handshake. Disabling it triggers a safe-mode EC clamp.
- **Fix:** Re-enable `NVPCF` in Device Manager (`Software devices`) and **Restart Windows** (re-enabling live without a reboot does not clear an active `~30 W` latch on dGPU mode).

## 3. Raising Only `power_max_w` (or `45 / 85 / 100 W`) Does Nothing
- **Symptom:** `nvidia-smi` shows `100 W`, but real load remains capped near `65–80 W`.
- **Root cause:** On Blackwell (`GB20x`) laptops, Dynamic Boost scales off `power_default_w` and `notebook_base_tgp_w`. Leaving `power_default_w = 45.0` keeps Dell's SBIOS clamping below target.
- **Fix:** Raise **all three** Row 2 fields together (`power_default_w=90`, `notebook_base_tgp_w=90`, `power_max_w=100` for `100 W`).

## 4. `100 / 100 / 115 W` Still Caps Around `~97–100.7 W`
- **Symptom:** Even with `power_default_w=100`, `notebook_base_tgp_w=100`, `power_max_w=115`, real draw stalls around `~97–100.7 W` with `0 us` `SW Power Cap`.
- **Root cause:** Read-only VBIOS Power Table **Row 9** (`input_policy_9_max_raw`) is `5052` on `AC16250` vs. `7263` on `AC16251` (`16X`).
- **Fix (benchmark-only, advanced):** Only `7263` + recomputed Object `0x13` `SHA-384`, Directory `SHA-384`, and PCI/NPDS checksums broke past `100.7 W` (verified up to `114.597 W` in DX12 Time Spy). Leave `Row 9` untouched on the recommended `100 W` daily profile.

## 5. `2.6 s` `1,455 MHz / 31 W` Clamp in OpenCL Compute Probes on `115W`
- **Symptom:** Under an OpenCL synthetic burn on `mod_ac16250_115w_row9.rom`, power peaked at `109.74 W` (`t=0.9 s`) then clamped to `1,455 MHz / ~31 W` at `t=2.6 s`.
- **Root cause:** `NVPCF` dynamically pulled `Current Power Limit` down to `95.00 W` during OpenCL compute, while the GPU briefly pulled `104–110 W`, tripping Dell's EC clamp. (It recovered automatically at idle only because **Hybrid Graphics** was ON.)
- **Takeaway:** Always test experimental edits in **Hybrid Graphics ON** mode first — in dGPU-only mode, a `~30 W` clamp can stay latched until reboot.

## 6. `mVolt+` Direct Override Conflicts
- **Symptom:** `mVolt+ Direct` at `115 W` failed to raise actual power beyond `~79–80 W` because it did not raise `power_default_w` or `notebook_base_tgp_w`, and leaving `romOverride00`/`01` populated conflicts with `vbios-loader`.
- **Fix:** Remove any `mVolt+` BIOS override before staging a `vbios-loader` ROM, and do not launch `mVolt+` on top of an active override.

## 7. NvAPI Dump Rejected by `nvbios.exe`
- **Symptom:** `nvbios.exe` reports `TRUNCATED_IMAGE` / `UNSUPPORTED_FORMAT` on a `465,664`-byte NvAPI readback.
- **Fix:** Use a full archival dump (`1,961,983` bytes on the tested `AC16250`). `vbios-loader` strips prefix/trailing regions down to the `916,480`-byte driver payload automatically.

## 8. Driver Branch Compatibility & Reboot Requirement
- Tested working cleanly on NVIDIA **`621.40`** (`32.0.16.2140`) and **`621.47`** (`32.0.16.2147`). Earlier `616.56+` branches introduced the Windows override hook used by `vbios-loader 0.5.0`.
- Always use **Start → Restart** (not Shut down) after `load` or `unload`; `vbios-loader 0.5.0` no longer triggers a live GPU reset.

## 9. `180W` Brick Crossload & Thermal Soak
- On `115 W` pre-PTM (`13,423`), GPU hit `79.8–80.7 °C` (`88.4 °C` Hot Spot) and pre-heated the shared heatpipes, causing CPU power/score to dip (`11,945` vs. `12,890` stock). Cleaning dust + applying `PTM7950` dropped GPU temps `5–7 °C` and allowed the CPU to reach `13,606` (`113.8 W` max burst) in `13,888`.
- **Balanced vs. G-Mode at `100 W`:** Balanced caps CPU harder (`57.5 W` avg vs. `71.2 W` avg in G-Mode) and runs GPU `~6–7 °C` warmer (`73.7 °C` avg vs. `66.5 °C` avg), while losing only `~1.6%` Graphics score (`11,961` vs. `12,159`).

## 10. 3DMark `Monitoring.csv` Does Not Record GPU Power / Hot Spot
- Run `HWiNFO64` (*Sensors-only*) in the background whenever validating wattage, Hot Spot, Memory Junction, `19 V` rail voltage, or `Battery Charge Rate`.
- *(Note: No `OSMB Lock` issue was encountered or logged in this test session.)*
