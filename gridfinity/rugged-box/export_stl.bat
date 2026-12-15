@echo off
setlocal enabledelayedexpansion
REM ============================================================
REM  Gridfinity Rugged Storage Box - interactive STL export
REM
REM  Usage:
REM    export_all.bat
REM
REM  The script shows a menu of the presets stored in
REM  rugged-box-gridfinity.json and exports every part of the
REM  preset you pick. No command line arguments are used.
REM
REM  To add or change presets: open rugged-box-gridfinity.scad
REM  in OpenSCAD, set values in the Customizer, then use
REM  "Design > Save parameter set" (or the preset dropdown).
REM ============================================================

pushd "%~dp0"

set "SCAD=rugged-box-gridfinity.scad"
set "JSON=rugged-box-gridfinity.json"

set "OSC="
if exist "C:\Program Files\OpenSCAD\openscad.com" set "OSC=C:\Program Files\OpenSCAD\openscad.com"
if not defined OSC if exist "C:\Program Files\OpenSCAD\openscad.exe" set "OSC=C:\Program Files\OpenSCAD\openscad.exe"
if not defined OSC (
    for %%i in (openscad.com) do if not defined OSC if not "%%~$PATH:i"=="" set "OSC=%%~$PATH:i"
)
if not defined OSC (
    echo [ERROR] OpenSCAD not found. Edit the OSC path in this script.
    popd
    exit /b 1
)

if not exist "%SCAD%" (
    echo [ERROR] %SCAD% not found in this folder.
    popd
    exit /b 1
)

REM ---------- build the preset menu ----------
set "COUNT=0"
set "NAMES="

if exist "%JSON%" (
    for /f "usebackq delims=" %%n in (`powershell -NoProfile -Command "$ErrorActionPreference='Stop'; $j = Get-Content -Raw '%JSON%' | ConvertFrom-Json; if ($j.parameterSets) { $j.parameterSets.PSObject.Properties.Name }"`) do (
        set /a COUNT+=1
        set "NAME_!COUNT!=%%n"
        set "NAMES=!NAMES! %%n"
    )
)

echo.
echo ============================================================
echo   Gridfinity Rugged Storage Box - STL export
echo ============================================================
echo.
echo   0^) Values currently saved in %SCAD%
echo        (the Customizer defaults, no preset applied)
set "I=1"
:menu_loop
if !I! GTR !COUNT! goto menu_done
echo   !I!^) Preset: !NAME_%I%!
set /a I+=1
goto menu_loop
:menu_done
echo.
if !COUNT! EQU 0 (
    echo   [note] No presets found in %JSON%.
    echo          Only option 0 is available.
    echo.
)

set "CHOICE="
set /p "CHOICE=Select a number [0]: "
if "%CHOICE%"=="" set "CHOICE=0"

if not "%CHOICE%"=="0" (
    set "VALID="
    set "I=1"
:check_loop
    if !I! GTR !COUNT! goto check_done
    if "%CHOICE%"=="!I!" set "VALID=1"
    set /a I+=1
    goto check_loop
:check_done
    if not defined VALID (
        echo.
        echo [ERROR] "%CHOICE%" is not one of the listed numbers.
        popd
        exit /b 1
    )
)

REM ---------- decide preset name and output folder ----------
set "PRESET="
set "OUTDIR=export\scad_defaults"
if not "%CHOICE%"=="0" (
    set "PRESET=!NAME_%CHOICE%!"
    set "OUTDIR=export\!PRESET!"
)

REM preset names may contain spaces; folder name keeps them
if not exist "!OUTDIR!" mkdir "!OUTDIR!"

echo.
echo ------------------------------------------------------------
if defined PRESET (
    echo   Preset    : !PRESET!
    echo   Parameter : -p %JSON% -P "!PRESET!"
) else (
    echo   Preset    : ^(none^) - using values saved in %SCAD%
)
echo   Output    : !OUTDIR!\
echo ------------------------------------------------------------
echo.

REM ---------- export every part ----------
for %%p in (bottom top latch stacking_latch handle label) do (
    set "OUT=!OUTDIR!\%%p.stl"
    echo   [%%p] rendering...
    if defined PRESET (
        "%OSC%" -o "!OUT!" -p "%JSON%" -P "!PRESET!" -D "Part=\"%%p\"" "%SCAD%" > "!OUT!.log" 2>&1
    ) else (
        "%OSC%" -o "!OUT!" -D "Part=\"%%p\"" "%SCAD%" > "!OUT!.log" 2>&1
    )
    findstr /I /C:"screw" "!OUT!.log"
    findstr /I /C:"ERROR" /C:"WARNING" "!OUT!.log"
    if not exist "!OUT!" (
        echo   [SKIP] %%p not produced for this configuration
    ) else (
        for %%s in ("!OUT!") do if %%~zs LSS 200 (
            echo   [SKIP] %%p is empty for this configuration
            del "!OUT!" >nul 2>&1
        ) else (
            echo   -^> !OUT!
        )
    )
    del "!OUT!.log" >nul 2>&1
)

REM ---------- drop small floating parts onto the bed ----------
echo.
echo == Fix floating parts (small parts are exported off the bed) ==

where python >nul 2>&1
if errorlevel 1 (
    echo   [SKIP] python not found, auto-fix skipped.
    echo   [TIP]  In your slicer: right-click the part -^> "Place on face"
) else (
    python "%~dp0fix_bed.py" "!OUTDIR!"
)

echo.
echo == Done ==
dir /b "!OUTDIR!\*.stl"
echo.
popd
endlocal
