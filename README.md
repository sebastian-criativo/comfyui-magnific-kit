# ComfyUI Magnific-Style Kit

Configuracao portatil e pronta para uso do **ComfyUI** focada em **upscale criativo e de precisao (estilo Magnific AI)**, com instaladores automaticos para **Windows**, **Linux/RunPod** e **Google Colab**.

> **Nota sobre hardware:** se o seu computador atual nao tiver GPU dedicada (ex.: Intel Iris Xe / 8 GB RAM), use o notebook do **Google Colab** ou um pod GPU (**RunPod / Vast.ai**) com o script `setup-cloud.sh`. A configuracao e exatamente a mesma e roda muito mais rapido.

## O que vem neste repositorio

```text
comfyui-magnific-kit/
|-- README.md
|-- setup-windows.ps1                 # Instalacao automatica para Windows (NVIDIA CUDA)
|-- setup-cloud.sh                    # Instalacao automatica para Linux / RunPod / Vast.ai
|-- ComfyUI_Magnific_Style_Colab.ipynb # Notebook pronto para rodar na nuvem (Colab)
|-- config/
|   |-- custom_nodes.txt              # Lista de custom nodes essenciais
|   |-- models.json                   # Manifesto de modelos com pasta de destino e links
|   `-- presets.md                    # Presets prontos (Retrato, Produto, Arte/3D)
`-- workflows/
    |-- upscale_fast_precision_4x.json      # Upscale fiel e rapido (logo, texto, produto)
    `-- upscale_magnific_style_sdxl_tile.json # Upscale criativo com Ultimate SD Upscale + ControlNet Tile
```

## Qual modo usar conforme seu PC

| Ambiente | Recomendacao | Upscaler ideal |
| :--- | :--- | :--- |
| **Notebook sem GPU dedicada** (ex.: Intel Iris Xe, 8 GB RAM) | Google Colab ou RunPod | Roda na nuvem com GPU T4 / A10 / RTX 4090 |
| **PC Windows com NVIDIA 6 a 8 GB VRAM** | `setup-windows.ps1` com flag `--lowvram` | `4x-UltraSharp` / `Remacri` ou SDXL Tile em `tile_size 512` |
| **PC Windows / Cloud com NVIDIA 12 GB+ VRAM** | `setup-windows.ps1` ou `setup-cloud.sh` | Ultimate SD Upscale + ControlNet Tile SDXL (`tile_size 1024`) |
| **GPU 16 GB a 24 GB+ VRAM** | `setup-cloud.sh` | SDXL Tile em qualidade maxima ou **SUPIR** |

## Inicio rapido

### 1. Windows (com GPU NVIDIA)
Abra o PowerShell na pasta onde deseja instalar e rode:

```powershell
git clone https://github.com/sebastian-criativo/comfyui-magnific-kit.git
cd comfyui-magnific-kit
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\setup-windows.ps1
```

Para ja baixar os modelos leves de upscale e o ControlNet Tile automaticamente:

```powershell
.\setup-windows.ps1 -DownloadModels
```

Se a sua placa tiver 8 GB de VRAM ou menos, adicione `-LowVram` para gerar um atalho `iniciar-comfyui.bat` ja otimizado:

```powershell
.\setup-windows.ps1 -DownloadModels -LowVram
```

### 2. Cloud GPU (RunPod, Vast.ai, Linux)
No terminal do pod:

```bash
git clone https://github.com/sebastian-criativo/comfyui-magnific-kit.git
cd comfyui-magnific-kit
chmod +x setup-cloud.sh
./setup-cloud.sh --download-models
```

### 3. Google Colab (sem instalar nada no PC)
1. Abra o arquivo `ComfyUI_Magnific_Style_Colab.ipynb` no Google Colab.
2. Em **Ambiente de execucao > Alterar tipo de ambiente de execucao**, selecione **GPU** (T4 ou superior).
3. Rode as celulas em ordem. Ao final, o notebook abre um link publico do ComfyUI pronto para voce importar qualquer JSON da pasta `workflows/`.

## Como importar os workflows

1. Abra o ComfyUI no navegador.
2. Clique em **Workflow > Open** (ou arraste o arquivo `.json` da pasta `workflows/` para dentro da tela).
3. Escolha um dos dois fluxos:
   - `upscale_fast_precision_4x.json`: modo **Precision** (rapido, fiel, ideal para produto, logo e texto).
   - `upscale_magnific_style_sdxl_tile.json`: modo **Creative** (adiciona microdetalhes e textura real, parecido com o Magnific).
4. Se algum node aparecer vermelho, abra o **ComfyUI Manager** e clique em **Install Missing Custom Nodes**.

## Equivalencia rapida: Magnific AI vs ComfyUI

Veja os valores exatos em [config/presets.md](config/presets.md).

- **Creativity (Magnific)** -> `denoise` no Ultimate SD Upscale (`0.15` a `0.40`).
- **Resemblance (Magnific)** -> `strength` do ControlNet Tile (`0.55` a `0.85`).
- **HDR / Microcontraste** -> `cfg` + `sampler_name` (`dpmpp_2m_sde` / `karras`).
- **Fator de escala** -> `upscale_by` (`2.0` e o ponto ideal para controle e nitidez).

## Checklist antes de rodar um upscale grande
- Finalize recorte, cor e composicao **antes** de enviar para o ComfyUI.
- Para imagens com rosto ou logo, comece com `denoise` baixo (`0.15` a `0.22`) e `ControlNet strength` alto (`0.75` a `0.85`).
- Em GPU de 8 GB, use `tile_width = 512`, `tile_height = 512` e `tile_padding = 32` ou `64`.
- Em GPU de 12 GB ou mais, use `tile_width = 1024`, `tile_height = 1024` e `tile_padding = 64`.
