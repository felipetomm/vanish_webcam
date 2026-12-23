$ErrorActionPreference = 'Continue'

Push-Location $PSScriptRoot
try {
    $venvDir = '.venv-local'
    $venvPy = Join-Path $venvDir 'Scripts\python.exe'

    if (-not (Test-Path $venvPy)) {
        Write-Host '[Vanish Lab] Criando ambiente Python local...'
        $created = $false
        if (Get-Command py -ErrorAction SilentlyContinue) {
            & py -3.12 -c "import sys" *> $null
            if ($LASTEXITCODE -eq 0) {
                & py -3.12 -m venv $venvDir
                $created = ($LASTEXITCODE -eq 0)
            }
            if (-not $created) {
                & py -3 -m venv $venvDir
                $created = ($LASTEXITCODE -eq 0)
            }
        }
        if (-not $created) {
            & python -m venv $venvDir
            if ($LASTEXITCODE -ne 0) {
                throw 'Falha ao criar o ambiente Python local.'
            }
        }
    }

    & $venvPy -c "import cv2, mediapipe, numpy, pyvirtualcam, pygame" *> $null
    if ($LASTEXITCODE -ne 0) {
        Write-Host '[Vanish Lab] Instalando os componentes necessários. Internet necessária apenas desta vez...'
        & $venvPy -m pip install --upgrade pip
        if ($LASTEXITCODE -ne 0) {
            throw 'Falha ao atualizar o pip.'
        }
        & $venvPy -m pip install -r 'requirements.txt'
        if ($LASTEXITCODE -ne 0) {
            throw 'Falha ao instalar as dependências de requirements.txt.'
        }
    }

    Write-Host '[Vanish Lab] Iniciando a webcam...'
    & $venvPy -c "import os, sys; os.environ['VANISH_CAM_FILTERED_CHILD'] = '1'; sys.argv = ['vanish_cam.py', *sys.argv[1:]]; import vanish_cam; raise SystemExit(vanish_cam.main())" @args
    exit $LASTEXITCODE
}
catch {
    Write-Host ''
    Write-Host 'Não foi possível iniciar o Vanish Lab. Leia README.md para soluções comuns.'
    Write-Host $_ -ForegroundColor Red
    exit 1
}
finally {
    Pop-Location
}
