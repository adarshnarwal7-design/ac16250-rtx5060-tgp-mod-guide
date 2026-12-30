# Rollback & Safe Mode Recovery

Because `vbios-loader.exe` writes only a Windows driver **registry override** (`vbios`) and never flashes the physical EEPROM chip, every edit is 100% software-reversible.

## Option 1: Normal Revert (Windows Boots Cleanly)

1. Confirm **`NVIDIA Platform Controllers and Framework` (NVPCF)** is **Enabled** in Device Manager (`Software devices`).
2. *(Recommended safety habit)* Restart into Dell BIOS (`F2` → `Display`) and enable **Hybrid Graphics** before changing/removing overrides so Intel Graphics can drive the screen if anything resets.
3. Open **PowerShell as Administrator** and run:
   ```powershell
   .\vbios-loader.exe unload --gpu 0 --dry-run
   .\vbios-loader.exe unload --gpu 0
   ```
   *(Or open `vbios-loader-gui.exe`, select GPU `0`, and click **Remove override**.)*
4. Use **Start → Restart** (not Shut down).
5. Verify stock limits are restored:
   ```powershell
   .\vbios-loader.exe verify
   nvidia-smi -q -d POWER
   ```
   Expected on `AC16250`:
   - `stored override: none`
   - `Default Power Limit: 45.00 W`
   - `Max Power Limit: 80.00 W`

## Option 2: Windows Safe Mode Recovery (Black Screen / Code 43 / Boot Crash)

If a bad override crashes `nvlddmkm.sys` during boot (especially if **dGPU-only MUX mode** was left on):

1. **Enter Windows Recovery (WinRE):**
   - Power off the laptop. Power it on and interrupt boot 3 times as soon as the Alienware/Windows spinning indicator appears to trigger **Automatic Repair**, **OR** boot from a Windows 11 USB installer and choose *Repair your computer*.
2. Select **Troubleshoot → Advanced options → Startup Settings → Restart**, then press **`4`** (Safe Mode) or **`5`** (Safe Mode with Networking).
3. In Safe Mode, the NVIDIA override driver is not actively binding the display — open **PowerShell / Terminal as Administrator** and remove the override:
   ```powershell
   .\vbios-loader.exe unload --gpu 0
   ```
4. **Restart normally.** Your laptop boots right back into its untouched factory `98.06.2a.80.47` (`45 / 65 / 80 W`) VBIOS.

## Option 3: Manual Registry Cleanup (If `vbios-loader.exe` Is Unavailable)

Inside Safe Mode (or WinRE `regedit` offline hive), check the NVIDIA display adapter class key:
```text
HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\<INDEX>
```
*(Match the subkey whose `DriverDesc` is `NVIDIA GeForce RTX 5060 Laptop GPU` — `<INDEX>` was `0001` on the tested unit.)*

Delete only these override values added by `vbios-loader`:
- `vbios` (`REG_BINARY`)
- `VixLoaderPreviousEnableGpuFirmware` (`REG_SZ`)
- `EnableGpuFirmware` *(only if a legacy loader set it; `vbios-loader 0.5.0` leaves it unset)*

Then restart Windows and confirm stock `45.00 W / 80.00 W` via `nvidia-smi -q -d POWER`.

## Updating NVIDIA Drivers Cleanly
Always run `vbios-loader.exe unload --gpu 0` and restart **before** performing a clean NVIDIA driver install or DDU wipe, then re-verify stock boots cleanly before reloading your edited ROM.
