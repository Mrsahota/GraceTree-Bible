@echo off
setlocal
cd /d "%~dp0"
title Grace Tree Bible - Android

echo ==============================================
echo   Grace Tree Bible - Android launcher
echo ==============================================
echo.

set "EXPECTED_BRANCH=arena/6127a8c9-gracetree-bible"
for /f "delims=" %%B in ('git branch --show-current 2^>nul') do set "CURRENT_BRANCH=%%B"
if /I not "%CURRENT_BRANCH%"=="%EXPECTED_BRANCH%" (
  echo ERROR: Wrong Git branch: %CURRENT_BRANCH%
  echo Please switch to %EXPECTED_BRANCH% in GitHub Desktop, then try again.
  echo.
  pause
  exit /b 1
)

where flutter >nul 2>nul
if errorlevel 1 (
  echo ERROR: Flutter was not found in PATH.
  echo Open Flutter Command Prompt or configure Flutter in PATH, then retry.
  echo.
  pause
  exit /b 1
)

echo Checking Android device connection...
call flutter devices
echo.
echo Resolving project packages (this may take a moment)...
call flutter pub get
if errorlevel 1 (
  echo.
  echo ERROR: flutter pub get failed. Read the error above.
  pause
  exit /b 1
)

echo.
echo Launching Grace Tree Bible on device 1900660002642...
echo Keep this window open while using the app. Press q here to stop Flutter.
echo.
call flutter run -d 1900660002642
set "RUN_EXIT=%errorlevel%"

echo.
if not "%RUN_EXIT%"=="0" (
  echo Flutter exited with code %RUN_EXIT%. Review the error above.
) else (
  echo Flutter run finished.
)
pause
exit /b %RUN_EXIT%
