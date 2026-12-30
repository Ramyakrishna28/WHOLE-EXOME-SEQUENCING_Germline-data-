
#!/usr/bin/env bash

# ==========================================
# STEP 5: GATK VARIANT CALLING
# ==========================================

set -euo pipefail

# Load configuration
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/config.sh"

echo "Starting variant calling for ${SAMPLE_NAME}"

# Check required software and files
require_file "$GATK"
require_file "$REFERENCE"

# Input BQSR BAM
BQSR_BAM="${ALIGN_DIR}/${SAMPLE_NAME}_BQSR.bam"
require_file "$BQSR_BAM"

# Output files
GVCF="${VARIANT_DIR}/${SAMPLE_NAME}.g.vcf.gz"
FINAL_VCF="${VARIANT_DIR}/${SAMPLE_NAME}_genotyped.vcf.gz"

# ------------------------------------------
# 1. Variant Calling using HaplotypeCaller
# ------------------------------------------

echo "Running GATK HaplotypeCaller..."

java -Xmx"$JAVA_HEAP" -jar "$GATK" HaplotypeCaller \
    -R "$REFERENCE" \
    -I "$BQSR_BAM" \
    -O "$GVCF" \
    -ERC GVCF

# ------------------------------------------
# 2. Genotype GVCF
# ------------------------------------------

echo "Running GATK GenotypeGVCFs..."

java -Xmx"$JAVA_HEAP" -jar "$GATK" GenotypeGVCFs \
    -R "$REFERENCE" \
    -V "$GVCF" \
    -O "$FINAL_VCF"

echo "=========================================="
echo "Variant Calling Completed Successfully!"
echo "=========================================="

echo "GVCF: $GVCF"
echo "Genotyped VCF: $FINAL_VCF"
