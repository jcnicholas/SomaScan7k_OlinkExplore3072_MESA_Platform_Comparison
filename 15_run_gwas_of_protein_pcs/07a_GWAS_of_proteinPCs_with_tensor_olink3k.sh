#!/bin/bash

#SBATCH --job-name run_tensorQTL_for_PCs_olink
#SBATCH -p l40-gpu
#SBATCH --qos gpu_access
#SBATCH --gres=gpu:1
#SBATCH -N 1
#SBATCH -t 200:00:00
#SBATCH --mem=200g
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=jnicholas@unc.edu
#SBATCH --output=log/run_tensorQTL_for_PCs_olink_%j.log
#SBATCH --error=log/run_tensorQTL_for_PCs_olink_%j.err

module load anaconda
conda activate tensorqtl_env

python /proj/raffieldlab/users/jnichol/proteomics/tensorQTL/run_tensorQTL/run_tensorQTL_mem_efficient_trans_no_cis_filtering.py --genotypes /users/j/n/jnichol/mesa_bed_files/bed/topmed.freeze.10b.allchr.n7872.MESA.pass \
  --pfile /users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/tensorqtl_pipeline_dec2024_1889/traits_and_covariates/mesa_olink3k_prot_PC_GWAS_phenotype_file.bed \
  --cfile  /users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/tensorqtl_pipeline_dec2024_1889/traits_and_covariates/mesa_soma7k_exam1_tensorqtl_covariates_for_trans_tensorqtl.txt \
  --covariates age1c sex TOPMED_PC1 TOPMED_PC2 TOPMED_PC3 TOPMED_PC4 TOPMED_PC5 TOPMED_PC6 TOPMED_PC7 TOPMED_PC8 TOPMED_PC9 TOPMED_PC10 site_3 site_4 site_5 site_6 site_7 site_8 \
  --phenotypes /users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/tensorqtl_pipeline_dec2024_1889/traits_and_covariates/mesa_olink3k_prot_PC_GWAS_phenotypes.txt \
  --pval 1e-8 \
  --maf_threshold 0.01 \
  --out /users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/protein_PC_gwas_results/soma7k/mesa_olink3k_protein_PC_tensorQTL_p_1e-8_MAF_0.01_