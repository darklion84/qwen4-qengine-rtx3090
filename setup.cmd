@echo off
rem Puts our files into the unpacked QEngine 2.6.1 and the model folder. The originals are kept as *.orig
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\setup.ps1"
if not defined NOPAUSE pause
