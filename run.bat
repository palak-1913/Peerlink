@echo off
title CampusMentor - DBMS PBL Platform
echo ===================================================================
echo   CampusMentor - Senior-Junior Connect Platform (DBMS PBL)
echo ===================================================================
echo [1/2] Checking Python environment...
python --version
if %errorlevel% neq 0 (
    echo [ERROR] Python is not installed or not in PATH.
    pause
    exit /b 1
)

echo [2/2] Launching CampusMentor Web Application...
echo Open your browser at: http://127.0.0.1:5000
echo.
python app.py
pause

