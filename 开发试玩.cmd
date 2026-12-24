@echo off
setlocal
cd /d "%~dp0" || exit /b 1
if not exist "CityTest\LastLight.exe" goto failed
if not exist "Tools\base.pck" goto failed
python -X utf8 "Tools\testpack.py" || goto failed
set "APPDATA=%CD%\Tools\ManualProfile"
if not exist "%APPDATA%" mkdir "%APPDATA%"
if not exist "%APPDATA%" goto failed
if /i "%~1"=="--check" goto check
"CityTest\LastLight.exe"
if errorlevel 1 goto failed
exit /b 0
:check
echo Starting check > "%APPDATA%\check.log" || exit /b 1
"CityTest\LastLight.exe" --headless --fixed-fps 60 --audio-driver Dummy --log-file "%APPDATA%\check.log" --quit-after 5000 -- --map-check --path --walk25
if errorlevel 1 exit /b 1
findstr /c:"WALK25 ERRORS 0" "%APPDATA%\check.log" >nul || exit /b 1
findstr /b /c:"SCRIPT ERROR" /c:"ERROR:" "%APPDATA%\check.log" >nul && exit /b 1
echo CHECK OK
exit /b 0
:failed
echo Test failed. Close CityTest and check Python, Tools\base.pck and CityTest\LastLight.exe.
if /i not "%~1"=="--check" pause
exit /b 1
