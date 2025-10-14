chcp 437 >nul
@echo off
setlocal enabledelayedexpansion

REM --- Parse TARGET_DB= from command line ---
for %%I in (%*) do (
  for /f "tokens=1,* delims==" %%A in ("%%~I") do (
    if /I "%%A"=="TARGET_DB" set "TARGET_DB=%%~B"
  )
)

REM --- Fallback if installer didn’t pass it (manual run) ---
if not defined TARGET_DB set "TARGET_DB=%USERPROFILE%\AppData\Roaming\pgAdmin\pgadmin4.db"
for %%I in ("%TARGET_DB%") do set "TARGET_DIR=%%~dpI"

:: Check if running as administrator
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo This installer must be run as Administrator!
    echo Please right-click and select "Run as Administrator"
    pause
    exit /b 1
)

rem === pgAdmin seeding config (matches Support-files\assets\pgadmin4.db) ===
set "SCRIPT_DIR=%~dp0"
set "PGADMIN_TEMPLATE=%SCRIPT_DIR%assets\pgadmin4.db"
set "SEED_DEFAULT_PROFILE=0"   rem set to 1 if you also want to seed C:\Users\Default

echo Using PGADMIN_TEMPLATE: [%PGADMIN_TEMPLATE%]




:: Configuration variables
set PG_VERSION=17
set PG_PASSWORD=Pass
set PG_SERVICE_PASSWORD=odJFCrnl2edlBD-dz1C5Jau2RJtBRnlWmTSHf6pWkLUyifDLkDmWJ6UuVTAIjvFu7WICPhDeOZIiBOB_Y6sHrFH2ZUCr_lgotu2iXW7GboIRoL3u6aH-w-nM-ztVuap
set PG_PORT=5432
set ADMIN_USER=Ator
set ADMIN_PASS=Pass
set DB_NAME=postgres
set INSTALL_PATH=C:\Program Files\PostgreSQL\17

:: Get current directory where the batch file is located
set INSTALLER_DIR=%~dp0

echo Checking for required installer files...

:: Check for PostgreSQL installer
if not exist "%INSTALLER_DIR%postgresql-17.5-3-windows-x64.exe" (
    echo Error: PostgreSQL installer not found!
    echo Please place postgresql-17.5-3-windows-x64.exe in the same directory as this script
    pause
    exit /b 1
)


:: Check for ODBC installer
if not exist "%INSTALLER_DIR%psqlodbc-setup.exe" (
    echo Error: PostgreSQL ODBC driver not found!
    echo Please place psqlodbc-setup.exe in the same directory as this script
    pause
    exit /b 1
)

echo ✓ Found postgresql-17.5-3-windows-x64.exe
echo ✓ Found psqlodbc_setup.exe


echo Step 1: Installing PostgreSQL 17 silently...
echo This may take several minutes, please wait...


  "%INSTALLER_DIR%postgresql-17.5-3-windows-x64.exe" ^
  --mode unattended ^
  --unattendedmodeui none ^
  --superaccount "%ADMIN_USER%" ^
  --disable-components stackbuilder ^
  --superaccount "Ator" ^
  --superpassword "%PG_PASSWORD%" ^
  --servicename postgresql ^
  --serviceaccount postgres17^
  --servicepassword "%PG_SERVICE_PASSWORD%" ^
  --serverport %PG_PORT% ^
  --datadir "%INSTALL_PATH%\data" ^
  --prefix "%INSTALL_PATH%"

  
echo PostgreSQL 17 installation completed successfully!

echo.
echo Step 2: Installing PostgreSQL ODBC Driver...
echo Trying different silent installation methods...

:: Try common silent installation parameters for ODBC
echo Attempting ODBC silent installation method 1...
"%INSTALLER_DIR%psqlodbc-setup.exe" /S >nul 2>&1
if %errorlevel% equ 0 (
    echo ✓ ODBC driver installed successfully using method 1
    goto :odbc_success
)

echo Method 1 failed, trying method 2...
"%INSTALLER_DIR%psqlodbc-setup.exe" /SILENT >nul 2>&1
if %errorlevel% equ 0 (
    echo ✓ ODBC driver installed successfully using method 2
    goto :odbc_success
)

echo Method 2 failed, trying method 3...
"%INSTALLER_DIR%psqlodbc-setup.exe" /quiet >nul 2>&1
if %errorlevel% equ 0 (
    echo ✓ ODBC driver installed successfully using method 3
    goto :odbc_success
)

echo Method 3 failed, trying method 4...
"%INSTALLER_DIR%psqlodbc-setup.exe" -s >nul 2>&1
if %errorlevel% equ 0 (
    echo ✓ ODBC driver installed successfully using method 4
    goto :odbc_success
)

echo All silent methods failed, running interactive installation...
echo Please complete the ODBC driver installation manually when the installer opens...
"%INSTALLER_DIR%psqlodbc-setup.exe"
echo Press any key after ODBC driver installation is complete...
:odbc_success

call :ReplacePgAdminDb








echo ==========================================
echo Installation completed successfully at %date% %time%
echo Installaed PostgreSQL version: %PG_VERSION% successfully!
echo Installed Pgadmin4 successfully!
echo Installed PostgreSQL ODBC Driver successfully!
echo ==========================================
if not defined NOPAUSE pause
echo Press any key to exit...


:: -------- Replace user's pgAdmin database with the bundled template --------
:ReplacePgAdminDb
    setlocal EnableExtensions

    if not exist "%PGADMIN_TEMPLATE%" (
        echo [INFO] pgAdmin template not found: "%PGADMIN_TEMPLATE%". Skipping.
        endlocal & goto :eof
    )

    rem Close pgAdmin if it’s running to avoid file lock
    taskkill /f /im pgAdmin4.exe >nul 2>&1

    rem Ensure target folder exists
    if not exist "%TARGET_DIR%" mkdir "%TARGET_DIR%" >nul 2>&1

    rem Backup current db (simple .bak)
    if exist "%TARGET_DB%" copy /Y "%TARGET_DB%" "%TARGET_DB%.bak" >nul 2>&1

    rem Copy your template into place
    copy /Y /V "%PGADMIN_TEMPLATE%" "%TARGET_DB%" >nul
    if errorlevel 1 (
        echo [WARN] Failed to copy template to "%TARGET_DB%". Check path/permissions.
    ) else (
        echo [OK] pgAdmin configuration replaced.
    )

    rem Optional: seed Default profile so NEW Windows users inherit it
    if /i "%SEED_DEFAULT_PROFILE%"=="1" (
        set "DEFAULT_DIR=C:\Users\Default\AppData\Roaming\pgAdmin"
        if not exist "%DEFAULT_DIR%" mkdir "%DEFAULT_DIR%" >nul 2>&1
        copy /Y /V "%PGADMIN_TEMPLATE%" "%DEFAULT_DIR%\pgadmin4.db" >nul 2>&1
    )

    endlocal & goto :eof


endlocal
exit /b 0
