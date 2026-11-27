# CampusMentor PowerShell Launcher
Write-Host "===================================================================" -ForegroundColor Cyan
Write-Host "  CampusMentor - Senior-Junior Connect Platform (DBMS PBL)" -ForegroundColor Yellow
Write-Host "===================================================================" -ForegroundColor Cyan

Write-Host "`n[1/2] Checking Python environment..." -ForegroundColor Green
python --version

Write-Host "`n[2/2] Launching CampusMentor Web Application..." -ForegroundColor Green
Write-Host "Access the application at: http://127.0.0.1:5000`n" -ForegroundColor Cyan

python app.py

