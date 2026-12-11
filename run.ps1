# One command: build + flash the Kan_sim sender, then open the interactive simulator.
#   .\run.ps1 COM10            flash sender to COM10, then control it
#   .\run.ps1 COM10 -NoFlash   skip flashing (firmware already up to date)
# The receiver is the LED board (IoT-Device firmware); nothing to flash for it here.
param(
    [Parameter(Mandatory = $true, Position = 0)][string]$Port,
    [switch]$NoFlash
)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

$pio = (Get-Command pio -ErrorAction SilentlyContinue).Source
if (-not $pio) { $pio = Join-Path $env:USERPROFILE '.platformio\penv\Scripts\pio.exe' }
if (-not (Test-Path $pio)) { throw 'PlatformIO (pio) not found. Install PlatformIO CLI first.' }

if (-not $NoFlash) {
    & $pio run -e sender -t upload --upload-port $Port
    if ($LASTEXITCODE -ne 0) { throw "Flashing sender to $Port failed (is a Serial Monitor holding the port?)" }
}

python -c "import serial" 2>$null
if ($LASTEXITCODE -ne 0) { python -m pip install -r requirements.txt }

python tools/simulator.py --port $Port
