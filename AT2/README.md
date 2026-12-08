# TAREFA 2
## Frederico Mattos, Igor Pacheco, Lucas Wisnieswski

## Escolha do dataset
Abri o GEO e pedi pra IA gerar uma query com os pré requisitos do Maurício, escolhi focar em *Mus musculus*
por nenhum motivo em específico. A query foi a seguinte

```
"Mus musculus"[Organism] AND "Expression profiling by high throughput sequencing"[DataSet Type] AND (6[Number of Samples] : 8[Number of Samples]) NOT ("single cell" OR "single-cell" OR "scRNA-seq" OR "snRNA-seq" OR "single-nucleus")
```

Não estava achando muitos estudos legais e lembrei daquele trabalho de microgravidade que apresentamos em Fisio Vegetal Avançada, então adicionei a palavra "space" no final e encontrei um estudo com esse GEO acession code: **GSE315775**, com o título **"CB001 bioactive compounds improve intestinal immune disorders caused by simulated microgravity and radiation through anti-inflammatory"**. Achei muito maneiro, então, vamos análisar a transcriptômica de ratos no espaço?

Se não gostarem do estudo da pra pegar outro e rodar as mesmas análises descritas nesse documento de novo,
mas achei esse bem legal.

## Baixando o dataset

Usei a interface por linha de comando do SRA pra instalar os dados que estavam linkados no GEO. Para isso eu selecionei todas as amostrar no experimento do artigo e baixei o acession list. Lembrando que no SRA ele nos disse que era Paired End, vai ser importante daqui a pouco.

![imagem do sra](imagens/sra.png)

Com o arquivo do acession list eu rodei a seguinte linha para baixar os dados:

```bash
prefetch --option-file SRR_Acc_List.txt 
```

Agora os arquivos GIGANTES vem como .sra, vou converter pra .fastq.gz e vou selecionar só 1000000 de reads de cada sample para as coisas rodarem em tempo hábil come sse comando: 

```bash
fastq-dump \
    --split-files \  # por conta dessa linha era importante ver que é paired end
    --minSpotId 1 \
    --maxSpotId 1000000 \
    --gzip \
    --outdir fastq_subset \
    "caminho/para/o/sra.sra"
```

Agora para responder as perguntas do mauricio rodei o fastqc e o multiqc que agrega todos os resultados:

```bash
fastqc \
    fastq_subset/*.fastq.gz \
    --outdir qc/fastqc \
    --threads 4
```

```bash
multiqc qc/fastqc -o qc/multiqc
```

Os plots do relatório do multiqc estão carregando pra sempre, mas ele diz que no controle de qualidade 12 das 12 amostras passaram, na parte de adaptadores tb (portanto não tem adaptadores). Já em sequence duplication duas falharam (não entendi o que isso quer dizer), as duas da amostra 100, todas variam em torno de 23% de reads duplicadas e essas duas em 33%. %GC em todos estão por volta de 50%.

## Alinhamento

Baixei o genoma de referência, escolhi o GRCm39, tinha o 38 também, mas fui nesse.

```bash
wget https://bioinformatics.riken.jp/ramdaq/ramdaq_annotation/mouse/hisat2_v220_index_GRCm39_primary_ERCC.tar.gz
```

E baixei a anotação do genoma:

```bash
wget https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_mouse/release_M39/gencode.vM39.primary_assembly.annotation.gtf.gz
```

No meio do caminho estou organizando as pastas, por enquanto meu diretório está assim:

