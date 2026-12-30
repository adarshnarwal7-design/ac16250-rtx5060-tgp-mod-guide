# Alienware 16 Aurora (`AC16250`) RTX 5060 Laptop — 100W–115W Non-Flashing VBIOS Override Guide

A **non-flashing Windows registry override** guide for raising the GPU TGP ceiling on a **Dell Alienware 16 Aurora (`AC16250`, RTX 5060 Laptop `10de:2d19`, Intel Core 7 240H, 180W AC adapter)** from stock **80W** to **100W (recommended daily target)** or **115W (short benchmark-only)** — without touching the physical SPI EEPROM chip (`nvflash` is **never** used for flashing).

> **No firmware, ROMs, `.reg` exports, or executables are hosted in this repository.** Every owner must dump, verify, and edit **their own** stock VBIOS using the official upstream tools linked below.

---

## ⚠️ Disclaimers — Read Before Proceeding

### 1. At Your Own Risk
Modifying GPU power tables and loading unsigned overrides through the NVIDIA driver registry can cause driver crashes (Code 43), black screens (especially in dGPU-only MUX mode), system instability, voided warranty, or permanent hardware failure. **Do not** attempt to flash an edited or cross-model (`AC16251` `16X`) VBIOS onto the physical EEPROM with `nvflash` — your GPU uses PCI ID `10de:2d19` (subsystem `0d351028`), while the `16X` uses `10de:2d59` (subsystem `0d341028`). Always keep an untouched backup of your own factory ROM in a safe location.

### 2. VRM, Power Delivery, and 180W Adapter Disclaimer
Based on teardown PCB inspection and VBIOS table analysis of the tested `AC16250` (`Alienware 0RW6G1 A00` motherboard):
- **CPU VRM:** `onsemi NCP81521` controller + `onsemi NCP302155A` (55 A) Smart Power Stages (`R15` inductors; `PL4703` unpopulated).
- **GPU VRM:** `onsemi NCP81611` controller (`<=4`-phase layout) + pad-cooled DrMOS stages and `8 GB SK Hynix GDDR7`.
- **Hardware protections left untouched:** `1025.0 mV` (`nvvdd_rel_max_mv`), **`120 A` `NVVDD` OCP** (`nvvdd_output_ocp_max_ma` / `nvvdd_output_ocp_rated_ma = 120000`), and `89.0 °C` (`max_operating_temp_c`).
- **No GPU VRM temperature sensor:** Neither `nvidia-smi` nor `HWiNFO64` reports a dedicated GPU VRM MOSFET/inductor temperature on this board. You **cannot** monitor VRM heat in software — if an `80 W`-spec VRM overheats over sustained loads, a MOSFET or `19 V` input capacitor can short **suddenly with zero GPU-core temperature warning**.
- **Estimated resistive ($I^2R$) VRM heating relative to stock `80 W`:** roughly **`~1.55×`** at `100 W` and **`~2.1×`** at `115 W`.
- **180W AC adapter margin:** Raising GPU load to `100 W`–`115 W` leaves less headroom for simultaneous CPU boosts (`Core 7 240H` can draw `88–114 W` in bursts). Monitor `Battery Charge Rate` in `HWiNFO64` for negative discharge under combined load, and expect Dell's Embedded Controller (EC) to clamp clocks (`~1,447–1,455 MHz` / `~30 W`) if limits or battery thresholds are tripped.
- **Avoid FurMark / unattended synthetic burns** on `100 W` or `115 W`, and keep cooling active (elevated/sealed cooling pad and Performance/G-Mode fan profile).

### 3. AI-Assisted Disclosure
This guide, the workflow troubleshooting notes, the read-only PowerShell helper script, and the binary `Row 9` patch analysis were **researched, drafted, and verified with the assistance of an AI coding/hardware-analysis assistant** using live command outputs, `.3dmark-result` archives, `nvbios.exe` JSON dumps, and PCB teardown photos reviewed by the laptop owner. All technical claims are grounded strictly in captured logs and read-only checks, **not** vendor documentation. Independently verify every command, SHA-256 checksum, and byte offset against **your own** dumped ROM before making any change.

