#!/bin/bash
#SBATCH --job-name=run_tensorQTL_olink_cis_nominal_PAV_adj
#SBATCH -p l40-gpu
#SBATCH --qos=gpu_access
#SBATCH --gres=gpu:1
#SBATCH -N 1
#SBATCH -t 20:00:00
#SBATCH --mem=200g
#SBATCH --mail-type=END,FAIL
#SBATCH --output=log/run_tensorQTL_olink_cis_nominal_PAV_adj_%A_%a.log
#SBATCH --error=log/run_tensorQTL_olink_cis_nominal_PAV_adj_%A_%a.err

#### SET INPUT FILES ####
genotypes="/users/j/n/jnichol/mesa_bed_files/bed/topmed.freeze.10b.allchr.n7872.MESA.pass"
input_dir="/users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/tensorqtl_pipeline_dec2024_1889/pQTL_adjustment/adj_for_platform_discordant_PAV_fixed_OCT2025/traits_and_covariates_files"
output_dir="/users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/tensorqtl_pipeline_dec2024_1889/pQTL_adjustment/adj_for_platform_discordant_PAV_fixed_OCT2025/olink3k"
output_prefix="mesa.olink3k"
PAV_key="${input_dir}/mesa_olink_PAV_adjustment_trait_PAV_key.txt"
mode="cis_nominal"

cis_pqtl_output_dir="${output_dir}/cis_nominal"

# Create output directory for cis-pQTL files if it doesn't exist
mkdir -p "${cis_pqtl_output_dir}"

# Extract the specific row corresponding to SLURM_ARRAY_TASK_ID, skipping the header
row=$(sed -n "$((SLURM_ARRAY_TASK_ID + 1))p" $PAV_key)

# Extract fields from the row
phenotype=$(echo $row | awk '{print $1}')
VariantID=$(echo $row | awk '{print $2}')

# Set the phenotype bed and covariate files for the current job
phenotypes="${input_dir}/mesa_olink_phenotype_bed_file_${phenotype}.bed"
covariates="${input_dir}/mesa_olink_covariates_adjusting_for_X${VariantID}.txt"

# Print information for debugging
echo "Processing phenotype: $phenotype"
echo "Processing VariantID: $VariantID"
echo "Phenotype file: $phenotypes"
echo "Covariates file: $covariates"

# Run tensorQTL for cis-nominal QTL mapping
# Load Anaconda module
module load anaconda
conda activate tensorqtl_env

cis_output=${cis_pqtl_output_dir}/${output_prefix}_${phenotype}_${VariantID}

python3 -m tensorqtl "${genotypes}" "${phenotypes}" "${cis_output}" \
    --covariates "${covariates}" --mode "${mode}"

