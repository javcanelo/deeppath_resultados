#!/bin/bash
export COLUMNS=80
QC_MPP_MODEL=1
CREATE_GEOJSON="Y"
BASE="E:/RSI/deeppath/wsi_tmp"   # copias temporales de las WSI que faltan

# carpeta_de_WSI | OUTPUT_DIR (el MISMO que usaron en CPU, donde ya esta tis_det_mask)
JOBS=(
  "$BASE/adenocarcinoma|E:/RSI/deeppath/outputs_grandqc/adenocarcinoma"
  "$BASE/adenoma|E:/RSI/deeppath/outputs_grandqc/adenoma"
  "$BASE/normal|E:/RSI/deeppath/outputs_grandqc/normal"
  "$BASE/otros|E:/RSI/deeppath/outputs_grandqc/otros"
)

SECONDS=0
for job in "${JOBS[@]}"; do
  SLIDE_FOLDER="${job%%|*}"
  OUTPUT_DIR="${job##*|}"
  if [ ! -d "$SLIDE_FOLDER" ]; then echo "(sin carpeta, se salta) $SLIDE_FOLDER"; continue; fi
  echo "=== $SLIDE_FOLDER -> $OUTPUT_DIR ==="
  python main_gpu.py --slide_folder "$SLIDE_FOLDER" --output_dir "$OUTPUT_DIR" \
    --create_geojson "$CREATE_GEOJSON" --mpp_model "$QC_MPP_MODEL"
done
echo "Listo. Tiempo total: $((SECONDS/60)) min"