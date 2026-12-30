
#!/usr/bin/env bash

# ==========================================
# STEP 2: ADAPTER TRIMMING AND QUALITY FILTERING
# ==========================================

set -euo pipefail

# Load configuration
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/config.sh"

echo "Starting Trimmomatic for ${SAMPLE_NAME}"

# Check required software
require_command java

# Check input files
require_file "$R1"
require_file "$R2"
require_file "$ADAPTERS"

# Trimmomatic JAR path
TRIMMOMATIC_JAR="${TRIMMOMATIC_JAR:-}"

if [[ -z "$TRIMMOMATIC_JAR" ]]; then
    echo "ERROR: Please set TRIMMOMATIC_JAR to your Trimmomatic JAR path."
    exit 1
fi

require_file "$TRIMMOMATIC_JAR"

# Paired-end trimming
java -Xmx"$JAVA_HEAP" -jar "$TRIMMOMATIC_JAR" PE \
    -threads "$THREADS" \
    -phred33 \
    "$R1" "$R2" \
    "$TRIM_R1" "$UNPAIRED_R1" \
    "$TRIM_R2" "$UNPAIRED_R2" \
    "ILLUMINACLIP:${ADAPTERS}:2:30:10" \
    LEADING:3 \
    TRAILING:3 \
    SLIDINGWINDOW:4:20 \
    MINLEN:36

# Check trimmed paired FASTQ files
require_file "$TRIM_R1"
require_file "$TRIM_R2"

# Generate trimmed read statistics
seqkit stats -a "$TRIM_R1" "$TRIM_R2" \
    > "${TRIMMED_QC_DIR}/${SAMPLE_NAME}_trimmed_seqkit_stats.txt"

# Run FastQC on trimmed reads
require_command fastqc

fastqc \
    --threads "$THREADS" \
    --outdir "$TRIMMED_QC_DIR" \
    "$TRIM_R1" "$TRIM_R2"

echo "=========================================="
echo "Trimming Completed Successfully!"
echo "=========================================="
