# incluir bibliotecas
library(Seurat)
library(tidyverse)

# definir diretorio
setwd("~/Documents/UFRGS/6s/bioinfo_geral/Bioinformatica-Geral/AT3")

# abrir arquivos
arquivos <- list.files(path = "data", pattern = ".mtx+")
sample_names <- gsub("_matrix.mtx.gz", "", arquivos)

for (arquivo in arquivos) {
  name <- gsub("_matrix.mtx.gz", "", arquivo)
  arquivo <- paste0("./data/", arquivo)
  arquivo_feature <- gsub("matrix.mtx.gz", "features.tsv.gz", arquivo)
  arquivo_barcodes <- gsub("matrix.mtx.gz", "barcodes.tsv.gz", arquivo)
  
  mtx <- ReadMtx(mtx = arquivo,
                 features = arquivo_feature,
                 cells = arquivo_barcodes)
  
  assign(name, CreateSeuratObject(counts = mtx))
}

# Limpar mtx imediatamente
rm(mtx)

# Juntar todos os dados (usando sample_names explícito em vez de ls()[5:9]!)
merged_seurat <- merge(GSM9653908_CP, 
                       y = c(GSM9653909_PP3D, GSM9653910_PP7D, GSM9653911_TP3D, GSM9653912_TP7D),
                       add.cell.ids = sample_names,
                       project = "Atividade")

# Limpar objetos individuais da RAM
rm(list = sample_names)
gc()

## Controle de Qualidade
merged_seurat$sample <- rownames(merged_seurat@meta.data)
merged_seurat@meta.data <- separate(merged_seurat@meta.data, 
                                    col = "sample", into = c("Code", "Type", "Barcode"),
                                    sep = "_")

merged_seurat$mitoPercent <- PercentageFeatureSet(merged_seurat, pattern = "^MT-")

violino <- VlnPlot(merged_seurat, features = c("nFeature_RNA", "nCount_RNA", "mitoPercent"), ncol = 3)
scatter <- FeatureScatter(merged_seurat, feature1 = "nCount_RNA", feature2 = "nFeature_RNA") +
  geom_smooth(method = 'lm')
violino / scatter

# Filtrar!
merged_seurat <- subset(merged_seurat, subset = nCount_RNA > 800 &
                          nFeature_RNA > 500 &
                          mitoPercent < 10)

rm(violino, scatter)
gc()

## Workflow da aula (Sem integração - para comparação)
merged_seurat <- NormalizeData(object = merged_seurat)
merged_seurat <- FindVariableFeatures(object = merged_seurat)
merged_seurat <- ScaleData(object = merged_seurat)
merged_seurat <- RunPCA(object = merged_seurat)
ElbowPlot(merged_seurat)
merged_seurat <- FindNeighbors(object = merged_seurat, dims = 1:15)
merged_seurat <- FindClusters(object = merged_seurat)
merged_seurat <- RunUMAP(object = merged_seurat, dims = 1:15)

DimPlot(merged_seurat, reduction = 'umap', group.by = 'Type')
# Conclusão: precisa de integração!

## Integração rápida e leve (Método nativo Seurat v5 com RPCA)
# 1. Garantir que as layers estão organizadas corretamente por 'Type'
merged_seurat[["RNA"]] <- JoinLayers(merged_seurat[["RNA"]])
merged_seurat[["RNA"]] <- split(merged_seurat[["RNA"]], f = merged_seurat$Type)

# 2. Normalizar, achar features, escalar e rodar PCA por grupo ('Type')
merged_seurat <- NormalizeData(merged_seurat, verbose = FALSE)
merged_seurat <- FindVariableFeatures(merged_seurat, nfeatures = 2000, verbose = FALSE)
merged_seurat <- ScaleData(merged_seurat, verbose = FALSE)
merged_seurat <- RunPCA(merged_seurat, npcs = 30, verbose = FALSE)
gc()

# 3. Integrar usando RPCA (substitui SplitObject + FindIntegrationAnchors + IntegrateData)
merged_seurat <- IntegrateLayers(
  object = merged_seurat,
  method = RPCAIntegration,
  orig.reduction = "pca",
  new.reduction = "integrated.rpca",
  dims = 1:30
)

# 4. Reunir as layers novamente para análises futuras (FindMarkers, etc.)
merged_seurat[["RNA"]] <- JoinLayers(merged_seurat[["RNA"]])
gc()

# 5. Clustering e UMAP nos dados integrados (usando dims = 1:15 ou 1:30 conforme seu ElbowPlot)
merged_seurat <- FindNeighbors(merged_seurat, reduction = "integrated.rpca", dims = 1:15)
merged_seurat <- FindClusters(merged_seurat)
merged_seurat <- RunUMAP(merged_seurat, reduction = "integrated.rpca", dims = 1:15)

# Plotar o antes vs. depois da integração!
p_antes <- DimPlot(merged_seurat, reduction = "umap", group.by = "Type") + ggtitle("Integrado (RPCA)")
p_antes

# 1. Definir a identidade ativa como 'Type' (CP, PP3D, PP7D, TP3D, TP7D)
Idents(merged_seurat) <- "Type"

# (Opcional) Ordenar os níveis de 'Type' de forma lógica para o gráfico
merged_seurat$Type <- factor(merged_seurat$Type, 
                             levels = c("CP", "PP3D", "PP7D", "TP3D", "TP7D"))
Idents(merged_seurat) <- "Type"

# 2. Encontrar os genes marcadores positivos de cada grupo 'Type'
# only.pos = TRUE pega apenas genes mais expressos em cada grupo (ideal para heatmap)
markers_type <- FindAllMarkers(
  merged_seurat,
  only.pos = TRUE,
  min.pct = 0.25,
  logfc.threshold = 0.25
)

# 3. Selecionar os top 5 (ou top 10) genes mais significativos de cada 'Type'
top_genes <- markers_type %>%
  group_by(cluster) %>%
  slice_max(n = 5, order_by = avg_log2FC) %>%
  pull(gene) %>%
  unique()

# 4. Escalar apenas os genes selecionados (evita estourar a memória RAM!)
merged_seurat <- ScaleData(merged_seurat, features = top_genes, verbose = FALSE)

# 5. Gerar o Heatmap
DoHeatmap(
  merged_seurat,
  features = top_genes,
  group.by = "Type",
  size = 3.5,          # tamanho do texto dos grupos no topo
  angle = 45           # inclinação dos nomes no topo para não sobrepor
) + 
  scale_fill_viridis_c(option = "magma") # (Opcional) paleta de cores mais nítida; remova se preferir o padrão roxo/amarelo

# 1. Garantir que os dados variáveis estão calculados no assay RNA unido
merged_seurat <- FindVariableFeatures(merged_seurat, selection.method = "vst", nfeatures = 2000)

# 2. Pegar os top 10 genes mais variáveis para rotular no gráfico
top10 <- head(VariableFeatures(merged_seurat), 10)

# 3. Criar o gráfico base e adicionar os nomes dos top 10 genes
plot1 <- VariableFeaturePlot(merged_seurat)
plot2 <- LabelPoints(plot = plot1, points = top10, repel = TRUE)

plot2
