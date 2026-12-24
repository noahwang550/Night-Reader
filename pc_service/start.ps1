$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $Root

$Venv = Join-Path $Root ".venv"
$Python = Join-Path $Venv "Scripts\python.exe"

if (-not (Test-Path $Python)) {
    Write-Host "First run: creating Python virtual environment..."
    python -m venv $Venv
    & $Python -m pip install --upgrade pip
    & $Python -m pip install -r requirements.txt
} else {
    & $Python -c "import fastapi, uvicorn, qrcode, rarfile, py7zr, charset_normalizer" 2>$null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Installing dependencies..."
        & $Python -m pip install -r requirements.txt
    }
}

& $Python run.py @args
