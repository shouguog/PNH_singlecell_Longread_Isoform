#!/bin/bash

# --- 1. SET VARIABLES ---
SAMPLEFOLDER="CD-1"                                                   #NAME OF LIBRARY
HIFI_BAM="CD-1.hifi_reads"                                   # Your input HiFi reads
#SAMPLEFOLDER="PNH2-1"                                                   #NAME OF LIBRARY
#HIFI_BAM="PNH2-1.hifi_reads"                                   # Your input HiFi reads
ADAPTERS="../annotation/mas16_primers.fasta"                               # From PacBio (skera.how)
PRIMERS="../annotation/primers_10x_3_v31.fasta"                                           # 5p and 3p primers
WHITELIST="../annotation/3M-february-2018-REVERSE-COMPLEMENTED.txt"                   # Standard 10x barcode whitelist
REF_FA="../annotation/human_GRCh38_no_alt_analysis_set.fasta"        # Reference genome
REF_GTF="../annotation/gencode.v39.annotation.sorted.gtf"                # Reference annotation
REF_polyA="../annotation/polyA.list.txt"
REF_TSS="../annotation/refTSS_v3.3_human_coordinate.hg38.sorted.bed"
THREADS=24

module load smrtanalysis/25.3
# --- 7. DEDUPLICATION (isoseq groupdedup) ---
# Collapses molecules with the same CBC and UMI
isoseq groupdedup ${SAMPLEFOLDER}/5-correct_isoquant/${HIFI_BAM}.skera.fltnc.corrected.sorted.bam ${SAMPLEFOLDER}/6-groupdedup_isoquant/${HIFI_BAM}.skera.fltnc.grpdedup.bam -j $THREADS

rm ${SAMPLEFOLDER}/1-skera_isoquant/*
rm ${SAMPLEFOLDER}/2-limma_isoquant/*
rm ${SAMPLEFOLDER}/3-tag_isoquant/*
rm ${SAMPLEFOLDER}/4-refine_isoquant/*
rm ${SAMPLEFOLDER}/5-correct_isoquant/*
exit 0

