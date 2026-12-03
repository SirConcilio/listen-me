@echo off
cd /d "%~dp0"
if exist "C:\xampp\php\php.exe" (
  "C:\xampp\php\php.exe" genera-invito-professore.php
) else (
  php genera-invito-professore.php
)
pause
