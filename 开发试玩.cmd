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
python -X utf8 "Tools\regression40.py" --changed || goto testfailed
exit /b 0
:check
python -X utf8 "Tools\regression40.py" || goto testfailed
exit /b 0
:testfailed
echo Regression failed. See Study\Regression40 for logs.
if /i not "%~1"=="--check" pause
exit /b 1
:failed
echo Test failed. Close CityTest and check Python, Tools\base.pck and CityTest\LastLight.exe.
if /i not "%~1"=="--check" pause
exit /b 1
