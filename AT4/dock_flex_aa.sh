#!/usr/bin/env bash
set -euo pipefail

CONF=config_e_script/config.txt        # ajuste o nome
OUT=resultados_vina_flexres
mkdir -p "$OUT" logs

for n in 1 2 3 4 5; do
  vina \
    --config "$CONF" \
    --receptor docking_parts/receptor_rigid.pdbqt \
    --flex     docking_parts/receptor_flex.pdbqt \
    --ligand   docking_parts/ligante.pdbqt \
    --scoring  vina \
    --out "$OUT/pose_vina_flexres_exec_${n}.pdbqt" \
    > "logs/vina_flexres_exec_${n}.log"
  echo "exec $n concluida"
done
