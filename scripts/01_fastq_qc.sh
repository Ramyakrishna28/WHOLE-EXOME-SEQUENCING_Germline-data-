
#!/usr/bin/env bash

# ==========================================
# STEP 1: RAW FASTQ QUALITY CONTROL
# ==========================================

set -euo pipefail

# Load configuration
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/config.sh"

echo "Starting FASTQ Quality Control for ${SAMPLE_NAME}"

# Check required software
require_command fastqc
require_command seqkit

# Check input FASTQ files
require_file "$R1"
require_file "$R2"

# Check gzip integrity
echo "Checking FASTQ gzip integrity..."

gzip -t "$R1"
gzip -t "$R2"

# Basic FASTQ format check
echo "Checking FASTQ record line counts..."

for FASTQ in "$R1" "$R2"; do

    LINE_COUNT=$(zcat "$FASTQ" | wc -l)

    if (( LINE_COUNT % 4 != 0 )); then
        echo "ERROR: Invalid FASTQ line count in $FASTQ"
        exit 1
    fi

done

# Generate read statistics
echo "Generating SeqKit statistics..."

seqkit stats -a "$R1" "$R2" \
    > "${FASTQC_DIR}/${SAMPLE_NAME}_raw_seqkit_stats.txt"

# Run FastQC
echo "Running FastQC..."

fastqc \
    --threads "$THREADS" \
    --outdir "$FASTQC_DIR" \
    "$R1" "$R2"

echo "=========================================="
echo "FASTQ Quality Control Completed!"
echo "=========================================="
