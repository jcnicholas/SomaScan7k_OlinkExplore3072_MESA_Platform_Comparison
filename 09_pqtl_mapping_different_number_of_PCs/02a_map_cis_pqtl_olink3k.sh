#!/bin/bash
#SBATCH --array=1-100
#SBATCH --job-name run_tensorQTL_olink_cis_nominal
#SBATCH -p l40-gpu
#SBATCH --qos gpu_access
#SBATCH --gres=gpu:1
#SBATCH -N 1
#SBATCH -t 80:00:00
#SBATCH --mem=70g
#SBATCH --mail-type=END,FAIL
#SBATCH --output=log/run_tensorQTL_olink_cis_nominal_%A_%a.log
#SBATCH --error=log/run_tensorQTL_olink_cis_nominal_%A_%a.err

#### SET INPUT FILES ####


# Set input genotype bed file -- exclude .bed suffix
genotypes="/users/j/n/jnichol/mesa_bed_files/bed/topmed.freeze.10b.allchr.n7872.MESA.pass"

# Set the output directory for cis QTL results 
output_dir="/work/users/j/n/jnichol/mesa_proteomics_test_impact_of_PCs_on_pQTL_discovery/olink3k"

# Set the output prefix for cis QTL results files
output_prefix="mesa.olink3k"

# Set the covariates file name -- prepared in script 03. tensorQTL will adjust for all covariates in this file
covariate_file="/users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/tensorqtl_pipeline_dec2024_1889/traits_and_covariates/mesa_olink3k_exam1_tensorqtl_covariates_for_trans_tensorqtl_100ProtPCs.txt"

# Set the phenotype bed file name -- prepared in script 05
phenotype_file="/users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/tensorqtl_pipeline_dec2024_1889/traits_and_covariates/mesa_olink3k_phenotype_file.bed"

# Set the phenotypes names
phenotypes="/users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/tensorqtl_pipeline_dec2024_1889/traits_and_covariates/mesa_olink3k_overlapping_phenotypes_list.txt"

# Define base covariates
base_covs="age1c site_3 site_4 site_5 site_6 site_7 site_8 sex TOPMED_PC1 TOPMED_PC2 TOPMED_PC3 TOPMED_PC4 TOPMED_PC5 TOPMED_PC6 TOPMED_PC7 TOPMED_PC8 TOPMED_PC9 TOPMED_PC10"

# Add Prot_PC1 to Prot_PC${SLURM_ARRAY_TASK_ID}
prot_covs=$(seq -f "Prot_PC%.0f" 1 ${SLURM_ARRAY_TASK_ID} | paste -sd " " -)

# Combine all covariates
all_covs="${base_covs} ${prot_covs}"


#### ~~~ MAP CIS-PQTL ~~~ ####

# Load Anaconda module
module load anaconda/2021.11.ood

# Define unique subdirectory for this array task
covar_tag="ProtPC${SLURM_ARRAY_TASK_ID}"
cis_pqtl_output_dir="${output_dir}/${covar_tag}"

# Make the directory
mkdir -p "${cis_pqtl_output_dir}"

# Define full output prefix path
cis_output="${cis_pqtl_output_dir}/${output_prefix}_${covar_tag}_"


python /proj/raffieldlab/users/jnichol/proteomics/tensorQTL/run_tensorQTL/run_tensorqtl_cis_nominal_by_phenotype.py \
  --genotypes "${genotypes}" \
  --pfile "${phenotype_file}" \
  --cfile "${covariate_file}" \
  --phenotypes "${phenotypes}" \
  --covariates ${all_covs} \
  --out "${cis_output}"
