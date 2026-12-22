#!/bin/bash

# --- 1. SET VARIABLES ---
#SAMPLEFOLDER="CD-1"                                                   #NAME OF LIBRARY
#HIFI_BAM="CD-1.hifi_reads"                                   # Your input HiFi reads
SAMPLEFOLDER="PNH2-1_test"                                                   #NAME OF LIBRARY
HIFI_BAM="PNH2-1.hifi_reads"                                   # Your input HiFi reads
ADAPTERS="../annotation/mas16_primers.fasta"                               # From PacBio (skera.how)
PRIMERS="../annotation/primers_10x_3_v31.fasta"                                           # 5p and 3p primers
WHITELIST="../annotation/3M-february-2018-REVERSE-COMPLEMENTED.txt"                   # Standard 10x barcode whitelist
REF_FA="../annotation/human_GRCh38_no_alt_analysis_set.fasta"        # Reference genome
REF_GTF="../annotation/gencode.v39.annotation.sorted.gtf"                # Reference annotation
REF_polyA="../annotation/polyA.list.txt"
REF_TSS="../annotation/refTSS_v3.3_human_coordinate.hg38.sorted.bed"
THREADS=24

mkdir -p ${SAMPLEFOLDER}/1-skera
mkdir -p ${SAMPLEFOLDER}/2-limma
mkdir -p ${SAMPLEFOLDER}/3-tag
mkdir -p ${SAMPLEFOLDER}/4-refine
mkdir -p ${SAMPLEFOLDER}/5-correct
mkdir -p ${SAMPLEFOLDER}/6-groupdedup
mkdir -p ${SAMPLEFOLDER}/7-collapse
mkdir -p ${SAMPLEFOLDER}/8-classify
mkdir -p ${SAMPLEFOLDER}/9-filter

module load smrtanalysis/25.3
#pigeon prepare ../annotation/gencode.v39.annotation.gtf $REF_FA #run only once

# --- 2. DE-CONCATENATION (Skera) ---
# Breaks the 16-segment arrays into individual S-reads
skera split ${SAMPLEFOLDER}/${HIFI_BAM}.bam $ADAPTERS ${SAMPLEFOLDER}/1-skera/${HIFI_BAM}.skera.bam -j $THREADS

# --- 3. PRIMER REMOVAL (Lima) ---
# Removes cDNA primers and orients reads
lima ${SAMPLEFOLDER}/1-skera/${HIFI_BAM}.skera.bam $PRIMERS ${SAMPLEFOLDER}/2-limma/${HIFI_BAM}.skera.bam --isoseq -j $THREADS

# Note: Lima produces a file named demux.primer_5p--primer_3p.bam

# --- 4. TAGGING (isoseq tag) ---
# Extracts the 16bp Barcode and 12bp UMI (10x 3' v3.1 design: T-12U-16B)
isoseq tag ${SAMPLEFOLDER}/2-limma/${HIFI_BAM}.skera.5p--3p.bam ${SAMPLEFOLDER}/3-tag/${HIFI_BAM}.skera.flt.bam --design T-12U-16B -j $THREADS

# --- 5. REFINING (isoseq refine) ---
# Trims polyA tails and filters for full-length transcripts
isoseq refine ${SAMPLEFOLDER}/3-tag/${HIFI_BAM}.skera.flt.bam $PRIMERS ${SAMPLEFOLDER}/4-refine/${HIFI_BAM}.skera.fltnc.bam --require-polya -j $THREADS

# --- 6. BARCODE CORRECTION (isoseq correct) ---
# Corrects sequencing errors in cell barcodes against the whitelist
isoseq correct ${SAMPLEFOLDER}/4-refine/${HIFI_BAM}.skera.fltnc.bam --barcodes $WHITELIST ${SAMPLEFOLDER}/5-correct/${HIFI_BAM}.skera.fltnc.corrected.bam -j $THREADS
samtools sort -t CB ${SAMPLEFOLDER}/5-correct/${HIFI_BAM}.skera.fltnc.corrected.bam -o ${SAMPLEFOLDER}/5-correct/${HIFI_BAM}.skera.fltnc.corrected.sorted.bam
isoseq bcstats --json ${SAMPLEFOLDER}/5-correct/${HIFI_BAM}.skera.fltnc.corrected.report.json -o ${SAMPLEFOLDER}/5-correct/${HIFI_BAM}.skera.bcstats.tsv ${SAMPLEFOLDER}/5-correct/${HIFI_BAM}.skera.fltnc.corrected.sorted.bam
# --- 7. DEDUPLICATION (isoseq groupdedup) ---
# Collapses molecules with the same CBC and UMI
isoseq groupdedup ${SAMPLEFOLDER}/5-correct/${HIFI_BAM}.skera.fltnc.corrected.sorted.bam ${SAMPLEFOLDER}/6-groupdedup/${HIFI_BAM}.skera.fltnc.grpdedup.bam -j $THREADS

