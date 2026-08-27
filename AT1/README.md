# TAREFA 1
##Frederico Mattos, Igor Pacheco, Lucas Wisnieswski

O genoma escolhido foi da bactéria Yersinia pestis biovar Microtus, encontrada na bacteria-0-collection no site https://ftp.ensemblgenomes.ebi.ac.uk/pub/bacteria/current/,
o repositório da bactéria possui três genomas do cromossomo depositado a versão dna_rm mostra partes repetitivas do genoma com 'N's, a versão dna_sm mostra partes repetitivas 
do genoma com a versão minúscula da própria base, ambas foram descartadas por poder confundir o alinhador ou na possibilidade de perder informações valiosas, sobrando então a 
versão padrão.

As reads escolhidas possuem o código SRA - SRR38438701, podendo ser obtidas em https://trace.ncbi.nlm.nih.gov/Traces/?view=run_browser&page_size=10&acc=SRR38438701&display=metadata.
Depois da escolha dos inputs utilizamos o alinhador Bowtie2, com o comando - bowtie2 -x ./index/yersinia_index -U SRR38438701.fastq -p 8 | samtools view -b -o alinhamento.bam
além das flags obrigatórias de input e output, usamos a flag '-p' para limitar o número de núcleos do processador.

Um erro interessante de se mencionar foi que, na primeira vez que se rodou o comando, o .sam era printado diretamente na tela, sendo muito complicado de se ler, a solução foi usar a 
pipe com o samtools para transformar o output para .bam diretamente, a flag -b no samtools implica um salvamento do arquivo .bam na sua versão comprimida. Após, visualizamos no IGV.

Dentro do IGV, é possivel visualizar o genoma junto com sua cobertura, o que traz robustez ao alinhamento.


