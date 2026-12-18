# WHOLE-EXOME-SEQUENCING_Germline-data-
End-to-end Whole Exome Sequencing (WES) analysis pipeline covering FASTQ quality control, adapter trimming, BWA alignment, GATK variant calling, SNP/INDEL filtering, and ANNOVAR functional annotation.
# Whole Exome Sequencing (WES) Variant Calling and Annotation Pipeline

## 1. Project Overview

This repository contains a step-by-step bioinformatics workflow for Whole Exome Sequencing (WES) data analysis using Linux/WSL Ubuntu.

The pipeline starts with raw paired-end FASTQ files and performs sequencing quality control, adapter trimming, reference genome alignment, BAM processing, variant calling, variant filtering and functional annotation.

The final output is an annotated CSV file containing gene information, clinical significance, population allele frequencies, dbSNP identifiers and functional prediction scores.

## 2. Workflow Overview

```text
Raw Paired-End FASTQ Files
          |
          v
    Quality Control
       (FastQC)
          |
          v
    FASTQ Statistics
       (SeqKit)
          |
          v
   Adapter Trimming
    (Trimmomatic)
          |
          v
   Post-Trimming QC
       (FastQC)
          |
          v
  Reference Alignment
        (BWA)
          |
          v
  BAM Sorting
     (SAMtools)
          |
          v
  Add Read Groups
       (GATK)
          |
          v
  Mark Duplicates
       (GATK)
          |
          v
  Base Quality Score
    Recalibration
       (GATK)
          |
          v
    Variant Calling
   (HaplotypeCaller)
          |
          v
   GenotypeGVCFs
          |
          v
  SNP and INDEL Separation
          |
          v
    Variant Filtering
       (GATK)
          |
          v
   Combine SNPs and INDELs
      (BCFtools)
          |
          v
   Functional Annotation
       (ANNOVAR)
          |
          v
     Final Annotated CSV
```

## 3. Input Requirements

### Sequencing data

Paired-end FASTQ files:

- `SAMPLE_NAME_R1.fastq` – Forward reads
- `SAMPLE_NAME_R2.fastq` – Reverse reads

### Reference genome

- Genome build: GRCh38 / hg38
- Reference: `Homo_sapiens.GRCh38.dna.primary_assembly.fa`

### Known variant sites

- Mills known indel sites
- dbSNP138 known variant sites

### Annotation databases

- refGeneWithVer
- ClinVar
- dbSNP (avsnp151)
- dbNSFP
- gnomAD v4.1 Genome
- gnomAD v4.1 Exome

## 4. Software Requirements

| Tool | Application |
|---|---|
| Linux / WSL Ubuntu | Execution environment |
| SeqKit | FASTQ statistics |
| FastQC | Quality control |
| Trimmomatic | Adapter trimming |
| BWA | Sequence alignment |
| SAMtools | BAM processing |
| GATK 4.5.0.0 | Read processing and variant calling |
| BCFtools | VCF processing |
| ANNOVAR | Functional annotation |

## 5. Directory Structure

```text
WES_Project/
│
├── raw_fastq/
│   ├── SAMPLE_NAME_R1.fastq
│   └── SAMPLE_NAME_R2.fastq
│
├── fastqc_result/
│
├── trimmed_results/
│
├── trimmed_fastqc/
│
├── alignment/
│
└── scripts/
```

## 6. Pipeline Execution

Before running the scripts, define the sample name and project directory.

```bash
export SAMPLE_NAME="SAMPLE_NAME"
export PROJECT_DIR="/mnt/f/WES_Project"
```

Place the raw FASTQ files in the `raw_fastq/` directory.

Execute the scripts in the following order:

| Order | Script | Description |
|---|---|---|
| 01 | 01_fastq_qc.sh | FASTQ validation, statistics and initial QC |
| 02 | 02_trimming.sh | Adapter and quality trimming |
| 03 | 03_alignment.sh | Reference alignment and BAM sorting |
| 04 | 04_gatk_processing.sh | Read groups, duplicate marking and BQSR |
| 05 | 05_variant_calling.sh | GVCF generation and genotyping |
| 06 | 06_variant_filtering.sh | SNP/INDEL separation, filtering and merging |
| 07 | 07_annovar_annotation.sh | Functional annotation |

### Execute scripts

```bash
bash scripts/01_fastq_qc.sh
bash scripts/02_trimming.sh
bash scripts/03_alignment.sh
bash scripts/04_gatk_processing.sh
bash scripts/05_variant_calling.sh
bash scripts/06_variant_filtering.sh
bash scripts/07_annovar_annotation.sh
```

## 7. Expected Outputs

### Quality control
- FastQC HTML reports
- FastQC ZIP reports
- FASTQ statistics

### Trimming
- Paired trimmed FASTQ files
- Unpaired FASTQ files

### Alignment
- Coordinate-sorted BAM file
- BAM alignment statistics

### GATK processing
- Read-group BAM
- Duplicate-marked BAM
- Duplicate metrics
- BQSR recalibration table
- Recalibrated BAM

### Variant calling
- GVCF file
- Genotyped VCF file

### Variant filtering
- Raw SNP VCF
- Raw INDEL VCF
- Filtered SNP VCF
- Filtered INDEL VCF
- Combined filtered VCF

### Annotation
- ANNOVAR AVINPUT file
- Final annotated multianno CSV

## 8. Annotation Information

| Database | Information |
|---|---|
| RefGene | Gene and transcript information |
| ClinVar | Clinical significance |
| dbSNP | rs identifiers |
| dbNSFP | Functional prediction scores |
| gnomAD Genome | Population allele frequency |
| gnomAD Exome | Exome allele frequency |

## 9. Important Considerations

- Use paired-end FASTQ files from the same sequencing sample.
- Maintain consistent genome build information throughout the workflow.
- Reference genome indexes and annotation databases should be prepared once and reused.
- SNPs and INDELs are filtered separately.
- GATK MarkDuplicates marks duplicate reads rather than physically removing them.
- Hard-filtering thresholds should be evaluated according to sequencing quality and study requirements.
- Review missing annotation values and variant quality before downstream interpretation.
- This workflow produces annotated variants; it does not independently establish clinical pathogenicity.

## 10. Final Deliverable

The primary deliverable is:

`SAMPLE_NAME_annotated.hg38_multianno.csv`

This file contains annotated variants with gene-level information, clinical annotations, population frequencies and functional prediction scores.
