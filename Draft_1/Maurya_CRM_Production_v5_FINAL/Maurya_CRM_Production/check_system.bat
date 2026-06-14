@echo off
setlocal enabledelayedexpansion
color 0B

echo.
echo ╔═══════════════════════════════════════════════════════════════════╗
echo ║                                                                   ║
echo ║    Maurya CRM — System Diagnostic Check                          ║
echo ║                                                                   ║
echo ║    This checks if your PC has everything needed                  ║
echo ║                                                                   ║
echo ╚═══════════════════════════════════════════════════════════════════╝
echo.

set PASS=0
set FAIL=0

REM Check 1: Server.cs exists
echo [1/5] Checking for Server.cs...
if exist "Server.cs" (
    echo   ✓ PASS - Server.cs found
    set /a PASS+=1
) else (
    echo   ✗ FAIL - Server.cs NOT found
    set /a FAIL+=1
)

REM Check 2: CRM_RBAC_Final.html exists
echo [2/5] Checking for CRM_RBAC_Final.html...
if exist "CRM_RBAC_Final.html" (
    echo   ✓ PASS - HTML file found
    set /a PASS+=1
) else (
    echo   ✗ FAIL - HTML file NOT found
    set /a FAIL+=1
)

REM Check 3: Check for C# compiler
echo [3/5] Checking for C# compiler...
where csc.exe >nul 2>&1
if !ERRORLEVEL! EQU 0 (
    for /f "tokens=*" %%A in ('where csc.exe') do set CSC_PATH=%%A
    echo   ✓ PASS - C# Compiler found
    echo      Location: !CSC_PATH!
    set /a PASS+=1
) else (
    echo   ✗ FAIL - C# Compiler NOT found
    echo      Need: Visual Studio or .NET Framework
    set /a FAIL+=1
)

REM Check 4: Check for .NET Framework
echo [4/5] Checking for .NET Framework...
reg query "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\NET Framework Setup\NDP" >nul 2>&1
if !ERRORLEVEL! EQU 0 (
    echo   ✓ PASS - .NET Framework installed
    set /a PASS+=1
) else (
    echo   ✗ FAIL - .NET Framework NOT found
    set /a FAIL+=1
)

REM Check 5: Port 8080 availability
echo [5/5] Checking port 8080...
netstat -ano | findstr ":8080" >nul 2>&1
if !ERRORLEVEL! EQU 0 (
    echo   ⚠ WARNING - Port 8080 already in use
    echo              (Another application is using it)
    set /a FAIL+=1
) else (
    echo   ✓ PASS - Port 8080 is available
    set /a PASS+=1
)

echo.
echo ═══════════════════════════════════════════════════════════════════
echo RESULTS: %PASS% Passed, %FAIL% Failed
echo ═══════════════════════════════════════════════════════════════════
echo.

if %FAIL% EQU 0 (
    echo ✅ Your system is ready!
    echo.
    echo Next steps:
    echo   1. Double-click: compile_server.bat
    echo   2. Right-click: start_server.bat - Run as Administrator
    echo   3. Open: http://localhost:8080
) else (
    echo ❌ Your system needs setup
    echo.
    echo Problems found:
    if not exist "Server.cs" echo   • Server.cs is missing
    if not exist "CRM_RBAC_Final.html" echo   • HTML file is missing
    where csc.exe >nul 2>&1 || (
        echo   • C# Compiler not found - Install .NET Framework or Visual Studio
    )
    reg query "HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\NET Framework Setup\NDP" >nul 2>&1 || (
        echo   • .NET Framework not found - Download from microsoft.com
    )
    netstat -ano | findstr ":8080" >nul 2>&1 && (
        echo   • Port 8080 is already in use - Change port or stop the app using it
    )
)

echo.
pause

