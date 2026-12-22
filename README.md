# PNH Single-Cell Long-Read (PacBio Kinnex) Pipeline

A pipeline for single-cell long-read RNA-seq analysis of PacBio Kinnex (MAS-Seq) data for the **PNH project**.

The pipeline is based on:

- **[Iso-Seq](https://isoseq.how)**, PacBio's full-length transcript processing workflow
- **[SQANTI3](https://github.com/conesalab/SQANTI3)**, for isoform quality control, classification and filtering
- **Kinnex_IsoSeq_pipelines**, the Kinnex single-cell Iso-Seq workflow (see the Kinnex-scRNA workflow figure below)

## Workflow overview

![Kinnex scRNA workflow](images/Kinnex-scRNA_workflow.png)

*Figure 1. Kinnex single-cell RNA workflow. Figure provided by Dr. Rhett Rautsaw ([https://rhettrautsaw.github.io/](https://rhettrautsaw.github.io/)).*

![Iso-Seq figure 1](images/isoseq_figure1.png)

*Figure 2. Iso-Seq workflow. Source: [isoseq.how](https://isoseq.how).*

![Iso-Seq figure 2](images/isoseq_figure2.png)

*Figure 3. Iso-Seq workflow. Source: [isoseq.how](https://isoseq.how).*

## Repository contents

| File | Description |
|------|-------------|
| `step0.sh` | Step 0: TODO |
| `step1.sh` | Step 1: TODO |
| `step2.sh` | Step 2: TODO |
| `step3.sh` | Step 3: TODO |
| `08_scKinnex.isoquant.yaml` | IsoQuant configuration for the scKinnex data |
| `READMEkinnex.md` | Notes from the Kinnex_IsoSeq_pipelines workflow |
| `images/` | Figures used in this README |

## Requirements

TODO: list software and versions (e.g. Iso-Seq / SMRT Link tools, pbmm2, SQANTI3, IsoQuant, scheduler/conda environment).

## Usage

Run the steps in order:

```bash
bash step0.sh   # TODO: describe
bash step1.sh   # TODO: describe
bash step2.sh   # TODO: describe
bash step3.sh   # TODO: describe
```

### Step 0: TODO
Inputs / outputs / key parameters.

### Step 1: TODO
Inputs / outputs / key parameters.

### Step 2: TODO
Inputs / outputs / key parameters.

### Step 3: TODO
Inputs / outputs / key parameters.

## Configuration

`08_scKinnex.isoquant.yaml` holds the IsoQuant settings. TODO: summarize the main fields (reference genome, annotation, input BAMs, output directory).

## Acknowledgments

We thank **Dr. Rhett Rautsaw** for helpful discussion and for providing the Kinnex-scRNA workflow figure.

## References and links

- Iso-Seq documentation: [isoseq.how](https://isoseq.how)
- Dr. Rhett Rautsaw: [rhettrautsaw.github.io](https://rhettrautsaw.github.io/)
- SQANTI3: [github.com/conesalab/SQANTI3](https://github.com/conesalab/SQANTI3)

## Contact

TODO: maintainer name and email.
