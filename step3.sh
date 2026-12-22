#!/bin/bash
#SBATCH --cpus-per-task=32
#SBATCH --mem=1200g
#SBATCH --time=80:00:00
#sbatch --partition=largemem --gres=lscratch:500 --cpus-per-task=32 --mem=1200g --time=80:00:00 rhett_PNH_LARGEMEM_all.sh
#https://github.com/RhettRautsaw/StJude_PacBio-WDL-tutorial/tree/main/Kinnex_IsoSeq_Pipelines#10x-single-cell-iso-seq
module load smrtanalysis/25.3
module load isoquant
isoquant -t 28 -d pacbio --yaml 08_scKinnex.isoquant.yaml -r ../annotation/human_GRCh38_no_alt_analysis_set.fasta -g ../annotation/gencode.v39.annotation.sorted.gtf --complete_genedb -o 08_scKinnex.isoquant_all --read_group tag:XB --sqanti_output --bam_tags CB,XB --counts_format mtx #--resume  # --process_only_chr chr1
exit 1

