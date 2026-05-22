# LegalForge AI -- one-command install (Windows PowerShell)
# Provisions BOTH virtualenvs required by the pure-Jac stack:
#   .venv-jac     -> jac-cloud backend (service.jac, jaclang 0.9.x)
#   .venv-client  -> jac-client UI toolchain (legalforge-jac-ui, jaclang 0.15.x)
# Usage:  .\install.ps1

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

Write-Host "================================================" -ForegroundColor Cyan
Write-Host "  LegalForge AI -- pure-Jac setup" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan

# 1) Python 3.12 (Jac runtime requires 3.12+)
$py = $null
try {
    $ver = (& py -3.12 --version) 2>&1
    if ($ver -match "Python 3\.(1[2-9]|[2-9]\d)") {
        $py = "py -3.12"
        Write-Host "[1/3] $ver detected" -ForegroundColor Green
    }
} catch {}
if (-not $py) {
    Write-Host "[1/3] Python 3.12 not found. Installing via winget..." -ForegroundColor Yellow
    winget install --id Python.Python.3.12 -e --accept-source-agreements --accept-package-agreements --silent
    $py = "py -3.12"
}

# 2) Backend venv (.venv-jac): jac-cloud + jaclang 0.9.x walker runtime
if (-not (Test-Path ".venv-jac")) {
    Write-Host "[2/3] Creating .venv-jac (backend walker runtime) ..." -ForegroundColor Yellow
    & py -3.12 -m venv .venv-jac
}
Write-Host "[2/3] Installing backend toolchain into .venv-jac ..." -ForegroundColor Yellow
& .\.venv-jac\Scripts\python.exe -m pip install --upgrade pip --quiet
& .\.venv-jac\Scripts\python.exe -m pip install --only-binary=:all: --no-cache-dir `
    "jaclang==0.9.*" "jac-cloud==0.2.*" byllm python-dotenv `
    --quiet

# 3) Client venv (.venv-client): jac-client + jaclang 0.15.x UI compiler
if (-not (Test-Path ".venv-client")) {
    Write-Host "[3/3] Creating .venv-client (jac-client UI compiler) ..." -ForegroundColor Yellow
    & py -3.12 -m venv .venv-client
}
Write-Host "[3/3] Installing UI toolchain into .venv-client ..." -ForegroundColor Yellow
& .\.venv-client\Scripts\python.exe -m pip install --upgrade pip --quiet
& .\.venv-client\Scripts\python.exe -m pip install --only-binary=:all: --no-cache-dir `
    "jaclang>=0.15" "jac-client>=0.3" `
    --quiet

# 4) .env (optional Gemini key)
if (Test-Path "backend\.env.example") {
    if (-not (Test-Path "backend\.env")) {
        Write-Host "  Creating backend\.env from template ..." -ForegroundColor Yellow
        Copy-Item "backend\.env.example" "backend\.env"
        Write-Host "  >> Optional: edit backend\.env and add GEMINI_API_KEY / GOOGLE_API_KEY" -ForegroundColor Magenta
    }
}

Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "  Setup complete." -ForegroundColor Green
Write-Host ""
Write-Host "  One-command demo (recommended):" -ForegroundColor White
Write-Host "    .\start-demo.ps1" -ForegroundColor Gray
Write-Host ""
Write-Host "  Or run backend / UI in separate terminals:" -ForegroundColor White
Write-Host "    Terminal 1:  .\start-jac.ps1                              # backend on :8000" -ForegroundColor Gray
Write-Host "    Terminal 2:  cd legalforge-jac-ui; ..\.venv-client\Scripts\jac.exe start    # UI on :3000" -ForegroundColor Gray
Write-Host ""
Write-Host "  Open: http://localhost:3000   Login: analyst / analyst123" -ForegroundColor White
Write-Host "================================================" -ForegroundColor Cyan
