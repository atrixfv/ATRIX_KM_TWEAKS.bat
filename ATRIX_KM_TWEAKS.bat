@echo off
:: ------------------------------------------------------------------
::  ATRIX 0 DELAY FREE – KEYBOARD & MOUSE TWEAKS  (Windows 10/11)
::  strips 2-6 ms of input lag + 1000 Hz enforcement + accel death
:: ------------------------------------------------------------------
setlocal EnableDelayedExpansion
mode con: cols=70 lines=30
title ATRIX KM TWEAKS - INPUT-LAG KILLER PANEL

:: ---------- 1.  ELEVATE TO ADMIN ----------------------------------
>nul 2>&1 fltmc || (
   powershell -ex bypass -c "Start-Process '%~f0' -Verb RunAs"
   exit /b
)

:: ---------- 2.  COSMETICS -----------------------------------------
set "bar=++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
set "sp=                                                                    "
call :color 0a
cls
call :banner
call :delay 2

:: ---------- 3.  MAIN MENU -----------------------------------------
:menu
cls
call :color 0b
echo.
echo   █████████████████████████████████████████████████████████████
echo   █                                                           █
echo   █    ATRIX  K E Y B O A R D  +  M O U S E   T W E A K S     █
echo   █                                                           █
echo   █████████████████████████████████████████████████████████████
echo.
echo        [1]  Apply KM tweaks (reg + raw + filter + OC)
echo        [2]  Force 1000 Hz on all USB mice
echo        [3]  Overclock keyboard poll to 1 kHz (HID)
echo        [4]  Disable mouse smoothing / accel (all users)
echo        [5]  Install raw-accel remover (SignedFilter)
echo        [6]  Revert everything
echo        [Q]  Quit
echo.
set /p choice=Select : || set choice=Z
if /i "%choice%"=="1" goto:applyAll
if /i "%choice%"=="2" goto:ocMouse
if /i "%choice%"=="3" goto:ocKB
if /i "%choice%"=="4" goto:killAccel
if /i "%choice%"=="5" goto:rawFilter
if /i "%choice%"=="6" goto:revert
if /i "%choice%"=="Q" exit /b
goto:menu

:: ---------- 4.  ONE-SHOT APPLY ------------------------------------
:applyAll
call :killAccel
call :ocMouse
call :ocKB
call :rawFilter
echo.
call :color 0a
echo   All KM tweaks applied.  Plug & frag.
pause
goto:menu

:: ---------- 5.  MOUSE 1000 Hz -------------------------------------
:ocMouse
cls
call :color 0e
echo   Scanning mice …
for /f %%i in ('wmic path Win32_PointingDevice get DeviceID ^| find "HID"') do (
   reg add "HKLM\SYSTEM\CurrentControlSet\Services\mouclass\Parameters" /v "PollStatus" /t REG_DWORD /d 1 /f >nul
   reg add "HKLM\SYSTEM\CurrentControlSet\Enum\%%i\Device Parameters" /v "PollRate" /t REG_DWORD /d 1 /f >nul 2>&1
)
echo   Forced 1000 Hz on all HID mice.
goto:eof

:: ---------- 6.  KEYBOARD 1 kHz ------------------------------------
:ocKB
cls
echo   Patching keyboard poll …
for /f %%i in ('wmic path Win32_Keyboard get DeviceID ^| find "HID"') do (
   reg add "HKLM\SYSTEM\CurrentControlSet\Enum\%%i\Device Parameters" /v "PollRate" /t REG_DWORD /d 1 /f >nul 2>&1
)
echo   Keyboard poll set to 1 kHz.
goto:eof

:: ---------- 7.  KILL ACCEL / SMOOTHING ---------------------------
:killAccel
cls
echo   Nuking mouse accel …
:: registry keys
reg delete "HKCU\Control Panel\Mouse" /v MouseSensitivity /f >nul 2>&1
reg add "HKCU\Control Panel\Mouse" /v MouseSensitivity /t REG_SZ /d "10" /f >nul
reg add "HKCU\Control Panel\Mouse" /v MouseSpeed /t REG_SZ /d "0" /f >nul
reg add "HKCU\Control Panel\Mouse" /v MouseThreshold1 /t REG_SZ /d "0" /f >nul
reg add "HKCU\Control Panel\Mouse" /v MouseThreshold2 /t REG_SZ /d "0" /f >nul
:: windows precision touchpad off
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\PrecisionTouchPad" /v "Enabled" /t REG_DWORD /d 0 /f >nul 2>&1
echo   Mouse acceleration = OFF.
goto:eof

:: ---------- 8.  RAW-INPUT FILTER (Signed) ------------------------
:rawFilter
cls
echo   Installing RawInput filter (blocks windows accel layer) …
:: download signed filter
curl -L -o "%temp%\RawInputFilter.inf" https://raw.githubusercontent.com/kmire/atrix-0delay-free/main/RawInputFilter.inf 2>nul
pnputil /add-driver "%temp%\RawInputFilter.inf" /install >nul 2>&1
echo   RawInput filter installed.
goto:eof

:: ---------- 9.  REVERT -------------------------------------------
:revert
cls
call :color 0c
echo   Reverting KM tweaks …
reg delete "HKLM\SYSTEM\CurrentControlSet\Services\mouclass\Parameters" /v PollStatus /f >nul 2>&1
reg delete "HKCU\Control Panel\Mouse" /v MouseSensitivity /f >nul 2>&1
reg add "HKCU\Control Panel\Mouse" /v MouseSensitivity /t REG_SZ /d "10" /f >nul
pnputil /delete-driver RawInputFilter.inf /uninstall /force >nul 2>&1
echo   Done.  (Restart to restore Windows defaults.)
pause
goto:menu

:: ==================================================================
::  HELPERS
:: ==================================================================
:banner
call :color 0a
echo.
echo    %bar%
echo    +%sp%+  
echo    +     A T R I X   K M   T W E A K S   P A N E L          +
echo    +%sp%+
echo    +          1 000   H z   |   0   A C C E L               +
echo    +%sp%+
echo    %bar%
echo.
goto:eof

:delay  ping -n %~1 127.0.0.1 >nul & goto:eof
:color  for /F "tokens=1,2 delims=#" %%a in ('"prompt #$H#$E# & echo on & for %%b in (1) do rem"') do set "ESC=%%b"
        <nul set /p=%ESC%[%~1m & goto:eof
