#!/bin/bash

#SBATCH --job-name run_tensorQTL_cis_susie_olink_PAV_adj
#SBATCH -p l40-gpu
#SBATCH --qos gpu_access
#SBATCH --gres=gpu:1
#SBATCH -N 1
#SBATCH -t 20:00:00
#SBATCH --mem=60g
#SBATCH --mail-type=END,FAIL
#SBATCH --output=log/run_tensor_susie_olink3k_%a.log
#SBATCH --error=log/run_tensor_susie_olink3k_%a.err

#### ~~~ SPECIFY INPUTS ~~~ ####

# Set the genotype file name -- exclude .bed suffix
genotypes="/users/j/n/jnichol/mesa_bed_files/bed/topmed.freeze.10b.allchr.n7872.MESA.pass"

# Set the input directory of traits and covariates
input_dir="/users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/tensorqtl_pipeline_dec2024_1889/pQTL_adjustment/adj_for_platform_discordant_PAV_fixed_OCT2025/traits_and_covariates_files"

# Set the main output directory for result files
output_dir="/users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/tensorqtl_pipeline_dec2024_1889/pQTL_adjustment/adj_for_platform_discordant_PAV_fixed_OCT2025/olink3k"

txt_output_dir="${output_dir}/cis_nominal/cis_nominal_txt"

# Set the output file prefix
output_prefix="mesa.olink3k"

pvalue_threshold="5e-8"
maf_threshold="0.01"

PAV_key="${input_dir}/mesa_olink_PAV_adjustment_trait_PAV_key.txt"

# Extract the specific row corresponding to SLURM_ARRAY_TASK_ID, skipping the header
row=$(sed -n "$((SLURM_ARRAY_TASK_ID + 1))p" $PAV_key)

# Extract fields from the row
phenotype=$(echo $row | awk '{print $1}')
VariantID=$(echo $row | awk '{print $2}')

# Set the phenotype bed and covariate files for the current job
phenotypes="${input_dir}/mesa_olink_phenotype_bed_file_${phenotype}.bed"
covariates="${input_dir}/mesa_olink_covariates_adjusting_for_X${VariantID}.txt"

# Build the search string
search_string="${output_prefix}_${phenotype}_${VariantID}.cis_qtl_pairs."

# Find matching files containing the search string
matching_files=$(find "${txt_output_dir}" -type f -name "*${search_string}*" 2>/dev/null)

# Verify matching files exist
if [ -z "$matching_files" ]; then
    echo "Error: No matching files found for search string: ${search_string}"
    exit 1
fi

# Print debugging information
echo "Processing phenotype: $phenotype"
echo "Processing VariantID: $VariantID"
echo "Matching files: $matching_files"

# Load Anaconda module
module load anaconda
conda activate tensorqtl_env

#### ~~~ FINE-MAPPING ~~~ ####

#### Run cis susie ####

mode="cis_susie"

cis_susie_output_dir="${output_dir}/cis_nominal_credible_sets/parquet_files"

# Create output directory for cis-susie parquet files if it doesn't exist
mkdir -p "${cis_susie_output_dir}"

cis_susie_output="${cis_susie_output_dir}/${output_prefix}_${phenotype}_${VariantID}"

# Run the Python command to run cis_susie in tensorQTL
python3 -m tensorqtl --seed 2021 --mode "${mode}" --cis_output ${matching_files} --maf_threshold "${maf_threshold}" --covariates "${covariates}" "${genotypes}" "${phenotypes}" "${cis_susie_output}"
