
#!/usr/bin/env bash

# ==========================================
# STEP 4: GATK BAM PROCESSING AND BQSR
# ==========================================

set -euo pipefail

# Load configuration
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/config.sh"

echo "Starting GATK processing for ${SAMPLE_NAME}"

# Check required software and files
require_command java
require_command samtools
require_file "$GATK"
require_file "$REFERENCE"
require_file "$MILLS"
require_file "$DBSNP"

# Input BAM file
INPUT_BAM="${ALIGN_DIR}/${SAMPLE_NAME}_aligned_sorted.bam"
require_file "$INPUT_BAM"

# Output files
RG_BAM="${ALIGN_DIR}/${SAMPLE_NAME}_RG.bam"
DEDUP_BAM="${ALIGN_DIR}/${SAMPLE_NAME}_dedup.bam"
BQSR_TABLE="${ALIGN_DIR}/${SAMPLE_NAME}_recal_data.table"
BQSR_BAM="${ALIGN_DIR}/${SAMPLE_NAME}_BQSR.bam"

# ------------------------------------------
# 1. Add or Replace Read Groups
# ------------------------------------------

echo "Adding read groups..."

java -Xmx"$JAVA_HEAP" -jar "$GATK" AddOrReplaceReadGroups \
    -I "$INPUT_BAM" \
    -O "$RG_BAM" \
    -RGID "$SAMPLE_NAME" \
    -RGLB "${SAMPLE_NAME}_lib" \
    -RGPL ILLUMINA \
    -RGPU "${SAMPLE_NAME}_unit" \
    -RGSM "$SAMPLE_NAME" \
    --CREATE_INDEX true

# ------------------------------------------
# 2. Mark PCR and Optical Duplicates
# ------------------------------------------

echo "Marking duplicate reads..."

java -Xmx"$JAVA_HEAP" -jar "$GATK" MarkDuplicates \
    -I "$RG_BAM" \
    -O "$DEDUP_BAM" \
    -M "${ALIGN_DIR}/${SAMPLE_NAME}_duplicate_metrics.txt" \
    --CREATE_INDEX true

# ------------------------------------------
# 3. Base Quality Score Recalibration
# ------------------------------------------

echo "Running BaseRecalibrator..."

java -Xmx"$JAVA_HEAP" -jar "$GATK" BaseRecalibrator \
    -R "$REFERENCE" \
    -I "$DEDUP_BAM" \
    --known-sites "$MILLS" \
    --known-sites "$DBSNP" \
    -O "$BQSR_TABLE"

# ------------------------------------------
# 4. Apply Base Quality Score Recalibration
# ------------------------------------------

echo "Applying BQSR..."

java -Xmx"$JAVA_HEAP" -jar "$GATK" ApplyBQSR \
    -R "$REFERENCE" \
    -I "$DEDUP_BAM" \
    --bqsr-recal-file "$BQSR_TABLE" \
    -O "$BQSR_BAM" \
    --create-output-bam-index true

# ------------------------------------------
# 5. Generate BAM statistics
# ------------------------------------------

samtools flagstat \
    -@ "$THREADS" \
    "$BQSR_BAM" \
    > "${ALIGN_DIR}/${SAMPLE_NAME}_BQSR_flagstat.txt"

echo "=========================================="
echo "GATK Processing and BQSR Completed!"
echo "=========================================="

echo "Final BAM: $BQSR_BAM"
