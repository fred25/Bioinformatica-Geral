#!/bin/bash

mkdir -p resultados_vina_rigido
mkdir -p resultados_vinardo_rigido

for i in {1..5}
do
    echo "os guri tao executando o vina pela $i vez"
    ./vina.exe \
      --scoring vina \
      --receptor receptor.pdbqt \
      --ligand ligante_rigido.pdbqt \
      --config config.txt \
      --out resultados_vina_rigido/pose_vina_rigida_exec_$i.pdbqt \
      --exhaustiveness 8 \
done

for i in {1..5}
do
    echo "os guri tao executando o vinardo pela $i vez"
    
    ./vina.exe \
      --scoring vinardo \
      --receptor receptor.pdbqt \
      --ligand ligante_rigido.pdbqt \
      --config config.txt \
      --out resultados_vinardo_rigido/pose_vinardo_rigida_exec_$i.pdbqt \
      --exhaustiveness 8 \
done

echo "us guri terminaram com sucesso de rodar"