# --- 8. ALIGNMENT (pbmm2) ---
# Maps the deduplicated transcripts to the genome
pbmm2 align $REF_FA ${SAMPLEFOLDER}/6-groupdedup/${HIFI_BAM}.skera.fltnc.grpdedup.bam ${SAMPLEFOLDER}/7-collapse/${HIFI_BAM}.skera.fltnc.grpdedup.mapped.sorted.bam --preset ISOSEQ --sort -j $THREADS

# --- 9. COLLAPSE & CLASSIFY (isoseq collapse & pigeon) ---
# Collapses redundant isoforms and classifies them (SQANTI3-style)
isoseq collapse ${SAMPLEFOLDER}/7-collapse/${HIFI_BAM}.skera.fltnc.grpdedup.mapped.sorted.bam ${SAMPLEFOLDER}/8-classify/${HIFI_BAM}.skera.fltnc.grpdedup.mapped.collapsed.gff
pigeon prepare ${SAMPLEFOLDER}/8-classify/${HIFI_BAM}.skera.fltnc.grpdedup.mapped.collapsed.gff
pigeon classify ${SAMPLEFOLDER}/8-classify/${HIFI_BAM}.skera.fltnc.grpdedup.mapped.collapsed.sorted.gff $REF_GTF $REF_FA --cage-peak $REF_TSS --poly-a $REF_polyA --fl ${SAMPLEFOLDER}/8-classify/${HIFI_BAM}.skera.fltnc.grpdedup.mapped.collapsed.abundance.txt -j $THREADS --out-dir ${SAMPLEFOLDER}/8-classify/ --out-prefix ${HIFI_BAM}.skera.fltnc.grpdedup.mapped.collapsed
pigeon filter ${SAMPLEFOLDER}/8-classify/${HIFI_BAM}.skera.fltnc.grpdedup.mapped.collapsed_classification.txt --isoforms ${SAMPLEFOLDER}/8-classify/${HIFI_BAM}.skera.fltnc.grpdedup.mapped.collapsed.sorted.gff
pigeon report ${SAMPLEFOLDER}/8-classify/${HIFI_BAM}.skera.fltnc.grpdedup.mapped.collapsed_classification.filtered_lite_classification.txt ${SAMPLEFOLDER}/8-classify/${HIFI_BAM}.skera.fltnc.grpdedup.mapped.collapsed_classification.filtered_lite_saturation.txt
# --- 10. GENERATE MATRICES (pigeon make-seurat) ---
# Creates the .mtx files for Seurat/Scanpy
cd ${SAMPLEFOLDER}/9-filter/
cp ../8-classify/${HIFI_BAM}.skera.fltnc.grpdedup.mapped.collapsed_classification.filtered_lite_classification.txt .
pigeon make-seurat --dedup ../../${SAMPLEFOLDER}/6-groupdedup/${HIFI_BAM}.skera.fltnc.grpdedup.fasta --group ../../${SAMPLEFOLDER}/8-classify/${HIFI_BAM}.skera.fltnc.grpdedup.mapped.collapsed.group.txt -j $THREADS --keep-novel-genes ../../${SAMPLEFOLDER}/9-filter/${HIFI_BAM}.skera.fltnc.grpdedup.mapped.collapsed_classification.filtered_lite_classification.txt
rm ${HIFI_BAM}.skera.fltnc.grpdedup.mapped.collapsed_classification.filtered_lite_classification.txt
cd ../../
rm ${SAMPLEFOLDER}/1-skera/*.bam
rm ${SAMPLEFOLDER}/1-skera/*.bam.pbi
rm ${SAMPLEFOLDER}/1-skera/*read_lengths.csv
rm ${SAMPLEFOLDER}/1-skera/*found_adapters.csv.gz
rm ${SAMPLEFOLDER}/2-limma/*.bam
rm ${SAMPLEFOLDER}/2-limma/*.report
rm ${SAMPLEFOLDER}/2-limma/*.clips
rm ${SAMPLEFOLDER}/2-limma/*.bam.pbi
rm ${SAMPLEFOLDER}/3-tag/*
rm ${SAMPLEFOLDER}/4-refine/*.bam
rm ${SAMPLEFOLDER}/4-refine/*.report.csv
rm ${SAMPLEFOLDER}/4-refine/*.bam.pbi
rm ${SAMPLEFOLDER}/5-correct/*.bam*
rm ${SAMPLEFOLDER}/6-groupdedup/*
rm ${SAMPLEFOLDER}/7-collapse/*
rm ${SAMPLEFOLDER}/8-classify/*read_stat.txt
rm ${SAMPLEFOLDER}/8-classify/*.fasta
exit 0


