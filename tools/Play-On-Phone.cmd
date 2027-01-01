@echo off
cd /d "%~dp0"
python phone_server.py
if errorlevel 1 pause
