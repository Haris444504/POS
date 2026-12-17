@echo off
REM One-time setup for the shop laptop (Windows 10/11). Needs Python 3.11+ and Node.js 20+.
cd /d "%~dp0"
where python >nul 2>&1 || (echo Python is not installed. Get it from python.org and tick "Add to PATH". & pause & exit /b 1)
where npm >nul 2>&1 || (echo Node.js is not installed. Get the LTS version from nodejs.org. & pause & exit /b 1)

echo [1/4] Installing backend...
python -m venv backend\.venv || goto :fail
call backend\.venv\Scripts\activate.bat
pip install -q -r backend\requirements.txt || goto :fail

echo [2/4] Building the app...
pushd frontend
call npm install --no-audit --no-fund || (popd & goto :fail)
call npm run build || (popd & goto :fail)
popd

echo [3/4] Preparing the database...
pushd backend
python -c "from app.services.bootstrap import run_migrations; run_migrations()" || (popd & goto :fail)

echo [4/4] Create the administrator account
python -m app.cli create-admin --username admin
popd
echo.
echo Setup finished. Run start.bat to open the shop.
pause
exit /b 0
:fail
echo Setup failed. Scroll up to see the error.
pause
exit /b 1
