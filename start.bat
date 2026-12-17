@echo off
REM Starts the shop server. Phones/other PCs open  http://<this laptop's IP>:8000
cd /d "%~dp0"
if not exist backend\.venv\Scripts\activate.bat call setup.bat
call backend\.venv\Scripts\activate.bat
echo.
echo  Open on this laptop:   http://localhost:8000
echo  Open on phones (same Wi-Fi), use one of these IPv4 addresses with :8000
ipconfig | findstr /i "IPv4"
echo.
echo  Keep this window open while the shop is running. Close it with Ctrl+C to stop safely.
echo.
cd backend
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000
