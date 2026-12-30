
#!/usr/bin/env bash

##Check the downloaded ANNOVAR file
ls -lh /mnt/c/Users/admin/Downloads/annovar

##Download the gene annotation database (no need to download everytime)
cd ~/annovar

perl annotate_variation.pl \
-buildver hg38 \
-downdb -webfrom annovar \
refGeneWithVer humandb/

##Download RefSeq gene annotation 
cd ~/annovar

perl annotate_variation.pl \
-buildver hg38 \
-downdb -webfrom annovar \
refGeneWithVer humandb/


##Download ClinVar 

cd ~/annovar

perl annotate_variation.pl \
-buildver hg38 \
-downdb -webfrom annovar \
clinvar_20260829 humandb/


##Download gnomAD v4.1 Exome 
cd ~/annovar

perl annotate_variation.pl \
-buildver hg38 \
-downdb -webfrom annovar \
gnomad41_exome humandb/

##GNOMAD EXOME 

cd ~/annovar

perl annotate_variation.pl \
-buildver hg38 \
-downdb -webfrom annovar \
gnomad41_exome humandb/


##GNOMAD GENOME 

perl annotate_variation.pl \
-buildver hg38 \
-downdb -webfrom annovar \
gnomad41_genome humandb/

##FUNCTIONAL PREDICTION DATABASE 

perl annotate_variation.pl \
-buildver hg38 \
-downdb -webfrom annovar \
dbnsfp54a humandb/

###Verify all downloaded databases 

cd ~/annovar

echo "===== ANNOVAR DATABASE VERIFICATION ====="

for db in \
hg38_refGeneWithVer \
hg38_clinvar_20260829 \
hg38_gnomad41_exome \
hg38_gnomad41_genome \
hg38_avsnp151 \
hg38_dbnsfp54a
do
    echo ""
    echo "Checking: $db"
    ls -lh humandb/${db}* 2>/dev/null || echo "MISSING"
done

# ==========================================
# STEP 7: FUNCTIONAL VARIANT ANNOTATION
# USING ANNOVAR
# ==========================================

set -euo pipefail

# Load configuration
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/config.sh"

echo "Starting ANNOVAR annotation for ${SAMPLE_NAME}"

# Check required software and files
require_command perl

require_file "$REFERENCE"
require_file "${ANNOVAR}/convert2annovar.pl"
require_file "${ANNOVAR}/table_annovar.pl"

# Input filtered VCF
INPUT_VCF="${VARIANT_DIR}/${SAMPLE_NAME}_filtered_combined.vcf.gz"
require_file "$INPUT_VCF"

# Output directory
mkdir -p "$ANNOTATION_DIR"

# ------------------------------------------
# 1. Convert VCF to ANNOVAR input format
# ------------------------------------------

echo "Converting VCF to ANNOVAR input format..."

ANNOVAR_INPUT="${ANNOTATION_DIR}/${SAMPLE_NAME}.avinput"

perl "${ANNOVAR}/convert2annovar.pl" \
    -format vcf4 \
    -includeinfo \
    "$INPUT_VCF" \
    -outfile "$ANNOVAR_INPUT"

require_file "$ANNOVAR_INPUT"

# ------------------------------------------
# 2. Functional annotation using ANNOVAR
# ------------------------------------------

echo "Running ANNOVAR functional annotation..."

perl "${ANNOVAR}/table_annovar.pl" \
    "$ANNOVAR_INPUT" \
    "$HUMANDB" \
    -buildver hg38 \
    -out "${ANNOTATION_DIR}/${SAMPLE_NAME}_annotated" \
    -remove \
    -protocol "$ANNOVAR_PROTOCOL" \
    -operation "$ANNOVAR_OPERATION" \
    -nastring . \
    -csvout \
    -otherinfo \
    -polish \
    -thread "$THREADS"

# ------------------------------------------
# 3. Check final annotation file
# ------------------------------------------

FINAL_CSV="${ANNOTATION_DIR}/${SAMPLE_NAME}_annotated.hg38_multianno.csv"

require_file "$FINAL_CSV"

echo "=========================================="
echo "ANNOVAR Annotation Completed!"
echo "=========================================="

echo "Final annotated CSV: $FINAL_CSV"
