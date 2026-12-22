param(
    [switch]$DownloadModels,
    [switch]$LowVram,
    [string]$InstallDir = "$PSScriptRoot\ComfyUI"
)

$ErrorActionPreference = "Stop"

Write-Host "=== ComfyUI Magnific-Style Kit (Windows) ===" -ForegroundColor Cyan

function Require-Command($Name, $Hint) {
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        Write-Host "[ERRO] '$Name' nao encontrado. $Hint" -ForegroundColor Red
        exit 1
    }
}

Require-Command "git" "Instale o Git for Windows: https://git-scm.com/download/win"
Require-Command "python" "Instale o Python 3.10 ou 3.11: https://www.python.org/downloads/"

# Checagem simples de GPU NVIDIA
if (Get-Command "nvidia-smi" -ErrorAction SilentlyContinue) {
    Write-Host "[OK] GPU NVIDIA detectada:" -ForegroundColor Green
    nvidia-smi --query-gpu=name,memory.total --format=csv,noheader
} else {
    Write-Host "[AVISO] nvidia-smi nao encontrado. Este script e recomendado para GPUs NVIDIA." -ForegroundColor Yellow
    Write-Host "Se este PC nao tiver GPU dedicada, use o notebook Colab (ComfyUI_Magnific_Style_Colab.ipynb)." -ForegroundColor Yellow
}

# 1. Clonar ComfyUI
if (-not (Test-Path $InstallDir)) {
    Write-Host "[1/5] Clonando ComfyUI em $InstallDir ..." -ForegroundColor Cyan
    git clone https://github.com/comfyanonymous/ComfyUI.git $InstallDir
} else {
    Write-Host "[1/5] ComfyUI ja existe em $InstallDir. Pulando clone." -ForegroundColor DarkGray
}

# 2. Criar venv e instalar dependencias
$VenvDir = Join-Path $InstallDir "venv"
$VenvPython = Join-Path $VenvDir "Scripts\python.exe"
$VenvPip = Join-Path $VenvDir "Scripts\pip.exe"

if (-not (Test-Path $VenvPython)) {
    Write-Host "[2/5] Criando ambiente virtual Python..." -ForegroundColor Cyan
    python -m venv $VenvDir
}

Write-Host "[2/5] Instalando PyTorch (CUDA 12.1) e dependencias do ComfyUI..." -ForegroundColor Cyan
& $VenvPython -m pip install --upgrade pip
& $VenvPip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121
& $VenvPip install -r (Join-Path $InstallDir "requirements.txt")

# 3. Instalar custom nodes
Write-Host "[3/5] Instalando custom nodes..." -ForegroundColor Cyan
$CustomNodesDir = Join-Path $InstallDir "custom_nodes"
$NodesList = Get-Content (Join-Path $PSScriptRoot "config\custom_nodes.txt") | Where-Object {
    $_ -and -not $_.TrimStart().StartsWith("#")
}

foreach ($RepoUrl in $NodesList) {
    $Url = $RepoUrl.Trim()
    $RepoName = ([System.IO.Path]::GetFileNameWithoutExtension($Url))
    $Target = Join-Path $CustomNodesDir $RepoName
    if (-not (Test-Path $Target)) {
        Write-Host "  -> Clonando $RepoName ..." -ForegroundColor White
        git clone $Url $Target
    } else {
        Write-Host "  -> $RepoName ja instalado." -ForegroundColor DarkGray
    }
    $ReqFile = Join-Path $Target "requirements.txt"
    if (Test-Path $ReqFile) {
        & $VenvPip install -r $ReqFile
    }
}

# 4. Baixar modelos opcionais
if ($DownloadModels) {
    Write-Host "[4/5] Baixando modelos de upscale e ControlNet Tile..." -ForegroundColor Cyan
    $Manifest = Get-Content (Join-Path $PSScriptRoot "config\models.json") -Raw | ConvertFrom-Json
    foreach ($Model in $Manifest.models) {
        $DestDir = Join-Path $InstallDir ("models\" + $Model.category)
        New-Item -ItemType Directory -Force -Path $DestDir | Out-Null
        $DestFile = Join-Path $DestDir $Model.filename
        if (-not (Test-Path $DestFile)) {
            Write-Host "  -> Baixando $($Model.name) ..." -ForegroundColor White
            Invoke-WebRequest -Uri $Model.url -OutFile $DestFile -UseBasicParsing
        } else {
            Write-Host "  -> $($Model.filename) ja existe." -ForegroundColor DarkGray
        }
    }
} else {
    Write-Host "[4/5] Download de modelos pulado. Use -DownloadModels para baixar automaticamente." -ForegroundColor DarkGray
}

# 5. Copiar workflows prontos e criar atalho .bat
Write-Host "[5/5] Copiando workflows e criando iniciar-comfyui.bat ..." -ForegroundColor Cyan
$UserWorkflows = Join-Path $InstallDir "user\default\workflows"
New-Item -ItemType Directory -Force -Path $UserWorkflows | Out-Null
Copy-Item -Path (Join-Path $PSScriptRoot "workflows\*.json") -Destination $UserWorkflows -Force

$Flags = if ($LowVram) { "--lowvram --preview-method auto" } else { "--preview-method auto" }
$BatPath = Join-Path $PSScriptRoot "iniciar-comfyui.bat"
$BatContent = @"
@echo off
title ComfyUI Magnific-Style
cd /d "$InstallDir"
call "$VenvDir\Scripts\activate.bat"
python main.py $Flags
pause
"@
Set-Content -Path $BatPath -Value $BatContent -Encoding ASCII

Write-Host ""
Write-Host "[PRONTO] Configuracao concluida!" -ForegroundColor Green
Write-Host "Atalho criado: $BatPath" -ForegroundColor Green
Write-Host "Lembrete: para o workflow SDXL Tile, baixe um checkpoint SDXL realista (ex.: Juggernaut XL ou RealVisXL) e coloque em:" -ForegroundColor Yellow
Write-Host "  $InstallDir\models\checkpoints\" -ForegroundColor Yellow
