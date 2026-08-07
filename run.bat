@echo off
title MoneyTrail Version 1 - Created by Deepak Kumar
REM Runs MoneyTrail from source. Works offline: dependencies are only
REM installed if they are actually missing, never on every launch.
cd /d "%~dp0"
python --version >nul 2>&1
if errorlevel 1 (
  echo Python 3.10+ is required. Install it from https://www.python.org/downloads/
  echo and tick "Add python.exe to PATH".
  pause & exit /b 1
)
python -c "import pandas, numpy, openpyxl" >nul 2>&1
if errorlevel 1 (
  echo First run: installing dependencies. This needs internet ONCE.
  pip install pandas numpy openpyxl xlrd pdfplumber pywebview
  if errorlevel 1 (echo Install failed. & pause & exit /b 1)
)
python MoneyTrail.py
pause
