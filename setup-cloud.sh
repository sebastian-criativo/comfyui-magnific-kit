#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_DIR="${INSTALL_DIR:-$SCRIPT_DIR/ComfyUI}"
DOWNLOAD_MODELS=0

for arg in "$@"; do
  case "$arg" in
    --download-models) DOWNLOAD_MODELS=1 ;;
    *) echo "Opcao desconhecida: $arg"; exit 1 ;;
  esac
done

echo "=== ComfyUI Magnific-Style Kit (Linux / Cloud GPU) ==="

# 1. Clonar ComfyUI
if [ ! -d "$INSTALL_DIR" ]; then
  echo "[1/5] Clonando ComfyUI em $INSTALL_DIR ..."
  git clone https://github.com/comfyanonymous/ComfyUI.git "$INSTALL_DIR"
else
  echo "[1/5] ComfyUI ja existe em $INSTALL_DIR."
fi

# 2. Instalar dependencias Python
echo "[2/5] Instalando dependencias do ComfyUI..."
pip install --upgrade pip
pip install -r "$INSTALL_DIR/requirements.txt"

# 3. Instalar custom nodes
echo "[3/5] Instalando custom nodes..."
mkdir -p "$INSTALL_DIR/custom_nodes"
while IFS= read -r raw_line || [ -n "$raw_line" ]; do
  line="$(echo "$raw_line" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  [[ -z "$line" || "$line" == \#* ]] && continue
  repo_name="$(basename "$line" .git)"
  target="$INSTALL_DIR/custom_nodes/$repo_name"
  if [ ! -d "$target" ]; then
    echo "  -> Clonando $repo_name ..."
    git clone "$line" "$target"
  else
    echo "  -> $repo_name ja instalado."
  fi
  if [ -f "$target/requirements.txt" ]; then
    pip install -r "$target/requirements.txt"
  fi
done < "$SCRIPT_DIR/config/custom_nodes.txt"

# 4. Baixar modelos opcionais
if [ "$DOWNLOAD_MODELS" -eq 1 ]; then
  echo "[4/5] Baixando modelos de upscale e ControlNet Tile..."
  python3 - "$SCRIPT_DIR/config/models.json" "$INSTALL_DIR/models" <<'PY'
import json, os, sys, urllib.request

manifest_path, models_dir = sys.argv[1], sys.argv[2]
with open(manifest_path, "r", encoding="utf-8") as f:
    data = json.load(f)

for m in data["models"]:
    dest_dir = os.path.join(models_dir, m["category"])
    os.makedirs(dest_dir, exist_ok=True)
    dest_file = os.path.join(dest_dir, m["filename"])
    if not os.path.exists(dest_file):
        print(f"  -> Baixando {m['name']} ...")
        urllib.request.urlretrieve(m["url"], dest_file)
    else:
        print(f"  -> {m['filename']} ja existe.")
PY
else
  echo "[4/5] Download de modelos pulado. Use --download-models para baixar."
fi

# 5. Copiar workflows prontos
echo "[5/5] Copiando workflows..."
mkdir -p "$INSTALL_DIR/user/default/workflows"
cp -f "$SCRIPT_DIR/workflows/"*.json "$INSTALL_DIR/user/default/workflows/"

echo ""
echo "[PRONTO] Para iniciar o ComfyUI no pod/cloud:"
echo "  cd \"$INSTALL_DIR\" && python3 main.py --listen 0.0.0.0 --port 8188 --preview-method auto"
echo "Lembrete: para o workflow SDXL Tile, baixe um checkpoint SDXL realista em $INSTALL_DIR/models/checkpoints/"
