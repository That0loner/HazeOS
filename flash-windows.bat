@echo off
setlocal EnableExtensions EnableDelayedExpansion
cd /d "%~dp0"
title HazeOS (ColorOS 17) installer - Pixel 7a lynx

set "ADB=platform-tools\windows\adb.exe"
set "FASTBOOT=platform-tools\windows\fastboot.exe"

for %%F in (images\system.img images\system_ext.img images\product.img images\vendor_boot.img images\vbmeta.img platform-tools\windows\adb.exe platform-tools\windows\fastboot.exe platform-tools\windows\AdbWinApi.dll platform-tools\windows\AdbWinUsbApi.dll) do (
  if not exist "%%F" (
    echo [ERROR] Missing %%F
    echo Extract the full release zip first; do not run this from inside the zip.
    goto fail
  )
)

echo ============================================================
echo  HazeOS (ColorOS 17 for Pixel 7a lynx) - community port
echo ============================================================
echo.
echo BEFORE YOU START - boot the phone to the bootloader:
echo   1. Back up anything important. This will WIPE ALL USER DATA.
echo   2. Power off the phone.
echo   3. Hold Power + Volume Down until the bootloader screen appears.
echo   4. Connect the USB cable and keep the phone on that screen.
echo.
echo If USB debugging is already authorized, this script can reboot the
echo connected phone to the bootloader for you instead.
echo.
echo This will:
echo   1. Flash vendor_boot (EROFS fstab support) and vbmeta (AVB disabled)
echo      in the bootloader
echo   2. Flash system, system_ext and product in fastbootd
echo   3. WIPE ALL USER DATA (userdata + metadata)
echo.
echo Requirements: Pixel 7a (lynx), unlocked bootloader, stock
echo DP11.260918.006 firmware as the base. Do NOT re-lock the
echo bootloader or flash a stock vbmeta.
echo.
choice /C YN /M "Continue"
if errorlevel 2 goto cancelled

"%ADB%" devices | findstr /R /C:"[ 	]device$" >nul
if not errorlevel 1 (
  echo [*] Rebooting connected device to bootloader...
  "%ADB%" reboot bootloader
) else (
  echo.
  echo [*] No authorized ADB device detected.
  echo     Make sure the phone is in bootloader mode ^(Power + Volume Down^)
  echo     with the USB cable connected, then press any key here.
  echo.
  pause
)

echo [*] Waiting for bootloader...
call :wait_fastboot
if errorlevel 1 goto fail
call :ensure_bootloader
if errorlevel 1 goto fail
"%FASTBOOT%" getvar product 2>&1 | findstr /I /C:"product: lynx" >nul
if errorlevel 1 (
  echo [ERROR] This is not a Pixel 7a ^(lynx^). Aborting.
  goto fail
)
"%FASTBOOT%" getvar unlocked 2>&1 | findstr /I /C:"unlocked: yes" >nul
if errorlevel 1 (
  echo [ERROR] Bootloader is not unlocked. Aborting.
  goto fail
)

echo [*] Flashing vendor_boot...
"%FASTBOOT%" flash vendor_boot images\vendor_boot.img
if errorlevel 1 goto fail
echo [*] Flashing vbmeta...
"%FASTBOOT%" flash vbmeta images\vbmeta.img
if errorlevel 1 goto fail

echo [*] Rebooting to fastbootd...
"%FASTBOOT%" reboot fastboot
if errorlevel 1 goto fail
call :wait_fastboot
if errorlevel 1 goto fail
call :wait_userspace
if errorlevel 1 goto fail

echo [*] Flashing system...
"%FASTBOOT%" flash system images\system.img
if errorlevel 1 goto fail
echo [*] Flashing system_ext...
"%FASTBOOT%" flash system_ext images\system_ext.img
if errorlevel 1 goto fail
echo [*] Flashing product...
"%FASTBOOT%" flash product images\product.img
if errorlevel 1 goto fail

echo [*] Wiping user data and metadata...
"%FASTBOOT%" erase userdata
if errorlevel 1 goto fail
"%FASTBOOT%" erase metadata
if errorlevel 1 goto fail

echo [*] Rebooting...
"%FASTBOOT%" reboot
echo.
echo [OK] Done. First boot can take several minutes.
echo      Do NOT re-lock the bootloader.
echo.
echo Press any key to close this window.
pause >nul 2>&1
exit /b 0

:cancelled
echo.
echo Cancelled.
echo Press any key to close this window.
pause >nul 2>&1
exit /b 1

:fail
echo.
echo [ERROR] Flashing did not complete. Read the messages above.
echo         Do not re-lock the bootloader. You can fix the issue and run this script again.
echo.
echo Press any key to close this window.
pause >nul 2>&1
exit /b 1

:wait_fastboot
set /a wf_tries=0
:wait_fastboot_loop
"%FASTBOOT%" devices 2>nul | findstr /I /C:"fastboot" >nul
if not errorlevel 1 exit /b 0
set /a wf_tries+=1
if !wf_tries! GEQ 180 (
  echo [ERROR] Timed out waiting for a fastboot device.
  echo         Make sure the phone is in bootloader mode ^(Power + Volume Down^)
  echo         and the USB cable is connected, then run this script again.
  exit /b 1
)
ping -n 2 127.0.0.1 >nul
goto wait_fastboot_loop

:ensure_bootloader
"%FASTBOOT%" getvar is-userspace 2>&1 | findstr /I /C:"is-userspace: yes" >nul
if errorlevel 1 exit /b 0
echo [*] Device is in fastbootd; rebooting to bootloader...
"%FASTBOOT%" reboot bootloader
if errorlevel 1 exit /b 1
call :wait_fastboot
if errorlevel 1 exit /b 1
goto ensure_bootloader

:wait_userspace
set /a wu_tries=0
:wait_userspace_loop
"%FASTBOOT%" getvar is-userspace 2>&1 | findstr /I /C:"is-userspace: yes" >nul
if not errorlevel 1 exit /b 0
set /a wu_tries+=1
if !wu_tries! GEQ 120 (
  echo [ERROR] Did not reach fastbootd. Use "fastboot reboot fastboot" manually and rerun.
  exit /b 1
)
ping -n 2 127.0.0.1 >nul
goto wait_userspace_loop
