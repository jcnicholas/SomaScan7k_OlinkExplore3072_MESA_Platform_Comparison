#!/bin/bash
#SBATCH --job-name run_tensorQTL_soma_cis_nominal_APOL1_adj
#SBATCH -p l40-gpu
#SBATCH --qos gpu_access
#SBATCH --gres=gpu:1
#SBATCH -N 1
#SBATCH -t 80:00:00
#SBATCH --mem=70g
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=jnicholas@unc.edu
#SBATCH --output=log/run_tensorQTL_soma_cis_nominal_%A_%a.log
#SBATCH --error=log/run_tensorQTL_soma_cis_nominal_%A_%a.err

#### SET INPUT FILES ####

# Set input genotype bed file -- exclude .bed suffix
genotypes="/proj/raffieldlab/users/mgillman/data/MESA/wgs/bed/topmed.freeze.10b.allchr.n7872.MESA.pass"

# Set the output directory for cis QTL results 
output_dir="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/sensitivity_analyses/adjust_for_apol1_g1_g2/cis_pqtl/soma7k"

# Set the output prefix for cis QTL results files
output_prefix="mesa.soma7k"

# Set the covariates file name -- prepared in script 03. tensorQTL will adjust for all covariates in this file
covariates="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/sensitivity_analyses/adjust_for_apol1_g1_g2/input_files/mesa_soma7k_exam1_covariates_for_cis_tensorqtl_APOL1_snps.txt"

# Set the phenotype bed file name -- prepared in script 05
phenotypes="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/sensitivity_analyses/adjust_for_apol1_g1_g2/input_files/mesa_soma_exam1_APOL1_phenotypes.bed"


#### ~~~ MAP CIS-PQTL ~~~ ####

#### 1. RUN CIS-PQTL MAPPING WITH CIS-NOMINAL MODE ####

# Load Anaconda module
module load anaconda/2021.11.ood

cis_pqtl_output_dir="${output_dir}/cis_nominal"

# Create output directory for cis-pQTL files if it doesn't exist
mkdir -p "${cis_pqtl_output_dir}"

cis_output="${cis_pqtl_output_dir}/${output_prefix}"

# Set the tensorqtl cis mapping mode as cis_nominal
mode="cis_nominal"

# Run the Python command
python3 -m tensorqtl "${genotypes}" "${phenotypes}" "${cis_output}" \
    --covariates "${covariates}" --mode "${mode}"

#### 2. CONVERT CIS-PQTL PARQUET FILES TO TXT FILES ####

# Output directory for TXT files
txt_output_dir="${cis_pqtl_output_dir}/cis_nominal_txt"

# Create output directory if it doesn't exist
mkdir -p "${txt_output_dir}"

# Loop over files from chr1 to chr22 and X
for chr_num in {1..22} X; do
    # Generate the input and output file paths
    input_file="${cis_output}.cis_qtl_pairs.${chr_num}.parquet"
    output_file="${txt_output_dir}/${output_prefix}.chr${chr_num}.cis.nominal.txt"

    # Run the Python script for each file
    python3 process_parquet_files.py "${input_file}" "${output_file}"
done

#### 3. CONCATENATE CIS-PQTL TXT FILES ####

# Get the first file in natural order
first_file=$(ls -1v "${txt_output_dir}"/"${output_prefix}".chr*.cis.nominal.txt | head -n 1)

# Concatenate the first file to ${output_prefix}.cis.nominal.txt
cat "${first_file}" > "${txt_output_dir}"/"${output_prefix}".allchr.cis.nominal.unmodified.pvalues.txt

# Append the content of other files (excluding the header) to ${output_prefix}.cis.nominal.txt
awk 'FNR > 1' "${txt_output_dir}"/"${output_prefix}".chr*.cis.nominal.txt >> "${txt_output_dir}"/"${output_prefix}".allchr.cis.nominal.unmodified.pvalues.txt

echo "Concatenation complete. Output: ${output_prefix}.allchr.cis.nominal.txt"

#### 4. CHANGE ALL PVAL_NOMINAL=0 VALUES TO 1E-300  ####

# Replace all 0 values in column 7 with 1e-300 in the concatenated file
awk -v OFS="\t" '{$7 = ($7 == 0 ? 1e-300 : $7)}1' "${txt_output_dir}"/"${output_prefix}".allchr.cis.nominal.unmodified.pvalues.txt > "${txt_output_dir}"/"${output_prefix}".allchr.cis.nominal.txt

echo "Modification of nominal values complete. Output: ${output_prefix}.allchr.cis.nominal.txt"
