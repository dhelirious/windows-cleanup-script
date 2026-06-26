@echo off
title Windows Maintenance Toolkit
color 0A

:: ==================================================
:: Request Administrator Privileges
:: ==================================================
NET SESSION >nul 2>&1
if %errorlevel% neq 0 (
echo Requesting Administrator privileges...
powershell -Command "Start-Process '%~f0' -Verb RunAs"
exit /b
)

:menu
cls
echo ==================================================
echo            Windows Maintenance Toolkit
echo ==================================================
echo.
echo  1. Clean User Temp Files
echo  2. Clean Windows Temp Files
echo  3. Flush DNS Cache
echo  4. Clear Thumbnail Cache
echo  5. Clear Microsoft Store Cache
echo  6. Empty Recycle Bin
echo  7. Clear Windows Update Cache
echo  8. Run SFC Repair Scan
echo  9. Run DISM Repair
echo 10. Restart Windows Explorer
echo 11. Enable Ultimate Performance Plan
echo 12. Restore Default Power Plans
echo 13. Run Full Maintenance
echo 14. Exit
echo.
set /p choice=Select an option:

if "%choice%"=="1" goto usertemp
if "%choice%"=="2" goto windowstemp
if "%choice%"=="3" goto flushdns
if "%choice%"=="4" goto thumbnails
if "%choice%"=="5" goto storecache
if "%choice%"=="6" goto recyclebin
if "%choice%"=="7" goto updatecache
if "%choice%"=="8" goto sfcscan
if "%choice%"=="9" goto dismrepair
if "%choice%"=="10" goto restartexplorer
if "%choice%"=="11" goto ultimate
if "%choice%"=="12" goto restorepower
if "%choice%"=="13" goto fullmaintenance
if "%choice%"=="14" goto end

echo Invalid option.
timeout /t 2 >nul
goto menu

:usertemp
cls
echo Cleaning User Temp Files...
if exist "%TEMP%" (
del /f /s /q "%TEMP%*" >nul 2>&1
for /d %%i in ("%TEMP%*") do rd /s /q "%%i" >nul 2>&1
)
echo Done.
pause
goto menu

:windowstemp
cls
echo Cleaning Windows Temp Files...
if exist "C:\Windows\Temp" (
del /f /s /q "C:\Windows\Temp*" >nul 2>&1
for /d %%i in ("C:\Windows\Temp*") do rd /s /q "%%i" >nul 2>&1
)
echo Done.
pause
goto menu

:flushdns
cls
echo Flushing DNS Cache...
ipconfig /flushdns
echo Done.
pause
goto menu

:thumbnails
cls
echo Clearing Thumbnail Cache...
taskkill /f /im explorer.exe >nul 2>&1
del /f /q "%LocalAppData%\Microsoft\Windows\Explorer\thumbcache*" >nul 2>&1
start explorer.exe
echo Done.
pause
goto menu

:storecache
cls
echo Launching WSReset...
WSReset.exe
echo Done.
pause
goto menu

:recyclebin
cls
set /p confirm=Empty Recycle Bin? (Y/N):
if /I not "%confirm%"=="Y" goto menu

powershell -Command "Clear-RecycleBin -Force" >nul 2>&1
echo Recycle Bin emptied.
pause
goto menu

:updatecache
cls
echo Stopping Windows Update Service...
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1

if exist "%windir%\SoftwareDistribution\Download" (
del /f /s /q "%windir%\SoftwareDistribution\Download*" >nul 2>&1
for /d %%i in ("%windir%\SoftwareDistribution\Download*") do rd /s /q "%%i" >nul 2>&1
)

net start bits >nul 2>&1
net start wuauserv >nul 2>&1

echo Windows Update cache cleared.
pause
goto menu

:sfcscan
cls
echo Running System File Checker...
sfc /scannow
pause
goto menu

:dismrepair
cls
echo Running DISM Repair...
DISM /Online /Cleanup-Image /RestoreHealth
pause
goto menu

:restartexplorer
cls
echo Restarting Explorer...
taskkill /f /im explorer.exe
timeout /t 2 >nul
start explorer.exe
echo Explorer restarted.
pause
goto menu

:ultimate
cls
echo Enabling Ultimate Performance Power Plan...
powercfg -duplicatescheme e9a42b02-d5df-448d-aa00-03f14749eb61 >nul 2>&1
powercfg /setactive e9a42b02-d5df-448d-aa00-03f14749eb61 >nul 2>&1
echo Done.
pause
goto menu

:restorepower
cls
echo Restoring Default Power Plans...
powercfg -restoredefaultschemes
echo Done.
pause
goto menu

:fullmaintenance
cls
echo Running Full Maintenance...
echo.

del /f /s /q "%TEMP%*" >nul 2>&1
for /d %%i in ("%TEMP%*") do rd /s /q "%%i" >nul 2>&1

del /f /s /q "C:\Windows\Temp*" >nul 2>&1
for /d %%i in ("C:\Windows\Temp*") do rd /s /q "%%i" >nul 2>&1

ipconfig /flushdns

taskkill /f /im explorer.exe >nul 2>&1
del /f /q "%LocalAppData%\Microsoft\Windows\Explorer\thumbcache*" >nul 2>&1
start explorer.exe

echo.
echo Maintenance completed.
pause
goto menu

:end
echo.
echo Thank you for using Windows Maintenance Toolkit.
timeout /t 2 >nul
exit

