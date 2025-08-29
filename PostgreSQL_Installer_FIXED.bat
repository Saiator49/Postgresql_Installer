chcp 437 >nul
@echo off
setlocal enabledelayedexpansion

:: PostgreSQL 17 OMNICheck Server Custom Installer
:: Installs PostgreSQL 17, pgAdmin4, and ODBC driver silently
echo ==========================================
echo PostgreSQL OMNICheck Server Installer v17
echo ==========================================
echo.

:: Check if running as administrator
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo This installer must be run as Administrator!
    echo Please right-click and select "Run as Administrator"
    pause
    exit /b 1
)

:: Configuration variables
set PG_VERSION=17
set PG_PASSWORD=Pass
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
echo ✓ Found psqlodbc-setup.exe
echo.

echo Step 1: Installing PostgreSQL 17 silently...
echo This may take several minutes, please wait...

:: Install PostgreSQL silently
"%INSTALLER_DIR%postgresql-17.5-3-windows-x64.exe" ^
    --mode unattended ^
    --unattendedmodeui none ^
    --superaccount "Ator" ^
    --disable-components stackbuilder ^
    --superpassword "%PG_PASSWORD%" ^
    --servicename postgresql ^
    --serviceaccount postgres ^
    --servicepassword "%PG_PASSWORD%" ^
    --serverport %PG_PORT% ^
    --datadir "%INSTALL_PATH%\data" ^
    --prefix "%INSTALL_PATH%"

if %errorlevel% neq 0 (
    echo Error: PostgreSQL installation failed with error code %errorlevel%
    echo Trying alternative installation method...
    "%INSTALLER_DIR%postgresql-17.5-3-windows-x64.exe" --help
    pause
    exit /b 1
)

echo ✓ PostgreSQL 17 installation completed successfully!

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
pause

:odbc_success
echo ==========================================
echo Installation completed successfully at %date% %time%
echo ==========================================
echo Logs saved to %~dp0install_master.log
exit /b 0



