# LegalForge — Jac-client UI (exact same screens as frontend-ui)
# Prereq terminal 1:  cd D:\JacHACS; .\start-jac.ps1
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot
$env:PYTHONPATH = (Resolve-Path "..").Path
# Prereq: backend on 8000 (..\start-jac.ps1). Walker API: lib/api.cl.jac -> http://127.0.0.1:8000
# --api_port 8001 avoids binding Jac's dev API on 8000 (already used by service.jac).
& "..\.venv-client\Scripts\jac.exe" start main.jac --dev --port 3000 --api_port 8001
