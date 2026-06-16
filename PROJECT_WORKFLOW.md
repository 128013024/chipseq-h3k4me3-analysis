# H3K4me3 ChIP-seq Analysis Pipeline

## Dataset

### ChIP Sample

* SRR8925692 (H3K4me3)

### Input Control

* SRR8925694

### Reference Genome

* Human hg38

---

# Step 0: Project Setup

```bash
mkdir -p ~/chipseq_project
cd ~/chipseq_project

mkdir -p \
raw_data \
qc \
genome \
alignment/sam \
alignment/bam \
alignment/sorted_bam \
alignment/stats \
peaks/macs2 \
bigwig \
annotation \
motifs \
enrichment \
figures \
paper \
scripts
```

---

# Step 1: Software Installation

```bash
conda create -n chipseq python=3.10 -y
conda activate chipseq

conda install -c bioconda \
sra-tools \
fastqc \
multiqc \
bowtie2 \
samtools \
macs2 \
deeptools \
bedtools -y
```

---

# Step 2: Download Data

```bash
cd raw_data

prefetch SRR8925692
fasterq-dump SRR8925692

prefetch SRR8925694
fasterq-dump SRR8925694
```

---

# Step 3: Quality Control

```bash
fastqc raw_data/SRR8925692.fastq -o qc
fastqc raw_data/SRR8925694.fastq -o qc

multiqc qc -o qc
```

---

# Step 4: Download Reference Genome

```bash
cd genome

wget https://hgdownload.soe.ucsc.edu/goldenPath/hg38/bigZips/hg38.fa.gz

gunzip hg38.fa.gz
```

---

# Step 5: Build Bowtie2 Index

```bash
mkdir hg38_index

bowtie2-build \
hg38.fa \
hg38_index/hg38
```

---

# Step 6: Alignment

```bash
bowtie2 \
-x genome/hg38_index/hg38 \
-U raw_data/SRR8925692.fastq \
-S alignment/sam/SRR8925692.sam

bowtie2 \
-x genome/hg38_index/hg38 \
-U raw_data/SRR8925694.fastq \
-S alignment/sam/SRR8925694.sam
```

---

# Step 7: BAM Processing

```bash
samtools view -bS alignment/sam/SRR8925692.sam \
> alignment/bam/SRR8925692.bam

samtools view -bS alignment/sam/SRR8925694.sam \
> alignment/bam/SRR8925694.bam

samtools sort alignment/bam/SRR8925692.bam \
-o alignment/sorted_bam/SRR8925692.sorted.bam

samtools sort alignment/bam/SRR8925694.bam \
-o alignment/sorted_bam/SRR8925694.sorted.bam

samtools index alignment/sorted_bam/SRR8925692.sorted.bam

samtools index alignment/sorted_bam/SRR8925694.sorted.bam
```

---

# Step 8: Peak Calling

```bash
macs2 callpeak \
-t alignment/sorted_bam/SRR8925692.sorted.bam \
-c alignment/sorted_bam/SRR8925694.sorted.bam \
-f BAM \
-g hs \
-n H3K4me3 \
--outdir peaks/macs2
```

Output:

* H3K4me3_peaks.narrowPeak
* H3K4me3_summits.bed
* H3K4me3_peaks.xls

---

# Step 9: BigWig Generation

```bash
bamCoverage \
-b alignment/sorted_bam/SRR8925692.sorted.bam \
-o bigwig/H3K4me3.bw

bamCoverage \
-b alignment/sorted_bam/SRR8925694.sorted.bam \
-o bigwig/Input.bw
```

---

# Step 10: IGV Visualization

Load:

* H3K4me3.bw
* Input.bw
* H3K4me3_peaks.narrowPeak

Visual inspection confirms strong promoter-associated enrichment.

---

# Step 11: Peak Annotation

Tool:

* ChIPseeker

Outputs:

* H3K4me3_annotation.csv
* H3K4me3_annotation_pie.pdf

---

# Step 12: GO Enrichment Analysis

Tool:

* clusterProfiler

Top Biological Processes:

* Ribonucleoprotein complex biogenesis
* Mitotic cell cycle phase transition
* Golgi vesicle transport
* Regulation of autophagy
* DNA metabolic process regulation

Outputs:

* GO_enrichment.csv
* GO_dotplot.pdf
* GO_barplot.pdf
* GO_emapplot.pdf

---

# Step 13: KEGG Enrichment Analysis

Top Pathways:

* Cell Cycle
* Endocytosis
* Axon Guidance
* Salmonella Infection
* Cellular Senescence

Outputs:

* KEGG_enrichment.csv
* KEGG_dotplot.pdf

---

# Step 14: Motif Discovery

Tool:

* HOMER

```bash
findMotifsGenome.pl \
peaks/macs2/H3K4me3_peaks.narrowPeak \
hg38 \
motifs \
-size 200 \
-p 2
```

Top Motifs:

* IRF2
* IRF1
* IRF8
* ISRE
* ERG
* FLI1
* ETV2

---

# Final Results

Total Peaks:

* 39,178

Average Peak Width:

* 1313.62 bp

Major Findings:

* Strong promoter enrichment typical of H3K4me3.
* Enrichment of cell-cycle and transcription-related pathways.
* Significant IRF/ETS family transcription factor motifs.
* Successful end-to-end ChIP-seq analysis from raw SRA data to biological interpretation.
