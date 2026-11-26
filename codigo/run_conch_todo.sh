#!/bin/bash
# Corre CONCH sobre todas las WSI, despues de que GrandQC termine.
# Ejecutar desde la carpeta grandqc_conch (donde esta conch_crc_inference.py)
# con el entorno conch activado y HF_TOKEN definido.

export OPENCV_IO_MAX_IMAGE_PIXELS=1099511627776   # mascaras QC muy grandes

BASE="D:/RSI/jjara/ownCloud_JJara/WSI_dataset/colon/images"
QC="E:/RSI/deeppath/outputs_grandqc"
CATS=(adenocarcinoma adenoma normal otros)
declare -A N=([adenocarcinoma]=16 [adenoma]=7 [normal]=11 [otros]=14)

grandqc_corriendo() { tasklist //FI "IMAGENAME eq python.exe" 2>/dev/null | grep -qi python; }
n_masks() { ls "$QC/$1/mask_qc" 2>/dev/null | wc -l; }

# 1) Esperar a GrandQC (todas las mascaras listas, o que ya no haya python corriendo)
for c in "${CATS[@]}"; do
  while [ "$(n_masks $c)" -lt "${N[$c]}" ] && grandqc_corriendo; do
    echo "$(date +%H:%M) esperando GrandQC: $c $(n_masks $c)/${N[$c]}"
    sleep 300
  done
done
echo "GrandQC listo. Partiendo CONCH $(date +%H:%M)"

# 2) CONCH lamina por lamina, dos pasadas:
#    a) 8 clases CRC100K          -> outputs_conch
#    b) 8 clases + adenoma         -> outputs_conch_adenoma
PASADAS=(
  "crc100k_prompts_all_per_class.json|E:/RSI/deeppath/outputs_conch"
  "prompts_crc_adenoma.json|E:/RSI/deeppath/outputs_conch_adenoma"
)
SECONDS=0
for p in "${PASADAS[@]}"; do
  PROMPTS="${p%%|*}"; OUT="${p##*|}"
  [ -f "$PROMPTS" ] || { echo "No existe $PROMPTS, se salta pasada"; continue; }
  echo "##### Pasada: $PROMPTS -> $OUT #####"
  for c in "${CATS[@]}"; do
    mkdir -p "$OUT/$c"
    for s in "$BASE/$c"/*; do
      [ -f "$s" ] || continue
      name=$(basename "$s"); stem="${name%.*}"
      if [ -f "$OUT/$c/${stem}_predictions.csv" ]; then
        echo "ya hecha, se salta: $c/$name"; continue
      fi
      if [ ! -f "$QC/$c/mask_qc/${name}_mask.png" ]; then
        echo "SIN MASCARA QC, se salta: $c/$name"; continue
      fi
      echo "=== $(date +%H:%M) $c/$name ==="
      python conch_crc_inference.py \
        --slide "$s" \
        --grandqc_out "$QC/$c" \
        --output_dir "$OUT/$c" \
        --prompts_json "$PROMPTS" \
        --save_overlay --save_geojson \
        || echo "ERROR en $c/$name"
    done
    bash "$(dirname "$0")/sync_resultados.sh"   # sube resultados a GitHub
  done
done
echo "CONCH listo. Tiempo: $((SECONDS/60)) min"