@echo off
setlocal
where py >nul 2>nul
if errorlevel 1 goto try_python
py -3 -c "import tkinter" >nul 2>nul
if errorlevel 1 goto try_python
py -3 -B "%~dp0tools\launcher\launcher.py"
if errorlevel 1 pause
exit /b
:try_python
python -c "import tkinter" >nul 2>nul
if errorlevel 1 goto missing
python -B "%~dp0tools\launcher\launcher.py"
if errorlevel 1 pause
exit /b
:missing
echo Python 3 with Tkinter is required to run the launcher.
echo Install Python with Tcl/Tk support, then run Launch.cmd again.
pause
exit /b 1

