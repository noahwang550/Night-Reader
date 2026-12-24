@echo off
setlocal
cd /d "%~dp0"
if not exist ".venv\Scripts\python.exe" (
    echo First run: creating Python virtual environment...
    python -m venv .venv || goto :error
    .venv\Scripts\python.exe -m pip install --upgrade pip
    .venv\Scripts\python.exe -m pip install -r requirements.txt || goto :error
) else (
    .venv\Scripts\python.exe -c "import fastapi, uvicorn, qrcode, rarfile, py7zr, charset_normalizer" >nul 2>&1
    if errorlevel 1 (
        echo Installing dependencies...
        .venv\Scripts\python.exe -m pip install -r requirements.txt || goto :error
    )
)
.venv\Scripts\python.exe run.py %*
exit /b %errorlevel%
:error
echo Startup failed: install Python 3.11+ and make sure PyPI is reachable.
exit /b 1
