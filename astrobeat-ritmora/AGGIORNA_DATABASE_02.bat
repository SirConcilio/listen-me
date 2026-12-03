@echo off
cd /d "%~dp0"
if exist "C:\xampp\php\php.exe" (
  "C:\xampp\php\php.exe" migrate-02.php
) else (
  php migrate-02.php
)
if errorlevel 1 echo ERRORE: controlla MySQL e config.php. Non cancellare il database.
pause