---

## Tested Environment

| Item | Verified Value |
| :--- | :--- |
| **Laptop Model** | Dell Alienware 16 Aurora (`AC16250`, SKU `0D35`, board `0RW6G1 A00`) |
| **CPU** | Intel Core 7 240H (10C / 16T: 6P + 4E) |
| **GPU** | NVIDIA GeForce RTX 5060 Laptop GPU (`GB206`, `10de:2d19`, subsystem `0d351028`, 8 GB GDDR7) |
| **Stock VBIOS** | `98.06.2a.80.47` (`45.0 W` Default / `65.0 W` Base / `80.0 W` Max) |
| **AC Adapter** | Stock Dell `180 W` |
| **System BIOS** | `1.18.0` (verified `2026-12-30`; release date `2026-09-29`) |
| **OS Build** | Windows 11 Home Single Language `26H2` (`Build 26300.10253`) |
| **NVIDIA Drivers Tested** | `621.40` (`32.0.16.2140`) for Nov 29 – Dec 3 runs; `621.47` (`32.0.16.2147`) for Dec 8 – Dec 9 runs and current live check |
| **MUX Mode** | Switch to **Hybrid Graphics ON** before loading/unloading; dGPU-only tested for benchmarks |
| **Cooling (Baseline → Peak)** | Factory paste/pads (`Nov 29 – Dec 3`) → fan cleaning + **Honeywell PTM7950** on CPU/GPU dies with intact factory VRM/VRAM pads reused (`Dec 8 – Dec 9`) + sealed cooling pad |
| **Monitoring / Bench Tools** | `HWiNFO64 8.52-6060`, `MSI Afterburner 4.6.6.16757` (`RTSS 7.3.7`), `3DMark Time Spy` |

> **Owner confirmation note:** If you later swapped factory VRM/VRAM pads for thermal putty or upgraded your cooling pad fan after `2026-12-12`, note that those changes were **not** active during the logged `2026-12-09` `13,888` peak benchmark.

