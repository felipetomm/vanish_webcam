@echo off
setlocal
chcp 65001 >nul
cd /d "%~dp0"

set "VENV_DIR=.venv-local"
set "VENV_PY=%VENV_DIR%\Scripts\python.exe"

if not exist "%VENV_PY%" (
  echo [Vanish Lab] Criando ambiente Python local...
  call :create_venv
  if errorlevel 1 goto :error
)

"%VENV_PY%" -c "import cv2, mediapipe, numpy, pyvirtualcam, pygame" >nul 2>nul
if errorlevel 1 (
  echo [Vanish Lab] Instalando os componentes necessários. Internet necessária apenas desta vez...
  "%VENV_PY%" -m pip install --upgrade pip
  if errorlevel 1 goto :error
  "%VENV_PY%" -m pip install -r "requirements.txt"
  if errorlevel 1 goto :error
)

echo [Vanish Lab] Iniciando a webcam...
"%VENV_PY%" -c "import os, sys; os.environ['VANISH_CAM_FILTERED_CHILD'] = '1'; sys.argv = ['vanish_cam.py', *sys.argv[1:]]; import vanish_cam; raise SystemExit(vanish_cam.main())" %*
if errorlevel 1 goto :error
exit /b 0

:create_venv
py -3.12 -c "import sys" >nul 2>nul
if not errorlevel 1 goto :venv_py312
where py >nul 2>nul
if not errorlevel 1 goto :venv_py3
python -m venv "%VENV_DIR%"
exit /b %errorlevel%

:venv_py312
py -3.12 -m venv "%VENV_DIR%"
exit /b %errorlevel%

:venv_py3
py -3 -m venv "%VENV_DIR%"
exit /b %errorlevel%

:error
echo.
echo Não foi possível iniciar o Vanish Lab. Leia README.md para soluções comuns.
pause
exit /b 1
