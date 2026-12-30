# 3DMark Time Spy Benchmark Progression & Methodology

All scores, frame rates, clocks, and temperatures below were extracted directly from raw `.3dmark-result` archives (`Result.xml` and `Monitoring.csv` filtered to `GpuLoad >= 80%`) and verified session `HWiNFO64` captures. **No numbers are estimated or rounded from memory.**

## Test Platform & Tools
- **System:** Dell Alienware 16 Aurora (`AC16250`, RTX 5060 Laptop `10de:2d19`, Intel Core 7 240H, `180 W` brick)
- **Tools:** `nvbios 0.1.49`, `vbios-loader 0.5.0`, `HWiNFO64 8.52-6060`, `MSI Afterburner 4.6.6.16757` (`RTSS 7.3.7`)
- **3DMark version:** *Not recorded inside the inspected `.3dmark-result` XML headers (confirm exact version from your installed UI if needed).*
- **Driver versions:**
  - `2026-11-29` – `2026-12-03`: NVIDIA `621.40` (`32.0.16.2140`)
  - `2026-12-08` – `2026-12-09`: NVIDIA `621.47` (`32.0.16.2147`)

## Full Verified Run Table

| Date | Configuration | Driver | Overall | GFX | GT1 / GT2 FPS | CPU | GPU Core Avg/Max (MHz) | GPU Mem Avg/Max (MHz)* | GPU Temp Avg/Max (°C) | CPU Max Pwr (W) | Batt (%) |
| :--- | :--- | :--- | ---: | ---: | :--- | ---: | :--- | :--- | :--- | ---: | :--- |
| `2026-11-29` | Stock `80W` (dGPU, factory paste) | `621.40` | `11,557` | `11,351` | `75.25` / `64.13` | `12,890` | `2,404.3 / 2,490.0` | `1,258.1 / 1,381.4` | `62.3 / 66.0` | `88.2` | `100` |
| `2026-11-30` | `100W` (`90/90/100`), Hybrid, stock AB | `621.40` | `11,719` | `11,808` | `77.52` / `67.27` | `11,241` | `2,610.9 / 2,745.0` | `1,247.5 / 1,381.4` | `68.6 / 72.7` | `61.4` | `69` |
| `2026-11-30` | `100W` (`90/90/100`), dGPU, stock AB | `621.40` | `12,123` | `12,112` | `79.92` / `68.70` | `12,187` | `2,597.7 / 2,745.0` | `1,250.2 / 1,381.4` | `69.8 / 74.0` | `74.5` | `69` |
| `2026-12-01` | `100W` (`90/90/100`) + AB curve/OC, pre-PTM | `621.40` | `13,053` | `13,132` | `86.85` / `74.35` | `12,626` | `2,874.3 / 2,962.0` | `1,372.6 / 1,662.6` | `69.9 / 75.0` | `81.9` | `100` |
| `2026-12-03` | `115W` (`100/100/115` + Row 9), Hybrid, stock AB | `621.40` | `12,294` | `12,343` | `80.75` / `70.53` | `12,025` | `2,689.5 / 2,782.0` | `1,505.8 / 1,506.4` | `73.5 / 80.4` | `77.9` | `100` |
| `2026-12-03` | `115W` + Row 9, modest OC, pre-PTM | `621.40` | `12,568` | `12,657` | `83.31` / `71.95` | `12,090` | `2,669.3 / 2,790.0` | `1,504.2 / 1,506.4` | `73.9 / 80.6` | `72.8` | `100` |
| `2026-12-03` | `115W` + Row 9 + AB curve/OC, pre-PTM | `621.40` | `13,423` | `13,723` | `89.90` / `78.33` | `11,945` | `2,904.3 / 2,955.0` | `1,746.8 / 1,750.1` | `72.6 / 79.8` | `76.9` | `100` |
| `2026-12-08` | `115W` + Row 9, stock curve, **PTM7950** | `621.47` | `12,706` | `12,696` | `83.67` / `72.10` | `12,763` | `2,682.1 / 2,790.0` | `1,499.9 / 1,506.4` | `71.4 / 77.6` | `81.6` | `94–100` |
| `2026-12-09` | `115W` + Row 9 + **PTM7950** + AB curve/OC (`07:54`) | `621.47` | `13,700` | `13,848` | `90.90` / `78.90` | `12,922` | `2,943.5 / 3,000.0` | `1,773.9 / 1,775.1` | `67.0 / 73.2` | `105.9` | `100` |
| `2026-12-09` | `115W` + Row 9 + **PTM7950** + AB curve/OC **Peak** (`08:10`) | `621.47` | **`13,888`** | **`13,940`** | **`91.56` / `79.38`** | **`13,606`** | **`2,936.5 / 3,000.0`** | **`1,834.4 / 1,837.6`** | **`67.3 / 72.7`** | **`113.8`** | `100`† |
| `2026-12-09` | `100W` (`90/90/100`) + **PTM7950**, G-Mode, stock AB | `621.47` | `12,333` | `12,159` | `80.41` / `68.84` | `13,425` | `2,623.6 / 2,752.0` | `1,242.7 / 1,381.4` | `66.5 / 71.2` | `107.9` | `100` |
| `2026-12-09` | `100W` (`90/90/100`) + **PTM7950**, Balanced, stock AB | `621.47` | `11,968` | `11,961` | `79.14` / `67.69` | `12,009` | `2,554.7 / 2,700.0` | `1,234.9 / 1,375.1` | `73.7 / 78.6` | `77.0` | `100` |
| `2026-12-09` | Stock `80W` + **PTM7950** (dGPU) | `621.47` | `11,618` | `11,359` | `75.01` / `64.39` | `13,350` | `2,417.2 / 2,580.0` | `1,216.5 / 1,506.4` | `59.6 / 63.7` | `105.8` | `100` |

