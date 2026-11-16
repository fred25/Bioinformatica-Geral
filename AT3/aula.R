# importar bibliotecas
library(Seurat)

# definir diretorio de trabalho
setwd("/home/fred/Documents/UFRGS/6s/bioinfo_geral/Bioinformatica-Geral/AT3")

# Abrir arquivo
mtx_obj <- ReadMtx(mtx = "data/GSM9653908_CP_matrix.mtx.gz",
                   features = "data/GSM9653908_CP_features.tsv.gz",
                   cells = "data/GSM9653908_CP_barcodes.tsv.gz")

# criar objeto seurat 
seurat_mtx <- CreateSeuratObject(counts = mtx_obj,
                                 min.cells = 3,
                                 min.features = 200,
                                 project = "Trab3")
str(seurat_mtx)

# Bloco 2 aula
library(tidyverse)

View(seurat_mtx@meta.data)

# verificar genes mitocondriais
seurat_mtx[["percent.mt"]] <- PercentageFeatureSet(seurat_mtx, pattern="^MT-")
View(seurat_mtx@meta.data)

# Grafico de distribuicao dos genes nas celulas
VlnPlot(seurat_mtx, features=c("nFeature_RNA", "nCount_RNA", "percent.mt"))

# Grafico de correlacao de contagens e features
FeatureScatter(seurat_mtx, feature1="nCount_RNA", feature2="nFeature_RNA") + 
  geom_smooth(method="lm")

# Filtro padrao proposto
# mudei o filtro para 10% de gene mitocondrial pq achei q ficou muito poucas celulas
seurat_mtx <- subset(seurat_mtx, subset = nFeature_RNA > 200 & nFeature_RNA < 2500 & 
                       percent.mt < 10)

# AAAAA poderia usar o doubled finder aqui

# normalizacao
seurat_mtx <- NormalizeData(seurat_mtx)
str(seurat_mtx)

# identificar genes altamente variaveis
seurat_mtx <- FindVariableFeatures(seurat_mtx,
                                   selection.method = "vst",
                                   nfeatures = 2000)

top10 <- head(VariableFeatures(seurat_mtx), 10)

plot1 <- VariableFeaturePlot(seurat_mtx)
LabelPoints(plot=plot1, points = top10, relep=TRUE)

# scaling
# transforma tudo em z-score
seurat_mtx <- ScaleData(seurat_mtx, VariableFeatures(object = seurat_mtx))

# rodar PCA
seurat_mtx <- RunPCA(seurat_mtx, features=VariableFeatures(object=seurat_mtx))
print(seurat_mtx[["pca"]], dims = 1:5, nfeatures=5)
DimHeatmap(seurat_mtx, dims=1, cells = 500, balanced = TRUE)

# Determinar quantos componentes usar
ElbowPlot(seurat_mtx)

# clustering
seurat_mtx <- FindNeighbors(seurat_mtx, dims = 1:15)

# ver as resolucoes
seurat_mtx <- FindClusters(seurat_mtx, resolution = c(0.1, 0.3, 0.5, 0.7, 1))
View(seurat_mtx@meta.data)

# ver os clusters
DimPlot(seurat_mtx, group.by = "RNA_snn_res.0.1", label=TRUE)
DimPlot(seurat_mtx, group.by = "RNA_snn_res.0.5", label=TRUE)

# Escolher a resolucao
Idents(seurat_mtx) <- "RNA_snn_res.0.1"
Idents(seurat_mtx)

# Fazer o UMAP
seurat_mtx <- RunUMAP(seurat_mtx, dims=1:15)

DimPlot(seurat_mtx, reduction="umap")
Idents(seurat_mtx) <- "RNA_snn_res.0.3"
DimPlot(seurat_mtx, reduction="umap")
