#!/bin/bash
# Copia los resultados LIVIANOS (CSV, miniaturas, overlays, mapas QC, reportes, codigo) al repo privado y hace push.
# No copia WSI, mascaras crudas (mask_qc, tis_det_mask) ni pesos de modelos.

REPO="E:/RSI/deeppath/deeppath_resultados"
QC="E:/RSI/deeppath/outputs_grandqc"
OUT="E:/RSI/deeppath/outputs_conch"
OUT2="E:/RSI/deeppath/outputs_conch_adenoma"
CODE="E:/RSI/deeppath/grandqc_conch"
QCDIR="$CODE/grandqc/01_WSI_inference_OPENSLIDE_QC"

mkdir -p "$REPO/codigo"
cp "$QCDIR/main_gpu.py" "$QCDIR/run_art_gpu_todo.sh" \
   "$CODE/run_conch_todo.sh" "$CODE/sync_resultados.sh" \
   "$CODE/make_prompts_adenoma.py" "$CODE/prompts_crc_adenoma.json" "$REPO/codigo/" 2>/dev/null

for c in adenocarcinoma adenoma normal otros; do
  mkdir -p "$REPO/resultados/grandqc/$c" "$REPO/resultados/conch/$c"
  for sub in tis_det_thumbnail tis_det_overlay overlays_qc maps_qc; do
    mkdir -p "$REPO/resultados/grandqc/$c/$sub"
    cp "$QC/$c/$sub"/* "$REPO/resultados/grandqc/$c/$sub/" 2>/dev/null
  done
  cp "$QC/$c"/report_*.txt           "$REPO/resultados/grandqc/$c/" 2>/dev/null
  cp "$OUT/$c"/*.csv                 "$REPO/resultados/conch/$c/"   2>/dev/null
  cp "$OUT/$c"/*_overlay.png         "$REPO/resultados/conch/$c/"   2>/dev/null
  mkdir -p "$REPO/resultados/conch_adenoma/$c"
  cp "$OUT2/$c"/*.csv                "$REPO/resultados/conch_adenoma/$c/" 2>/dev/null
  cp "$OUT2/$c"/*_overlay.png        "$REPO/resultados/conch_adenoma/$c/" 2>/dev/null
done

# GitHub rechaza archivos >100 MB: se eliminan de la copia los >50 MB
find "$REPO/resultados" -type f -size +50M -print -delete

cd "$REPO" || exit 1
git add -A
git commit -q -m "Resultados $(date '+%Y-%m-%d %H:%M')" && git push -q origin main \
  && echo "Repo actualizado $(date +%H:%M)" || echo "Nada nuevo que subir (o fallo el push)"