### Official Upstream Tools (Download Directly — Never Re-Hosted Here)
- **Offline VBIOS Editor (`nvbios 0.1.49`):** [Panchovix/nvidia-vbios-vix-editor](https://github.com/Panchovix/nvidia-vbios-vix-editor)
- **Windows Registry Override Loader (`vbios-loader 0.5.0`):** [Panchovix/nvidia-windows-vbios-vix-loader](https://github.com/Panchovix/nvidia-windows-vbios-vix-loader)

---

## 100W (Daily) vs. 115W (Benchmark-Only)

| Profile | Row 2 TGP (`Default / Base / Max`) | Row 9 (`input_policy_9_max_raw`) | Real Sustained Draw | Recommended Use |
| :--- | :--- | :--- | :--- | :--- |
| **Stock** | `45.0 / 65.0 / 80.0 W` | `5052` | up to `80 W` | Lowest wear, battery/uncooled use, BIOS/driver updates |
| **100W Override** | **`90.0 / 90.0 / 100.0 W`** | `5052` (stock) | up to `~100 W` | **Best daily gaming target** (with cooling pad + G-Mode or Balanced; leaves headroom under `120 A` OCP and `180 W` brick) |
| **115W + Row 9 Override** | `100.0 / 100.0 / 115.0 W` | `7263` (manual patch + checksum repair) | `~110–115 W` | **Short benchmark-only** — rides near `120 A` OCP and `~2.1×` stock VRM $I^2R$ heat; `180 W` brick has tight crossload margin |

> **Why `100W` + undervolt curve beats `115W` for daily use:** At `100 W` with an Afterburner V/F curve (pre-PTM7950!), this unit hit **`13,132` Time Spy Graphics** (`2,874.3 MHz` avg) — already faster than stock `115 W` (`12,343`) and within ~`5.8%` of the post-PTM `115 W` peak (`13,940`), with dramatically lower VRM current/heat.

---

## Step-by-Step Guide (100W Recommended Path)

### Prerequisites
1. Reboot into Dell BIOS (`F2` → `Display`) and set **Hybrid Graphics = ON** (Optimus).
   - *Why:* If an override ever triggers Code 43 or a black screen, Intel Graphics keeps your desktop usable.
2. Confirm **`NVIDIA Platform Controllers and Framework` (NVPCF)** is **Enabled** in Device Manager (`Software devices`).
3. Ensure the laptop is plugged into AC and battery is charged (charging below `100%` can cause Dell's EC/NVPCF to hold the GPU down to `~60–65 W`).
4. Dump **your own** full factory VBIOS ROM (for example, `1,961,983`-byte archival image — note that NvAPI only exposes a truncated runtime copy that `nvbios.exe` rejects) and save an untouched copy (e.g., `stock_ac16250_backup.rom`) outside your working edits.
5. Download and verify `SHA256SUMS` for `nvbios.exe` (`0.1.49`) and `vbios-loader.exe` (`0.5.0`) from the upstream releases above.

### Step 1: Inspect and Verify Your Stock Dump (Read-Only)
```powershell
.\nvbios.exe verify .\stock_ac16250_backup.rom
.\nvbios.exe fields .\stock_ac16250_backup.rom --json
```
Confirm your stock `AC16250` (`98.06.2a.80.47`) reports:
- `power_default_w`: `45.0 W`
- `notebook_base_tgp_w`: `65.0 W`
- `power_max_w`: `80.0 W`
- `nvvdd_output_ocp_max_ma` / `nvvdd_output_ocp_rated_ma`: `120000` mA (`120 A`)
- `nvvdd_rel_max_mv`: `1025.0 mV`
- `max_operating_temp_c`: `89.0 C`
- `input_policy_9_max_raw`: `5052` (read-only in `nvbios 0.1.49`)

### Step 2: Edit All Three Row 2 TGP Fields Together (`100W` Profile)
On Blackwell (`GB20x`) laptops, raising `power_max_w` alone (or leaving `power_default_w` at `45 W`) leaves Dell's SBIOS/NVPCF clamping real draw at `~65–80 W`. Raise **all three** Row 2 fields together while leaving voltage (`1025 mV`), OCP (`120 A`), and thermal limit (`89 °C`) **untouched**:

```powershell
# Optional dry run first
.\nvbios.exe edit .\stock_ac16250_backup.rom --dry-run `
  --set power_default_w=90 `
  --set notebook_base_tgp_w=90 `
  --set power_max_w=100

# Write edited ROM
.\nvbios.exe edit .\stock_ac16250_backup.rom .\ac16250_100w_profile.rom `
  --set power_default_w=90 `
  --set notebook_base_tgp_w=90 `
  --set power_max_w=100

# Verify integrity checksums before loading
.\nvbios.exe verify .\ac16250_100w_profile.rom
```

### Step 3: Stage the Override (Administrator PowerShell)
Preview changes with `--dry-run`, then load:

```powershell
.\vbios-loader.exe load .\ac16250_100w_profile.rom --gpu 0 --dry-run
.\vbios-loader.exe load .\ac16250_100w_profile.rom --gpu 0
```
*(In `vbios-loader 0.5.0`, the loader writes the `916,480`-byte Blackwell payload to the driver's `vbios` registry value under `HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\<INDEX>` without restarting the GPU live. `--no-restart` is a no-op.)*

### Step 4: Restart Windows and Verify
Use **Start → Restart** (not Shut down with Fast Startup). Then run:
```powershell
.\vbios-loader.exe verify
.\scripts\check-gpu-limits.ps1
```
Expected after reboot:
- `vbios-loader verify`: `The driver is using the stored override (verified byte by byte).`
- `nvidia-smi -q -d POWER`: `Default Power Limit: 90.00 W`, `Max Power Limit: 100.00 W`.
- Enable AWCC **G-Mode** (`Fn + F1`) if benchmarking — AWCC resets profiles after reboot.

### Optional: Why Stock `115W` Stops at `~100.7W` (and What `Row 9` Does)
On `AC16250`, editing Row 2 to `100 / 100 / 115 W` alone makes `nvidia-smi` display `115.00 W`, **yet real draw still hits a wall around `~97–100.7 W`**. Comparing all 20 rows of the `GB20x` Power Table (`v0x40`) against Dell's `AC16251` (`16X`) VBIOS exposed a third difference:
- **Row 9 (`input_policy_9_max_raw` — read-only in `nvbios 0.1.49`):** `5052` on `AC16250` vs. `7263` on `AC16251` (`7263 / 5052 = 1.4376` vs. `115 / 80 = 1.4375`).
- In the tested `98.06.2a.80.47` image, patching `Row 9` at offsets `0x8d5f6` and `0x8d5fa` (`5052` → `7263`) **and** recomputing Object `0x13` `SHA-384` (`0x5e17a`), Directory `SHA-384` (`0x5d409`), and PCI/NPDS checksums (`0x6cbff`, `0x1153ff`) made `nvbios verify` pass (`valid: true`, `dir_sha384: true`) and pushed real DX12 draw up to **`114.597 W`**.
- **Reminder:** Do **not** blindly patch those offsets on a different VBIOS revision, and do **not** run `115 W` as a 24/7 daily profile on the `AC16250`'s `120 A` VRM and `180 W` adapter.

---

## NVPCF Configuration Notes

**Do NOT disable `NVIDIA Platform Controllers and Framework` (NVPCF).**
- When `NVPCF` was disabled in Device Manager on this `AC16250`, Dell's EC detected the missing Dynamic Boost handshake and **hard-clamped the GPU to `~1,447–1,455 MHz` (`~30 W`)** — far worse than stock `80 W`.
- Keep `NVPCF` **Enabled** (`OK | CM_PROB_NONE`). Dell's EC + `NVPCF` automatically manages CPU+GPU power sharing inside the `180 W` brick during games.
- **Note on `mVolt+`:** Testing `mVolt+ Direct` without raising `power_default_w` / `notebook_base_tgp_w` left `NVPCF` clamped near `~79–80 W`; unloading `mVolt+`'s override before loading a `vbios-loader` ROM avoids conflicting registry overrides.

---

## Validation Checklist

Before trusting any override profile, verify in `HWiNFO64` (*Sensors-only*) + `nvidia-smi` + `3DMark Time Spy`:
- [ ] `vbios-loader.exe verify` reports byte-for-byte match (`override-active`).
- [ ] `NVPCF` shows `OK` in Device Manager; Battery is `100%` on AC (`Battery Charge Rate` not steadily negative).
- [ ] `HW Power Braking` and `HW Thermal Slowdown` remain `0 us` in `nvidia-smi -q -d PERFORMANCE`.
- [ ] GPU Core temp stays below `~78–80 °C` (`89 °C` limit untouched) and Core-to-Hot Spot delta stays healthy (`~7–15 °C`; `6.6–7.7 °C` observed on this unit).
- [ ] `PCI Express Error Count` stays `0` in `HWiNFO64`.
- [ ] Remember that `3DMark` does **not** record GPU Power, Hot Spot, or Voltage channels inside `.3dmark-result` — leave `HWiNFO64` logging in the background to capture them.

---

## Benchmark Progression (3DMark Time Spy)

Full methodology, GT1/GT2 FPS, driver versions, and run-by-run telemetry live in [`docs/benchmarks.md`](docs/benchmarks.md).

| Stage / What Changed | Overall | Graphics | CPU | GPU Core (Avg/Max) | GPU Temp (Avg/Max) | Notes |
| :--- | ---: | ---: | ---: | :--- | :--- | :--- |
| **Stock 80W** (dGPU, factory paste, `621.40`) | `11,557` | `11,351` | `12,890` | `2,404.3 / 2,490.0 MHz` | `62.3 / 66.0 °C` | Baseline (`2026-11-29`) |
| **Stock 80W** (dGPU, **PTM7950**, `621.47`) | `11,618` | `11,359` | `13,350` | `2,417.2 / 2,580.0 MHz` | `59.6 / 63.7 °C` | Repaste effect alone at stock 80W |
| **100W Override Alone** (Hybrid, factory paste, `621.40`) | `11,719` | `11,808` | `11,241` | `2,610.9 / 2,745.0 MHz` | `68.6 / 72.7 °C` | Battery `69%` limited CPU |
| **100W Override Alone** (dGPU, factory paste, `621.40`) | `12,123` | `12,112` | `12,187` | `2,597.7 / 2,745.0 MHz` | `69.8 / 74.0 °C` | `+6.7%` GFX vs stock `80W` |
| **100W + PTM7950** (Balanced, stock AB, `621.47`) | `11,968` | `11,961` | `12,009` | `2,554.7 / 2,700.0 MHz` | `73.7 / 78.6 °C` | Quiet daily mode |
| **100W + PTM7950** (G-Mode, stock AB, `621.47`) | `12,333` | `12,159` | `13,425` | `2,623.6 / 2,752.0 MHz` | `66.5 / 71.2 °C` | Daily G-Mode baseline |
| **100W + Afterburner Curve/OC** (factory paste, `621.40`) | `13,053` | `13,132` | `12,626` | `2,874.3 / 2,962.0 MHz` | `69.9 / 75.0 °C` | `+15.7%` GFX vs stock `80W` |
| **115W + Row 9 Alone** (Hybrid, stock clocks, `621.40`) | `12,294` | `12,343` | `12,025` | `2,689.5 / 2,782.0 MHz` | `73.5 / 80.4 °C` | HWiNFO: `114.597 W`, `88.4 °C` Hot Spot |
| **115W + Row 9 + OC/Curve** (pre-PTM, `621.40`) | `13,423` | `13,723` | `11,945` | `2,904.3 / 2,955.0 MHz` | `72.6 / 79.8 °C` | High GPU temp soaked CPU (`11,945`) |
| **115W + Row 9 + PTM7950 + OC/Curve** (peak, `621.47`) | **`13,888`** | **`13,940`** | **`13,606`** | **`2,936.5 / 3,000.0 MHz`** | **`67.3 / 72.7 °C`** | **`+22.8%` GFX / `+20.2%` overall vs stock** (`+2700` Mem slider, `~930–940 mV` curve, sealed cooling pad) |

---

## Safe Mode Rollback

Full recovery instructions (normal uninstall, Windows Safe Mode recovery, manual registry cleanup, and driver-update workflow) are in [`docs/rollback-and-recovery.md`](docs/rollback-and-recovery.md).

Quick normal revert (Administrator PowerShell, ideally with **Hybrid Graphics ON** and `NVPCF` Enabled):
```powershell
.\vbios-loader.exe unload --gpu 0
# Restart Windows (Start -> Restart), then verify stock 45W / 80W:
.\vbios-loader.exe verify
nvidia-smi -q -d POWER
```

---

## Documentation & Scripts
- [`docs/benchmarks.md`](docs/benchmarks.md) — Complete Time Spy run breakdown, TGP-only vs. cooling/OC separation, and unlogged metrics.
- [`docs/rollback-and-recovery.md`](docs/rollback-and-recovery.md) — Safe Mode recovery and manual registry cleanup.
- [`docs/troubleshooting.md`](docs/troubleshooting.md) — Verified pitfalls (`65 W` battery clamp, `30 W` disabled-NVPCF clamp, `Row 9` wall, `mVolt+` conflicts, `2.6 s` OpenCL clamp).
- [`scripts/check-gpu-limits.ps1`](scripts/check-gpu-limits.ps1) — Strictly read-only status script wrapping `nvidia-smi`.

---

## Feedback & Issues
If you test on another `AC16250` (or similar Blackwell laptop), feel free to open a GitHub Issue with your results, BIOS/driver versions, and sanitized logs. **Never attach `.rom` dumps, `.reg` exports, Dell Service Tags, serial numbers, or uncropped screenshots.**
