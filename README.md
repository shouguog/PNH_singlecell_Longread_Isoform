# Single-Cell Long-Read Isoform Pipeline

An end-to-end bioinformatics workflow for processing PacBio Kinnex full-length single-cell transcriptomic data, reconstructing transcript isoforms, and evaluating functional isoform switching for **Paroxysmal nocturnal hemoglobinuria**. Single-cell RNA sequencing has previously been reported in <a href="https://www.nature.com/articles/s41375-026-02914-5" target="_blank">Mizumaki H, Gao S, Wu Z, et al. Leukemia. 2026;40(7):1368-1380</a>.

# Overview
This repository integrates PacBio Iso-Seq read processing, IsoQuant transcript quantification, and SQANTI3 structural classification to uncover cell-type-specific splicing and isoform diversity from long-read single-cell libraries.

The pipeline is based on:

- **[Iso-Seq](https://isoseq.how)**, PacBio's full-length transcript processing workflow
- **[SQANTI3](https://github.com/conesalab/SQANTI3)**, for isoform quality control, classification and filtering
- **Kinnex_IsoSeq_pipelines**, the Kinnex single-cell Iso-Seq workflow (see the Kinnex-scRNA workflow figure below)

## Workflow overview

<img src="Kinnex_scRNA_Workflow.png" alt="ABCD" width="600">
*Figure 1. Kinnex single-cell RNA workflow. Figure provided by Dr. Rhett Rautsaw ([https://rhettrautsaw.github.io/](https://rhettrautsaw.github.io/)).*
<img src="isoseq-clustering-workflow.png" alt="ABCD" width="600">
*Figure 2. Iso-Seq workflow. Source: [isoseq.how](https://isoseq.how).*
<img src="pb_colors_categories.png" alt="ABCD" width="600">
*Figure 3. Isoform Categary. Source: [isoseq.how](https://isoseq.how).*

## Repository contents

| File | Description |
|------|-------------|
| `step0.sh` | Step 0: Standard isoseq3 pipeline|
| `step1.sh` | Step 1: Collapses molecules with the same CBC and UMI|
| `step2.sh` | Step 2: Prefix read names, copy CB to XB, and update SM tag in header|
| `step3.sh` | Step 3: Run Isoquant with the modified bam file|
| `08_scKinnex.isoquant.yaml` | IsoQuant configuration for the scKinnex data |
| `Kinnex_IsoSeq_Pipelines/resources/README.md` | Notes from the Kinnex_IsoSeq_pipelines workflow |


## Requirements

• PacBio SMRT Link / Iso-Seq tools and pbmm2

• IsoQuant and SQANTI3

• Conda / SLURM cluster environment (such as NIH Biowulf)

## Usage

Run the steps in order:

## Configuration
`08_scKinnex.isoquant.yaml` holds the IsoQuant settings. See step3.sh for the reference genome, annotation, input BAMs, output directory. huge memory and disk storage needed.

## Acknowledgments

We thank **Dr. Rhett Rautsaw** for helpful discussion and for providing the Kinnex-scRNA workflow figure.

## References and links

- Iso-Seq documentation: [isoseq.how](https://isoseq.how)
- Dr. Rhett Rautsaw: [rhettrautsaw.github.io](https://rhettrautsaw.github.io/)
- SQANTI3: [github.com/conesalab/SQANTI3](https://github.com/conesalab/SQANTI3)

## Contact

Shouguo Gao, Ph.D. (gaos2@nih.gov).
