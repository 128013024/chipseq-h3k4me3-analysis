library(ChIPseeker)
library(TxDb.Hsapiens.UCSC.hg38.knownGene)

txdb <- TxDb.Hsapiens.UCSC.hg38.knownGene

peakAnno <- annotatePeak(
"peaks/macs2/H3K4me3_peaks.narrowPeak",
TxDb = txdb,
tssRegion = c(-3000,3000)
)

write.csv(
as.data.frame(peakAnno),
"annotation/H3K4me3_annotation.csv"
)

pdf("annotation/H3K4me3_annotation.pdf")
plotAnnoPie(peakAnno)
dev.off()
