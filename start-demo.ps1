# LegalForge AI -- one-command demo launcher (Windows)
# Spawns the Jac backend (port 8000) and the pure jac-client UI (port 3000),
# waits for both to be healthy, opens the browser, and tails the logs.
#
# Usage:  .\start-demo.ps1
# Stop:   close this window or Ctrl+C (children are cleaned up automatically)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

function Stop-PortListeners($port) {
    Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty OwningProcess -Unique |
        ForEach-Object { Stop-Process -Id $_ -Force -ErrorAction SilentlyContinue }
}

function Wait-Health($url, $what, $timeoutSec = 60) {
    $deadline = (Get-Date).AddSeconds($timeoutSec)
    while ((Get-Date) -lt $deadline) {
        try {
            $r = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 4 -ErrorAction Stop
            if ($r.StatusCode -ge 200 -and $r.StatusCode -lt 500) {
                Write-Host "  $what ready" -ForegroundColor Green
                return $true
            }
        } catch {}
        Start-Sleep -Milliseconds 700
    }
    Write-Host "  $what did not respond within ${timeoutSec}s" -ForegroundColor Red
    return $false
}

Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "  LegalForge AI -- pure-Jac demo launcher" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan

# 1) Prereq venvs
$jacBackend = ".\.venv-jac\Scripts\jac.exe"
$jacClient  = ".\.venv-client\Scripts\jac.exe"
if (-not (Test-Path $jacBackend)) {
    Write-Host "  Missing .venv-jac -- run .\install.ps1 first." -ForegroundColor Red
    exit 1
}
if (-not (Test-Path $jacClient)) {
    Write-Host "  Missing .venv-client -- jac-client toolchain not installed." -ForegroundColor Red
    Write-Host "    py -3.12 -m venv .venv-client" -ForegroundColor Gray
    Write-Host "    .\.venv-client\Scripts\python.exe -m pip install jaclang jac-cloud" -ForegroundColor Gray
    exit 1
}

# 2) Kill any zombie listeners
Write-Host "[1/4] Freeing ports 3000 and 8000 ..." -ForegroundColor Yellow
Stop-PortListeners 3000
Stop-PortListeners 8000
Get-Process -Name esbuild,bun -ErrorAction SilentlyContinue |
    ForEach-Object { Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue }
Start-Sleep -Seconds 2

# 3) Log dir + start backend
$logDir = Join-Path $PSScriptRoot ".logs"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$backendLog = Join-Path $logDir "backend.log"
$uiLog      = Join-Path $logDir "ui.log"

Write-Host "[2/4] Starting Jac backend on :8000 ..." -ForegroundColor Yellow
$env:PYTHONPATH       = $PSScriptRoot
$env:PYTHONIOENCODING = "utf-8"
$env:PYTHONUTF8       = "1"
$backend = Start-Process -FilePath $jacBackend `
    -ArgumentList @("serve", "service.jac") `
    -WorkingDirectory $PSScriptRoot `
    -WindowStyle Minimized `
    -RedirectStandardOutput $backendLog `
    -RedirectStandardError  "$backendLog.err" `
    -PassThru
if (-not (Wait-Health "http://localhost:8000/docs" "  backend" 90)) {
    Write-Host "  Backend log: $backendLog" -ForegroundColor Yellow
    Stop-Process -Id $backend.Id -Force -ErrorAction SilentlyContinue
    exit 1
}

# 4) Start UI
Write-Host "[3/4] Starting pure-Jac UI on :3000 (first run takes ~60s for esbuild) ..." -ForegroundColor Yellow
$uiCwd = Join-Path $PSScriptRoot "legalforge-jac-ui"
$ui = Start-Process -FilePath $jacClient `
    -ArgumentList @("start") `
    -WorkingDirectory $uiCwd `
    -WindowStyle Minimized `
    -RedirectStandardOutput $uiLog `
    -RedirectStandardError  "$uiLog.err" `
    -PassThru
if (-not (Wait-Health "http://localhost:3000/" "  UI" 180)) {
    Write-Host "  UI log: $uiLog" -ForegroundColor Yellow
    Stop-Process -Id $backend.Id -Force -ErrorAction SilentlyContinue
    Stop-Process -Id $ui.Id      -Force -ErrorAction SilentlyContinue
    exit 1
}

# 5) Done
Write-Host ""
Write-Host "[4/4] Demo is live." -ForegroundColor Green
Write-Host "      Backend  http://localhost:8000   pid $($backend.Id)" -ForegroundColor Gray
Write-Host "      UI       http://localhost:3000   pid $($ui.Id)" -ForegroundColor Gray
Write-Host "      Login    analyst / analyst123" -ForegroundColor Gray
Write-Host "      Logs     $backendLog" -ForegroundColor Gray
Write-Host "               $uiLog" -ForegroundColor Gray
Write-Host ""

Start-Process "http://localhost:3000/"

Write-Host "  Press Ctrl+C to stop both servers." -ForegroundColor Yellow
try {
    while ($true) {
        if ($backend.HasExited) {
            Write-Host "  Backend exited (code $($backend.ExitCode))" -ForegroundColor Red
            break
        }
        if ($ui.HasExited) {
            Write-Host "  UI exited (code $($ui.ExitCode))" -ForegroundColor Red
            break
        }
        Start-Sleep -Seconds 2
    }
} finally {
    Write-Host "  Stopping demo ..." -ForegroundColor Yellow
    Stop-Process -Id $backend.Id -Force -ErrorAction SilentlyContinue
    Stop-Process -Id $ui.Id      -Force -ErrorAction SilentlyContinue
    Stop-PortListeners 3000
    Stop-PortListeners 8000
    Get-Process -Name esbuild,bun -ErrorAction SilentlyContinue |
        ForEach-Object { Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue }
}
