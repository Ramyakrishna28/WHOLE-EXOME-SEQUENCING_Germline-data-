
#!/usr/bin/env bash

# ==========================================
# WES PIPELINE - CONFIGURATION FILE
# ==========================================

set -euo pipefail

# Sample information
: "${SAMPLE_NAME:?Please set SAMPLE_NAME before running}"

# Project directory
PROJECT_DIR="${PROJECT_DIR:-/mnt/f/WES_Project}"

# Input and output directories
RAW_DIR="${PROJECT_DIR}/raw_fastq"
FASTQC_DIR="${PROJECT_DIR}/fastqc_result"
TRIM_DIR="${PROJECT_DIR}/trimmed_results"
TRIMMED_QC_DIR="${PROJECT_DIR}/trimmed_fastqc"
ALIGN_DIR="${PROJECT_DIR}/alignment"
VARIANT_DIR="${PROJECT_DIR}/variants"
ANNOTATION_DIR="${PROJECT_DIR}/annotation"

# Input FASTQ files
R1="${RAW_DIR}/${SAMPLE_NAME}_R1.fastq.gz"
R2="${RAW_DIR}/${SAMPLE_NAME}_R2.fastq.gz"

# Trimmed FASTQ files
TRIM_R1="${TRIM_DIR}/${SAMPLE_NAME}_R1_paired.fastq.gz"
TRIM_R2="${TRIM_DIR}/${SAMPLE_NAME}_R2_paired.fastq.gz"

UNPAIRED_R1="${TRIM_DIR}/${SAMPLE_NAME}_R1_unpaired.fastq.gz"
UNPAIRED_R2="${TRIM_DIR}/${SAMPLE_NAME}_R2_unpaired.fastq.gz"

# Reference genome
REFERENCE="$HOME/reference/Homo_sapiens.GRCh38.dna.primary_assembly.fa"

# GATK configuration
GATK="$HOME/gatk-4.5.0.0/gatk-package-4.5.0.0-local.jar"

# ANNOVAR configuration
ANNOVAR="$HOME/annovar"
HUMANDB="${ANNOVAR}/humandb"

# Trimmomatic adapter file
ADAPTERS="$HOME/trimmomatic_adapters/TruSeq3-PE.fa"

# Known sites for BQSR
MILLS="$HOME/reference/Mills_GRCh38_primary.vcf.gz"
DBSNP="$HOME/reference/dbsnp138_GRCh38_standard.vcf.gz"

# Processing parameters
THREADS=8
JAVA_HEAP=8g

# ANNOVAR databases
ANNOVAR_PROTOCOL="refGeneWithVer,clinvar_20260829,avsnp151,dbnsfp54a,gnomad41_genome,gnomad41_exome"

ANNOVAR_OPERATION="g,f,f,f,f,f"

# Create output directories
mkdir -p "$FASTQC_DIR" \
         "$TRIM_DIR" \
         "$TRIMMED_QC_DIR" \
         "$ALIGN_DIR" \
         "$VARIANT_DIR" \
         "$ANNOTATION_DIR"

# Check whether a file exists
require_file() {
    if [[ ! -s "$1" ]]; then
        echo "ERROR: File missing or empty: $1" >&2
        exit 1
    fi
}

# Check whether a software command is available
require_command() {
    if ! command -v "$1" >/dev/null 2>&1; then
        echo "ERROR: Command not found: $1" >&2
        exit 1
    fi
}
