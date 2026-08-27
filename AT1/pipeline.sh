# Este programa indexa e alinha reads em cima de um genoma de referência
#
# USO DO PROGRAMA:
# sh pipeline.sh caminho/pro/genoma.fa caminho/pras/reads.fastq
#
# Autores: Frederico Kraemer Mattos, Igor Ritzel Pacheco e Lucas Pacheco Wisniesvski
# 2026/2 - Bioinformática Geral - UFRGS

genoma=$1
reads=$2

echo $genoma
echo $reads

# cria a pasta para salvar o genoma indexado
mkdir index

# indexa o genoma
bowtie2-build -x genoma -u index/indexado

# roda o alinhamento e salva como BAM
bowtie -x index/indexado -U reads -p 8 | samtools view -b -o alinhamento.bam

# ordena o alinhamento
samtools sort alinhamento.bam -o ordenado.bam

# indexa o bam
samtools index ordenado.bam

echo "Done!"