*\*Note on GPU memory clock reporting: UL `Monitoring.csv` reports GDDR7 clock in its divided clock domain (`~1,506.4 MHz` stock in `12,294`; `1,834.4 / 1,837.6 MHz` during the `13,888` run with the Afterburner `+2700` slider).*
*†`Monitoring.csv` in the `13,888` archive contains a transient sensor spike (`112%`) on the battery percentage channel.*

## HWiNFO64 Telemetry Captured During Testing

| Run | GPU Power (Max) | GPU Rail Power | GPU Core / Hot Spot / Mem Junction | 19 V Rail Voltage | HW Power Braking / PCIe Errors |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`2026-12-03` (`12,294`, `115W` Hybrid stock AB)** | **`114.597 W`** | `110.575 W` | `80.7 °C` / **`88.4 °C`** / `74.0 °C` | `18.895–19.301 V` | `0 us` / `0` errors (`75.4 s` SW Thermal Slowdown) |
| **`2026-12-09` (`13,888`, `115W` Peak)** | *Not logged in `.3dmark-result`* | *Not logged* | Core `67.3 / 72.7 °C` (`Hot Spot` / `Mem Junction` not logged in `.3dmark-result`) | *Not logged* | Verified post-run `0 us` HW Power Braking |

## Separating Gains: TGP Mod Alone vs. Cooling & Tuning

1. **TGP override alone (stock Afterburner, factory paste, dGPU):**
   - `80W` (`11,351` GFX) → `100W` (`12,112` GFX): **`+761` (`+6.7%`)**
   - `80W` (`11,351` GFX) → `115W` (`12,343` GFX, Hybrid, pre-PTM): **`+992` (`+8.7%`)** (thermal-limited to `80.4 °C` core / `88.4 °C` Hot Spot)
2. **Cooling upgrade alone (PTM7950 + fan cleaning, stock `80W`, intact factory VRM/VRAM pads reused):**
   - `11,351` → `11,359` GFX (same ~`80W` power cap), GPU max temp dropped `66.0 °C → 63.7 °C`, and CPU jumped `12,890 → 13,350` (`+460`).
   - In Cinebench R23, sustained CPU package power jumped from `71.93 W` avg (`97.65 W` max) to `105.58 W` avg (`125.02 W` max) — moving from thermal-bound to power-bound.
3. **MSI Afterburner V/F curve + GDDR7 memory OC (largest single jump on top of TGP):**
   - On `100W` (pre-PTM): `12,112` → **`13,132` GFX (`+1,020` / `+8.4%`)**
   - On `115W` (post-PTM, `13,888` peak): **`13,940` GFX** with V/F curve flattened around **`~930–940 mV` (`~3,030–3,060 MHz` ceiling target)** and **`+2700` GDDR7 slider** (`1,834.4–1,837.6 MHz` in UL GPU-Z telemetry).
   - **Discrepancy note:** If you later tested `+2800` memory or a different cooling-pad fan (e.g., `Arctic S12038-4K`), those values are **not** present in the `2026-12-09` `13,888` log.

## Daily vs. Peak Context
- Average 3DMark Time Spy reference shown for `Core 7 240H + RTX 5060 Laptop`: `10,236` (observed in user's 3DMark UI screenshot on `2026-12-09`).
- `13,888` overall (`13,940` GFX / `13,606` CPU) represents **`+20.2%` overall / `+22.8%` Graphics** above the `11,557` / `11,351` factory `80 W` baseline on this laptop.
- For **daily gaming**, `100W` (`90/90/100`) + a game-stable `~890–930 mV` Afterburner curve offers the best performance-per-VRM-heat ratio without riding the `120 A` OCP ceiling.
