@echo off
setlocal EnableExtensions

REM ===== EDIT THESE TO MATCH YOUR MACHINE =====
set "PG_BIN=C:\Program Files\PostgreSQL\17\bin"
set "PGHOST=127.0.0.1"
set "PGPORT=5432"
set "PGUSER=Ator"
set "PGPASS=Pass"
set "BACKUP_DIR=C:\Program Files\Legacy_DB"
set "OWNER_ROLE=Ator"

echo ==================================================
echo [INFO] Restoring all .backup files in: %BACKUP_DIR%
echo ==================================================

for %%F in ("%BACKUP_DIR%\*.backup") do (
  echo --------------------------------------------------
  echo [STEP] Preparing database: "%%~nF"  from "%%~nxF"

  setlocal DisableDelayedExpansion
  set "PGPASSWORD=%PGPASS%"

  REM Drop DB if exists (ignore if missing)
  "%PG_BIN%\psql.exe" -h "%PGHOST%" -p %PGPORT% -U "%PGUSER%" -d postgres -v ON_ERROR_STOP=0 ^
    -c "DROP DATABASE IF EXISTS \"%%~nF\";" >nul 2>&1

  REM Create DB (no OWNER to avoid role-not-found failure)
  "%PG_BIN%\psql.exe" -h "%PGHOST%" -p %PGPORT% -U "%PGUSER%" -d postgres -v ON_ERROR_STOP=1 ^
    -c "CREATE DATABASE \"%%~nF\";" >nul 2>&1

  if errorlevel 1 (
    endlocal
    echo [ERROR] Failed to create database "%%~nF".
    echo         See: %TEMP%\%%~nF_pg_restore.err
  ) else (
    REM Try to set owner; ok if it fails
    "%PG_BIN%\psql.exe" -h "%PGHOST%" -p %PGPORT% -U "%PGUSER%" -d postgres -v ON_ERROR_STOP=0 ^
      -c "ALTER DATABASE \"%%~nF\" OWNER TO %OWNER_ROLE%;" >nul 2>&1

    REM Restore into the DB
    "%PG_BIN%\pg_restore.exe" ^
  --host "%PGHOST%" --port %PGPORT% --username "%PGUSER%" ^
  --dbname "%%~nF" ^
  --clean --if-exists ^
  --no-owner --no-privileges --disable-triggers ^
  --verbose "%%~fF" 1>"%TEMP%\%%~nF_pg_restore.out" 2>"%TEMP%\%%~nF_pg_restore.err"

    if errorlevel 1 (
      endlocal
      echo [ERROR] Restore failed for %%~nxF
      echo         OUT: %TEMP%\%%~nF_pg_restore.out
      echo         ERR: %TEMP%\%%~nF_pg_restore.err
    ) else (
      endlocal
      echo [SUCCESS] Restored %%~nxF into %%~nF
      echo          OUT: %TEMP%\%%~nF_pg_restore.out
      echo          ERR: %TEMP%\%%~nF_pg_restore.err
    )
  )
)

echo ==================================================
echo [DONE] All .backup files processed.
echo ==================================================
if not defined NOPAUSE pause
endlocal
exit /b