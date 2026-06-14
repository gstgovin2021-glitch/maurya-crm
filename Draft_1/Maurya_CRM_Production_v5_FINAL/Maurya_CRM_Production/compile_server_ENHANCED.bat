@echo off
setlocal enabledelayedexpansion
color 0A

echo.
echo ╔═══════════════════════════════════════════════════════════════════╗
echo ║                                                                   ║
echo ║    Maurya CRM — Server Compiler (Enhanced Diagnostic)            ║
echo ║                                                                   ║
echo ╚═══════════════════════════════════════════════════════════════════╝
echo.

REM Step 1: Check if Server.cs exists
if not exist "Server.cs" (
    echo [ERROR] Server.cs not found!
    echo Please make sure Server.cs is in the current folder.
    pause
    exit /b 1
)
echo [✓] Server.cs found

REM Step 2: Try to find C# compiler
set CSC_FOUND=0
set CSC_PATH=

echo.
echo Searching for C# compiler...
echo.

REM Try Visual Studio 2022
for /f "tokens=*" %%A in ('where csc.exe 2^>nul') do (
    set CSC_PATH=%%A
    set CSC_FOUND=1
    goto :compiler_found
)

REM Try .NET Framework locations
if exist "C:\Program Files\Microsoft Visual Studio\2022\*\MSBuild\Current\Bin\Roslyn\csc.exe" (
    for /d %%D in ("C:\Program Files\Microsoft Visual Studio\2022\*") do (
        for /f "tokens=*" %%A in ('dir /s /b "%%D\MSBuild\Current\Bin\Roslyn\csc.exe" 2^>nul') do (
            set CSC_PATH=%%A
            set CSC_FOUND=1
            goto :compiler_found
        )
    )
)

REM Try .NET 6/7/8 SDK
if exist "C:\Program Files\dotnet\sdk\*\csc.exe" (
    for /f "tokens=*" %%A in ('dir /s /b "C:\Program Files\dotnet\sdk\*\csc.exe" 2^>nul') do (
        set CSC_PATH=%%A
        set CSC_FOUND=1
        goto :compiler_found
    )
)

REM Try .NET Framework 4.x
if exist "C:\Windows\Microsoft.NET\Framework64\*\csc.exe" (
    for /d %%D in ("C:\Windows\Microsoft.NET\Framework64\v*") do (
        if exist "%%D\csc.exe" (
            set CSC_PATH=%%D\csc.exe
            set CSC_FOUND=1
            goto :compiler_found
        )
    )
)

:compiler_found
if %CSC_FOUND%==1 (
    echo [✓] C# Compiler found at:
    echo    %CSC_PATH%
) else (
    goto :compiler_not_found
)

REM Step 3: Compile
echo.
echo ═══════════════════════════════════════════════════════════════════
echo Compiling Server.cs...
echo ═══════════════════════════════════════════════════════════════════
echo.

"%CSC_PATH%" /out:Maurya_CRM_Server.exe Server.cs /target:exe

REM Step 4: Check if compilation succeeded
if exist "Maurya_CRM_Server.exe" (
    echo.
    echo ═══════════════════════════════════════════════════════════════════
    echo [SUCCESS] ✅ Server compiled successfully!
    echo ═══════════════════════════════════════════════════════════════════
    echo.
    echo File created: Maurya_CRM_Server.exe
    echo Size: 
    for %%F in (Maurya_CRM_Server.exe) do echo   %%~zF bytes
    echo.
    echo Next steps:
    echo   1. Right-click: start_server.bat
    echo   2. Select: Run as Administrator
    echo   3. Server will start on port 8080
    echo.
    pause
    exit /b 0
) else (
    echo.
    echo ═══════════════════════════════════════════════════════════════════
    echo [ERROR] ❌ Compilation failed!
    echo ═══════════════════════════════════════════════════════════════════
    echo.
    echo Possible reasons:
    echo   1. Syntax error in Server.cs
    echo   2. Missing required libraries
    echo   3. Compiler version incompatibility
    echo.
    echo Solutions:
    echo   1. Check Server.cs file for errors
    echo   2. Download latest .NET Framework from:
    echo      https://dotnet.microsoft.com/download/dotnet-framework
    echo   3. Or install .NET 6+ SDK from:
    echo      https://dotnet.microsoft.com/download
    echo   4. Restart your computer after installation
    echo   5. Run this script again
    echo.
    pause
    exit /b 1
)

:compiler_not_found
echo.
echo ═══════════════════════════════════════════════════════════════════
echo [ERROR] ❌ C# Compiler NOT FOUND!
echo ═══════════════════════════════════════════════════════════════════
echo.
echo You need to install one of these:
echo.
echo OPTION 1: Visual Studio Community (Recommended)
echo   Download: https://visualstudio.microsoft.com/downloads/
echo   Install: Visual Studio Community Edition (Free)
echo   Select: Workload "Desktop development with C++"
echo.
echo OPTION 2: .NET Framework 4.5+
echo   Download: https://dotnet.microsoft.com/download/dotnet-framework
echo   Install: Latest version (.NET Framework 4.8 recommended)
echo.
echo OPTION 3: .NET 6+ SDK (Best for modern systems)
echo   Download: https://dotnet.microsoft.com/download
echo   Install: .NET 6, 7, or 8 SDK
echo.
echo After installation:
echo   1. Restart your computer
echo   2. Run this script again
echo.
pause
exit /b 1

