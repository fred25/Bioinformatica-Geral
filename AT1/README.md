# TAREFA 1
## Frederico Mattos, Igor Pacheco, Lucas Wisnieswski

O genoma escolhido foi da bactéria Yersinia pestis biovar Microtus, encontrada na bacteria-0-collection [neste site](https://ftp.ensemblgenomes.ebi.ac.uk/pub/bacteria/current/),
o repositório da bactéria possui três genomas do cromossomo depositado a versão dna_rm mostra partes repetitivas do genoma com 'N's, a versão dna_sm mostra partes repetitivas 
do genoma com a versão minúscula da própria base, ambas foram descartadas por poder confundir o alinhador ou na possibilidade de perder informações valiosas, sobrando então a 
versão padrão.

![imagens genomas de referências](images/genomas_de_referencia.png)

As reads escolhidas possuem o código SRA - SRR38438701, podendo ser obtidas no [Sequence Read Archive](https://trace.ncbi.nlm.nih.gov/Traces/?view=run_browser&page_size=10&acc=SRR38438701&display=metadata).
Depois da escolha dos inputs utilizamos o alinhador Bowtie2, com o comando: 

```bash
bowtie2 -x ./index/yersinia_index -U SRR38438701.fastq -p 8 | samtools view -b -o alinhamento.bam
```

além das flags obrigatórias de input e output, usamos a flag '-p' para definir o número de núcleos do processador.

Um erro interessante de se mencionar foi que, na primeira vez que se rodou o comando, o .sam era printado diretamente na tela, sendo muito complicado de se ler, a solução foi usar a 
pipe com o samtools para transformar o output para .bam diretamente, a flag -b no samtools implica um salvamento do arquivo .bam na sua versão comprimida. Após, visualizamos no IGV.

Dentro do IGV, é possivel visualizar o genoma junto com sua cobertura, o que traz robustez ao alinhamento. A cobertura é uma medida de o quão completo foi o sequenciamento, mostra onde as reads mais se sobrepõe, podendo ser utilizada como uma medida da confiabilidade do sequenciamento naquele ponto específico. Também pode ser utilizado para identificar possíveis regiões repetitivas no DNA, que normalmente acumulam muitas reads curtas "empilhadas".

![imagem cobertura](images/coverage.png)

Também podemos visualizar o alinhamento de cada read individualmente no gráfico "empilhado":

![imagem alinhamentos](images/alinhamentos.png)

Essa visualização permite ver mismatches no alinhamento e identificar possíveis erros do sequenciamento.

## Pipeline

A pipeline utilizada está disponível no arquivo: ```pipeline.sh```

Para utilizar faça:

```bash
./pipeline.sh caminho/para/o/genoma.fa caminho/para/as/reads.fq
```