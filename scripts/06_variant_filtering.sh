
#!/usr/bin/env bash

# ==========================================
# STEP 6: SNP AND INDEL VARIANT FILTERING
# ==========================================

set -euo pipefail

# Load configuration
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/config.sh"

echo "Starting variant filtering for ${SAMPLE_NAME}"

# Check required software
require_command java
require_command bcftools

require_file "$GATK"

# Input genotyped VCF
INPUT_VCF="${VARIANT_DIR}/${SAMPLE_NAME}_genotyped.vcf.gz"
require_file "$INPUT_VCF"

# ------------------------------------------
# 1. Extract SNPs
# ------------------------------------------

echo "Extracting SNP variants..."

SNP_VCF="${VARIANT_DIR}/${SAMPLE_NAME}_raw_snps.vcf.gz"

java -Xmx"$JAVA_HEAP" -jar "$GATK" SelectVariants \
    -R "$REFERENCE" \
    -V "$INPUT_VCF" \
    --select-type-to-include SNP \
    -O "$SNP_VCF"

# ------------------------------------------
# 2. Extract INDELs
# ------------------------------------------

echo "Extracting INDEL variants..."

INDEL_VCF="${VARIANT_DIR}/${SAMPLE_NAME}_raw_indels.vcf.gz"

java -Xmx"$JAVA_HEAP" -jar "$GATK" SelectVariants \
    -R "$REFERENCE" \
    -V "$INPUT_VCF" \
    --select-type-to-include INDEL \
    -O "$INDEL_VCF"

# ------------------------------------------
# 3. Filter SNPs
# ------------------------------------------

echo "Applying SNP quality filters..."

SNP_FILTERED="${VARIANT_DIR}/${SAMPLE_NAME}_filtered_snps.vcf.gz"

java -Xmx"$JAVA_HEAP" -jar "$GATK" VariantFiltration \
    -R "$REFERENCE" \
    -V "$SNP_VCF" \
    --filter-name "SNP_QD" \
    --filter-expression "QD < 2.0" \
    --filter-name "SNP_FS" \
    --filter-expression "FS > 60.0" \
    --filter-name "SNP_MQ" \
    --filter-expression "MQ < 40.0" \
    --filter-name "SNP_SOR" \
    --filter-expression "SOR > 4.0" \
    --filter-name "SNP_MQRankSum" \
    --filter-expression "MQRankSum < -12.5" \
    --filter-name "SNP_ReadPosRankSum" \
    --filter-expression "ReadPosRankSum < -8.0" \
    -O "$SNP_FILTERED"

# ------------------------------------------
# 4. Filter INDELs
# ------------------------------------------

echo "Applying INDEL quality filters..."

INDEL_FILTERED="${VARIANT_DIR}/${SAMPLE_NAME}_filtered_indels.vcf.gz"

java -Xmx"$JAVA_HEAP" -jar "$GATK" VariantFiltration \
    -R "$REFERENCE" \
    -V "$INDEL_VCF" \
    --filter-name "INDEL_QD" \
    --filter-expression "QD < 2.0" \
    --filter-name "INDEL_FS" \
    --filter-expression "FS > 200.0" \
    --filter-name "INDEL_SOR" \
    --filter-expression "SOR > 10.0" \
    -O "$INDEL_FILTERED"

# ------------------------------------------
# 5. Combine SNP and INDEL VCF files
# ------------------------------------------

echo "Combining filtered SNPs and INDELs..."

COMBINED_VCF="${VARIANT_DIR}/${SAMPLE_NAME}_filtered_combined.vcf.gz"

bcftools concat \
    -a \
    "$SNP_FILTERED" \
    "$INDEL_FILTERED" \
    -Oz \
    -o "${VARIANT_DIR}/${SAMPLE_NAME}_combined_unsorted.vcf.gz"

# Sort combined VCF
bcftools sort \
    "${VARIANT_DIR}/${SAMPLE_NAME}_combined_unsorted.vcf.gz" \
    -Oz \
    -o "$COMBINED_VCF"

# Index final VCF
bcftools index -t "$COMBINED_VCF"

# ------------------------------------------
# 6. Generate VCF statistics
# ------------------------------------------

bcftools stats "$COMBINED_VCF" \
    > "${VARIANT_DIR}/${SAMPLE_NAME}_variant_statistics.txt"

echo "=========================================="
echo "Variant Filtering Completed!"
echo "=========================================="

echo "Combined filtered VCF: $COMBINED_VCF"
