#!/bin/bash
#https://github.com/RhettRautsaw/StJude_PacBio-WDL-tutorial/tree/main/Kinnex_IsoSeq_Pipelines#10x-single-cell-iso-seq
module load smrtanalysis/25.3

#python ../MultipleSamples/StJude_PacBio-WDL-tutorial-main/Kinnex_IsoSeq_Pipelines/resources/addXBtag.py ../AN00027692/CD-1/6-groupdedup_isoquant/CD-1.hifi_reads.skera.fltnc.grpdedup.bam CD1 06_CD1.dedup.xc.bam
pbmm2 align -j 32 --preset ISOSEQ --sort ../annotation/human_GRCh38_no_alt_analysis_set.fasta 06_CD1.dedup.xc.bam 07_CD1.scKinnex.fltnc.bc.dedup.align.bam -j 24
realpath 07_*.scKinnex.fltnc.bc.dedup.align.bam > 07_scKinnex.fltnc.bc.dedup.align.fofn
perl -pe 's/.*07_//g' 07_scKinnex.fltnc.bc.dedup.align.fofn | perl -pe 's/.scKinnex.fltnc.*//g' > 07_scKinnex.fltnc.bc.dedup.align.labels
python ../MultipleSamples/StJude_PacBio-WDL-tutorial-main/Kinnex_IsoSeq_Pipelines/resources/isoquant_generateYAML.py -e 08_scKinnex.isoquant -o 08_scKinnex.isoquant.yaml -b 07_scKinnex.fltnc.bc.dedup.align.fofn -l 07_scKinnex.fltnc.bc.dedup.align.labels
