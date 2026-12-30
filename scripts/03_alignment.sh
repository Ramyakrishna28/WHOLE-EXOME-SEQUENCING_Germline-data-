
#!/usr/bin/env bash

# ==========================================
# STEP 3: READ ALIGNMENT USING BWA-MEM
# ==========================================

set -euo pipefail

# Load configuration
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/config.sh"

echo "Starting alignment for ${SAMPLE_NAME}"

# Check required software
require_command bwa
require_command samtools

# Check reference genome and input reads
require_file "$REFERENCE"
require_file "$TRIM_R1"
require_file "$TRIM_R2"

# Check BWA reference index files
for EXT in amb ann bwt pac sa; do
    require_file "${REFERENCE}.${EXT}"
done

# Define output files
SAM="${ALIGN_DIR}/${SAMPLE_NAME}.sam"

SORTED_BAM="${ALIGN_DIR}/${SAMPLE_NAME}_aligned_sorted.bam"

# ------------------------------------------
# 1. Perform read alignment using BWA-MEM
# ------------------------------------------

echo "Performing BWA-MEM alignment..."

bwa mem \
    -t "$THREADS" \
    "$REFERENCE" \
    "$TRIM_R1" \
    "$TRIM_R2" \
    > "$SAM"

# ------------------------------------------
# 2. Convert SAM to BAM and sort
# ------------------------------------------

echo "Converting SAM to BAM and sorting..."

samtools view \
    -@ "$THREADS" \
    -bS "$SAM" \
    | samtools sort \
        -@ "$THREADS" \
        -o "$SORTED_BAM" -

# ------------------------------------------
# 3. Index sorted BAM file
# ------------------------------------------

echo "Indexing BAM file..."

samtools index -@ "$THREADS" "$SORTED_BAM"

# ------------------------------------------
# 4. Check alignment statistics
# ------------------------------------------

echo "Generating alignment statistics..."

samtools flagstat \
    -@ "$THREADS" \
    "$SORTED_BAM" \
    > "${ALIGN_DIR}/${SAMPLE_NAME}_alignment_flagstat.txt"

# ------------------------------------------
# 5. Remove intermediate SAM file
# ------------------------------------------

rm -f "$SAM"

echo "=========================================="
echo "Read Alignment Completed Successfully!"
echo "=========================================="

echo "Output BAM: $SORTED_BAM"
