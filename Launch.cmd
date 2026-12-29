@echo off
setlocal
pushd "%~dp0"
if exist "build\Release\gt4p_launcher.exe" goto release
if exist "build\gt4p_launcher.exe" goto single_config
echo The native launcher is not built yet.
echo Build it with: cmake -S . -B build ^&^& cmake --build build --config Release --target gt4p_launcher
pause
popd
exit /b 1
:release
start "" "build\Release\gt4p_launcher.exe"
popd
exit /b 0
:single_config
start "" "build\gt4p_launcher.exe"
popd
exit /b 0

