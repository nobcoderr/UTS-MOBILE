@echo off
cd /d "%~dp0"
where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter SDK belum ditemukan. Tambahkan flutter\bin ke PATH terlebih dahulu.
  exit /b 1
)
where py >nul 2>nul
if errorlevel 1 (
  python tools\setup_platforms.py android
) else (
  py -3 tools\setup_platforms.py android
)
if errorlevel 1 exit /b 1
call flutter pub get
if errorlevel 1 exit /b 1
call flutter analyze
if errorlevel 1 exit /b 1
call flutter test
