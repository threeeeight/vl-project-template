@echo off
echo Starting vvvv 8.1...
timeout 3
start "" "C:\Program Files\vvvv\vvvv_gamma_8.1-win-x64\vvvv.exe" --allowmultiple --open "%~dp0NewProject.vl" 
exit