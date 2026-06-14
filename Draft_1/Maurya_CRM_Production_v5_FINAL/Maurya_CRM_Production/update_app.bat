@echo off
setlocal enabledelayedexpansion

echo.
echo ╔═══════════════════════════════════════════════════════════╗
echo ║                                                           ║
echo ║    Maurya CRM — Application Update Manager               ║
echo ║                                                           ║
echo ║    Your data is SAFE. Only app files are updated.        ║
echo ║                                                           ║
echo ╚═══════════════════════════════════════════════════════════╝
echo.

REM Check if database.json exists
if not exist "database.json" (
    echo [ERROR] database.json not found!
    echo This script must be run in the application folder.
    pause
    exit /b 1
)

REM Backup database
echo [1/4] Backing up your database...
for /f "tokens=2-4 delims=/ " %%a in ('date /t') do (set mydate=%%c-%%a-%%b)
for /f "tokens=1-2 delims=/:" %%a in ('time /t') do (set mytime=%%a-%%b)
set backup_file=database_backup_%mydate%_%mytime%.json

copy database.json "%backup_file%" >nul
if exist "%backup_file%" (
    echo ✅ Backup created: %backup_file%
) else (
    echo ❌ Backup failed! Stopping update.
    pause
    exit /b 1
)

echo.
echo [2/4] Checking for new files...
if exist "CRM_RBAC_Final_NEW.html" (
    echo ✅ New HTML found (CRM_RBAC_Final_NEW.html)
    del CRM_RBAC_Final.html
    ren CRM_RBAC_Final_NEW.html CRM_RBAC_Final.html
    echo ✅ HTML updated
) else (
    echo ℹ️  No new HTML file
)

if exist "Server_NEW.cs" (
    echo ✅ New Server code found (Server_NEW.cs)
    del Server.cs
    ren Server_NEW.cs Server.cs
    echo ✅ Server code updated
    echo.
    echo ⚠️  You need to RECOMPILE the server:
    echo    Double-click: compile_server.bat
) else (
    echo ℹ️  No new Server code
)

echo.
echo [3/4] Verifying database integrity...
if exist "database.json" (
    echo ✅ Database file intact
) else (
    echo ❌ Database file missing! Restoring from backup...
    copy "%backup_file%" database.json >nul
    echo ✅ Restored from backup
)

echo.
echo [4/4] Update summary
echo ═══════════════════════════════════════════════════════════
echo ✅ Update completed successfully!
echo.
echo Your Data:
echo   ✓ Completely preserved
echo   ✓ Backup created: %backup_file%
echo   ✓ Ready to use
echo.
echo Next Steps:
echo   1. If Server.cs was updated: Run compile_server.bat
echo   2. Restart your server: start_server.bat
echo   3. All your data is intact!
echo.
echo Note: Keep the backup file in case you need to restore.
echo ═══════════════════════════════════════════════════════════
echo.
pause