```
AT2
├── README.md
├── SRR36695098
│   └── SRR36695098.sra
├── SRR36695099
│   └── SRR36695099.sra
├── SRR36695100
│   └── SRR36695100.sra
├── SRR36695101
│   └── SRR36695101.sra
├── SRR36695102
│   └── SRR36695102.sra
├── SRR36695103
│   └── SRR36695103.sra
├── SRR_Acc_List.txt
├── bam
├── counts
├── fastq
├── fastq_subset
│   ├── SRR36695098_1.fastq.gz
│   ├── SRR36695098_2.fastq.gz
│   ├── SRR36695099_1.fastq.gz
│   ├── SRR36695099_2.fastq.gz
│   ├── SRR36695100_1.fastq.gz
│   ├── SRR36695100_2.fastq.gz
│   ├── SRR36695101_1.fastq.gz
│   ├── SRR36695101_2.fastq.gz
│   ├── SRR36695102_1.fastq.gz
│   ├── SRR36695102_2.fastq.gz
│   ├── SRR36695103_1.fastq.gz
│   └── SRR36695103_2.fastq.gz
├── imagens
│   └── sra.png
├── qc
│   ├── fastqc
│   │   ├── SRR36695098_1_fastqc.html
│   │   ├── SRR36695098_1_fastqc.zip
│   │   ├── SRR36695098_2_fastqc.html
│   │   ├── SRR36695098_2_fastqc.zip
│   │   ├── SRR36695099_1_fastqc.html
│   │   ├── SRR36695099_1_fastqc.zip
│   │   ├── SRR36695099_2_fastqc.html
│   │   ├── SRR36695099_2_fastqc.zip
│   │   ├── SRR36695100_1_fastqc.html
│   │   ├── SRR36695100_1_fastqc.zip
│   │   ├── SRR36695100_2_fastqc.html
│   │   ├── SRR36695100_2_fastqc.zip
│   │   ├── SRR36695101_1_fastqc.html
│   │   ├── SRR36695101_1_fastqc.zip
│   │   ├── SRR36695101_2_fastqc.html
│   │   ├── SRR36695101_2_fastqc.zip
│   │   ├── SRR36695102_1_fastqc.html
│   │   ├── SRR36695102_1_fastqc.zip
│   │   ├── SRR36695102_2_fastqc.html
│   │   ├── SRR36695102_2_fastqc.zip
│   │   ├── SRR36695103_1_fastqc.html
│   │   ├── SRR36695103_1_fastqc.zip
│   │   ├── SRR36695103_2_fastqc.html
│   │   └── SRR36695103_2_fastqc.zip
│   ├── hisat2
│   ├── multiqc
│   │   ├── multiqc_data
│   │   │   ├── multiqc.log
│   │   │   ├── multiqc_citations.txt
│   │   │   ├── multiqc_data.json
│   │   │   ├── multiqc_fastqc.txt
│   │   │   ├── multiqc_general_stats.txt
│   │   │   ├── multiqc_software_versions.txt
│   │   │   └── multiqc_sources.txt
│   │   ├── multiqc_data_1
│   │   │   ├── multiqc.log
│   │   │   ├── multiqc_citations.txt
│   │   │   ├── multiqc_data.json
│   │   │   ├── multiqc_fastqc.txt
│   │   │   ├── multiqc_general_stats.txt
│   │   │   ├── multiqc_software_versions.txt
│   │   │   └── multiqc_sources.txt
│   │   ├── multiqc_report.html
│   │   └── multiqc_report_1.html
│   └── samtools
└── reference
    ├── gtf
    │   └── gencode.vM39.primary_assembly.annotation.gtf.gz
    └── hisat2
        ├── hisat2_v220_index_GRCm39_primary_ERCC
        │   ├── hisat2_build_210224.log
        │   ├── hisat2_v220_index_GRCm39pri_ERCC.1.ht2
        │   ├── hisat2_v220_index_GRCm39pri_ERCC.2.ht2
        │   ├── hisat2_v220_index_GRCm39pri_ERCC.3.ht2
        │   ├── hisat2_v220_index_GRCm39pri_ERCC.4.ht2
        │   ├── hisat2_v220_index_GRCm39pri_ERCC.5.ht2
        │   ├── hisat2_v220_index_GRCm39pri_ERCC.6.ht2
        │   ├── hisat2_v220_index_GRCm39pri_ERCC.7.ht2
        │   └── hisat2_v220_index_GRCm39pri_ERCC.8.ht2
        └── hisat2_v220_index_GRCm39_primary_ERCC.tar
```

Agora rodei o alinhamento e os processamentos dos BAM e SAMs, criei um script alignement.sh pra isso.

```bash
# alignement.sh
for sample in SRR36695098 SRR36695099 SRR36695100 SRR36695101 SRR36695102 SRR36695103
do
    echo "========================================"
    echo "Processing $sample"
    echo "========================================"

    # 1. HISAT2 alignment + directly sort BAM
    hisat2 \
        -x reference/hisat2/hisat2_v220_index_GRCm39_primary_ERCC/hisat2_v220_index_GRCm39pri_ERCC \
        -1 fastq_subset/${sample}_1.fastq.gz \
        -2 fastq_subset/${sample}_2.fastq.gz \
        2> qc/hisat2/${sample}.log \
    | samtools sort \
        -o bam/${sample}.sorted.bam

    # 2. Index BAM
    samtools index \
        bam/${sample}.sorted.bam

    # 3. Alignment statistics
    samtools flagstat \
        bam/${sample}.sorted.bam \
        > qc/samtools/${sample}.flagstat.txt

    # 4. Count reads/fragments assigned to genes
    featureCounts \
        -a reference/gtf/gencode.vM39.primary_assembly.annotation.gtf \
        -o counts/${sample}_counts.txt \
        -t exon \
        -g gene_id \
        -p \
        bam/${sample}.sorted.bam \
        > qc/featureCounts_${sample}.log 2>&1

    echo "$sample finished."
    echo
done
```

Então fiz a contagem de reads por gene:

```bash
 featureCounts \
    -T 4 \
    -a reference/gtf/gencode.vM39.primary_assembly.annotation.gtf \
    -o counts/gene_counts.txt \
    -t exon \
    -g gene_id \
    -p \
    bam/SRR36695098.sorted.bam \
    bam/SRR36695099.sorted.bam \
    bam/SRR36695100.sorted.bam \
    bam/SRR36695101.sorted.bam \
    bam/SRR36695102.sorted.bam \
    bam/SRR36695103.sorted.bam
```