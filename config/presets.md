# Presets Prontos: ComfyUI (Estilo Magnific)

Guia rapido para regular os parametros do workflow `upscale_magnific_style_sdxl_tile.json` conforme o tipo de imagem.

## 1. Retrato / Rosto real ou IA (sem deformar feicao)
- **Upscale Model:** `4x_foolhardy_Remacri.pth` (pele mais natural) ou `4x-UltraSharp.pth`
- **upscale_by:** `2.0`
- **denoise (Creativity):** `0.15` a `0.22`
- **ControlNet Tile strength (Resemblance):** `0.75` a `0.85`
- **steps:** `20` a `28`
- **cfg:** `4.5` a `6.0`
- **sampler / scheduler:** `dpmpp_2m` / `karras`
- **Prompt positivo sugerido:** `natural skin texture, realistic pores, soft studio lighting, crisp eyes, sharp photo`
- **Prompt negativo sugerido:** `plastic skin, overprocessed, blurry, artifacts, deformed face, distorted eyes, extra details`

## 2. Produto / E-commerce / Embalagem / Texto / Logo
- **Workflow recomendado:** `upscale_fast_precision_4x.json` (sem difusao criativa, nao distorce texto)
- **Upscale Model:** `4x-UltraSharp.pth`
- Se ainda quiser um passe leve no SDXL Tile:
  - **denoise:** `0.08` a `0.14`
  - **ControlNet Tile strength:** `0.90` a `1.0`
  - **cfg:** `4.0` a `5.0`

## 3. Arte IA com "cara de plastico" / Cenario / Render 3D
- **Upscale Model:** `4x-UltraSharp.pth`
- **upscale_by:** `2.0`
- **denoise (Creativity):** `0.28` a `0.40`
- **ControlNet Tile strength (Resemblance):** `0.55` a `0.70`
- **steps:** `24` a `30`
- **cfg:** `5.5` a `7.0`
- **sampler / scheduler:** `dpmpp_2m_sde` / `karras`
- **Prompt positivo sugerido:** `highly detailed, intricate micro textures, sharp focus, photographic realism, natural lighting`
- **Prompt negativo sugerido:** `blurry, smooth plastic, lowres, jpeg artifacts, watermark, bad anatomy`

## 4. Configuracao de tiles por VRAM

| VRAM da GPU | `tile_width` | `tile_height` | `tile_padding` | `mask_blur` | `seam_fix_mode` |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **6 a 8 GB** | `512` | `512` | `32` | `8` | `None` ou `Half Tile` |
| **12 GB** | `768` ou `1024` | `768` ou `1024` | `64` | `16` | `Half Tile` |
| **16 a 24 GB+** | `1024` | `1024` | `64` a `128` | `16` | `Half Tile` |

## 5. Checkpoint SDXL recomendado
No workflow `upscale_magnific_style_sdxl_tile.json`, coloque um checkpoint SDXL realista em `ComfyUI/models/checkpoints/` e selecione-o no node `CheckpointLoaderSimple`, por exemplo:
- `juggernautXL_ragnarokBy.safetensors` (ou qualquer versao realista do **Juggernaut XL**)
- `realvisxlV50_v50LightningBakedvae.safetensors` (otimo e rapido para foto real)
- `epicrealismXL.safetensors`
