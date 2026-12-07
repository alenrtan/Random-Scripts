@echo off
title MVRDA Deployment Toolkit
                                                                          
echo ================================
echo       MVRDA DEPLOYMENT
echo ================================
echo.
echo 1. Full deployment
echo 2. Deployment, but Skip Driver Updates (will only do Windows Updates)
echo 3. Deployment, but Skip Windows Updates (will only do Driver updates)
echo 4. Deployment, but Skip Autopilot (will do updates - but no intune enrollment)
echo 5. Intune Autopilot Enrollment ONLY - NO UPDATES
echo. 
echo CTRL + C to exit
echo.

choice /c 12345 /n /m "Select deployment option: "

if errorlevel 5 goto autopilot
if errorlevel 4 goto skipautopilot
if errorlevel 3 goto skipwindows
if errorlevel 2 goto skipdrivers
if errorlevel 1 goto full

:full
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Deployscript.ps1"
goto end

:skipdrivers
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Deployscript.ps1" -SkipDrivers
goto end

:skipwindows
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Deployscript.ps1" -SkipWindows
goto end

:skipautopilot
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Deployscript.ps1" -SkipAutopilot
goto end

:autopilot
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Deployscript.ps1" -AutopilotOnly
goto end

:end
echo.
if %ERRORLEVEL% NEQ 0 (
    echo Deployment script exited with error code: %ERRORLEVEL%
) else (
    echo Deployment script finished successfully.
)
pause
