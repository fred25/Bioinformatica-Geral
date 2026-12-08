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
