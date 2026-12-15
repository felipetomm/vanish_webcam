@echo off
setlocal
chcp 65001 >nul
cd /d "%~dp0"

where py >nul 2>nul
if errorlevel 1 (
  echo Instale o Python 3 para Windows antes de criar o executável.
  goto :error
)

set "PY_CMD=py -3"
py -3.12 -c "import sys" >nul 2>nul
if not errorlevel 1 set "PY_CMD=py -3.12"

%PY_CMD% -c "import PyInstaller, cv2, mediapipe, numpy, pyvirtualcam, pygame" >nul 2>nul
if errorlevel 1 (
  echo Instalando as dependências de build...
  %PY_CMD% -m pip install -r requirements.txt "pyinstaller>=6,<7"
  if errorlevel 1 goto :error
)

echo Verificando os modelos MediaPipe necessários...
%PY_CMD% -c "from vanish_cam import download_models; download_models('normal'); download_models('goku')"
if errorlevel 1 goto :error

%PY_CMD% -m PyInstaller --noconfirm --distpath dist --workpath build VanishCam.spec
if errorlevel 1 goto :error

"dist\VanishCam.exe" --self-test
if errorlevel 1 goto :error
"dist\Naruto Vanish Effect.exe" --self-test
if errorlevel 1 goto :error
"dist\Goku Vanish Effect.exe" --self-test
if errorlevel 1 goto :error
"dist\Normal and Particles Vanish.exe" --self-test
if errorlevel 1 goto :error

echo.
echo Prontos em dist: VanishCam.exe, Naruto Vanish Effect.exe,
echo Goku Vanish Effect.exe, Normal and Particles Vanish.exe
exit /b 0

:error
echo.
echo Falha no build. Verifique as mensagens acima.
pause
exit /b 1
