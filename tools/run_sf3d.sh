#!/usr/bin/env bash
set -euo pipefail
if [[ $# -lt 1 ]]; then
  echo "Uso: SF3D_REPO=/caminho/stable-fast-3d tools/run_sf3d.sh imagem.png [imagem2.png ...]" >&2
  exit 2
fi
if [[ -z "${SF3D_REPO:-}" || ! -f "${SF3D_REPO}/run.py" ]]; then
  echo "Defina SF3D_REPO para o clone oficial de https://github.com/Stability-AI/stable-fast-3d" >&2
  exit 2
fi
for input in "$@"; do
  [[ -f "$input" ]] || { echo "Imagem não encontrada: $input" >&2; exit 2; }
done
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/assets/generated/sf3d"
mkdir -p "$OUT"
echo "Gerando assets com SF3D. Verifique licença e qualidade antes de integrar ao jogo."
cd "$SF3D_REPO"
python run.py "$@" --output-dir "$OUT" --texture-resolution 1024 --remesh_option Triangle
echo "Saída em: $OUT"
echo "Próximo passo: inspecionar no Blender e importar/testar no Godot 4.8."
