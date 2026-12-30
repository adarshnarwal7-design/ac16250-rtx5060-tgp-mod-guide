# Read-only status check for NVIDIA GPU power limits, driver version, clocks, and thermals.
# Makes ZERO registry, driver, or hardware modifications.

$ErrorActionPreference = "Stop"

if (-not (Get-Command nvidia-smi -ErrorAction SilentlyContinue)) {
    Write-Error "nvidia-smi not found in PATH."
    exit 1
}

Write-Host "=== GPU Summary ===" -ForegroundColor Cyan
nvidia-smi --query-gpu=name,driver_version,vbios_version,pci.device_id,temperature.gpu,pstate,clocks.current.graphics,clocks.current.memory,power.draw,power.default_limit,power.min_limit,power.max_limit --format=csv

Write-Host "`n=== Detailed Power & Performance Counters ===" -ForegroundColor Cyan
nvidia-smi -q -d POWER,PERFORMANCE | Select-String -Pattern `
    "GPU Name|Product Name|Current Power Limit|Default Power Limit|Min Power Limit|Max Power Limit|Instantaneous Power Draw|Performance State|HW Thermal Slowdown|HW Power Braking|SW Power Cap|SW Thermal Slowdown"

Write-Host "`n=== NVPCF Device Status ===" -ForegroundColor Cyan
$nvpcf = Get-PnpDevice -FriendlyName "*NVIDIA Platform Controllers*" -ErrorAction SilentlyContinue
if ($nvpcf) {
    $nvpcf | Select-Object Status, Problem, FriendlyName | Format-Table -AutoSize
} else {
    Write-Host "NVPCF device not found." -ForegroundColor Yellow
}

Write-Host "`n=== Battery / AC Status ===" -ForegroundColor Cyan
Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue |
    Select-Object EstimatedChargeRemaining, BatteryStatus | Format-Table -AutoSize
