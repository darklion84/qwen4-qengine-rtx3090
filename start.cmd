@echo off
rem ---------------- settings ----------------
rem HOST: 127.0.0.1 = this computer only. For other devices put the address of your VPN / LAN card here, not 0.0.0.0
if not defined HOST set "HOST=127.0.0.1"
if not defined PORT set "PORT=8080"
rem VECTOR: off = never; chat = in plain chat, off when a request has tools (recommended); always = everywhere
if not defined VECTOR set "VECTOR=chat"
rem Context in tokens, and system memory (GB) for the cache of earlier conversations
if not defined CTX set "CTX=524288"
if not defined ARCHIVE_GB set "ARCHIVE_GB=16"
rem Video memory (MB) left free for the desktop
if not defined FREE_MB set "FREE_MB=1536"
rem ------------------------------------------
title Qwen4-35B-A3B on QEngine 2.6.1
set "H=%~dp0"
set "A=%H%QEngine-2.6.1-win-x64"
if not exist "%H%bin\cudart64_13.dll" ( echo [!] Run setup.cmd first. & goto end )
netstat -ano | findstr /R /C:"%HOST%:%PORT% .*LISTENING" >nul
if not errorlevel 1 ( echo [!] Port %PORT% is already in use. & goto end )
set "HOME=%H%data"
if not exist "%HOME%" mkdir "%HOME%"
set "PYTHONUTF8=1"
set "PYTHONLEGACYWINDOWSSTDIO=1"
chcp 65001 >nul
set "CUDA_DEVICE_ORDER=PCI_BUS_ID"
if not defined CUDA_VISIBLE_DEVICES set "CUDA_VISIBLE_DEVICES=0"
set "QE_LIB=%H%bin\qflash_q35.dll"
rem Copying from the conversation (file edits)
set "FLASH_LK_LMAX=24"
set "FLASH_LK_DFL_HI=10"
set "FLASH_LK_DFL_HILONG=10"
set "FLASH_LK_DFL_OFF=2"
set "FLASH_LK_DFL_OFFMAX=32"
rem Reading: expert copies by the copy engine
set "FLASH_PFS_SMCOPY=0"
set "FLASH_MAX_SEQS=1"
set "FLASH_EC_MARGIN_MB=%FREE_MB%"
set "FLASH_KV_ARCHIVE_GB=%ARCHIVE_GB%"
set "FLASH_DFLASH_MODEL=%H%model\dflash2\model.safetensors"
rem No stray foreign words inside Russian text
set "FLASH_SCRIPT_GUARD_TAU=0.1"
set "FLASH_SCRIPT_GUARD_CLS=%H%files\script_guard_cls.bin"
set "QE_SAMPLING_THINKING=temperature=0.6,top_p=0.95,top_k=20,presence_penalty=0"
set "QE_SAMPLING_NON_THINKING=temperature=0.6,top_p=0.95,top_k=20,presence_penalty=0"
if /i "%VECTOR%"=="off" goto novector
set "V=%H%vector\no-refusal.gguf"
set "QE_STEER=%V:\=/%"
set "QE_STEER_TAG=!free"
if /i "%VECTOR%"=="chat" set "QE_STEER_TOOLS_OFF=1"
:novector
set "QE_FETCH_ASSETS=0"
set "HF_HUB_OFFLINE=1"
rem Pictures need PyTorch (see README); without it the server reads text only
set "VISION=0"
if exist "%A%\python\Lib\site-packages\torch" set "VISION=1"
if "%VISION%"=="0" echo [i] PyTorch is not installed: text only, no pictures.
cd /d "%A%"
"%A%\python\python.exe" "%A%\server\app.py" --host %HOST% --port %PORT% --metrics-host 127.0.0.1 --metrics-port 18096 --model "%H%model" --served-name qwen4-35b-a3b-kf4-qengine --max-ctx %CTX% --vision %VISION%
echo.
echo Server stopped.
:end
if not defined NOPAUSE pause
