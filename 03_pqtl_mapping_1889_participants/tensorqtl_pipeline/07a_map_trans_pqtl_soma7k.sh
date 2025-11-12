#!/bin/bash

#SBATCH --job-name run_tensorQTL_trans_soma
#SBATCH -p l40-gpu
#SBATCH --qos gpu_access
#SBATCH --gres=gpu:1
#SBATCH -N 1
#SBATCH -t 200:00:00
#SBATCH --mem=200g
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=jnicholas@unc.edu
#SBATCH --output=log/run_tensor_soma7k_trans_%j.log
#SBATCH --error=log/run_tensor_soma7k_trans_%j.err

module load anaconda/2021.11.ood

python /proj/raffieldlab/users/jnichol/proteomics/tensorQTL/run_tensorQTL/run_tensorQTL_trans_by_phenotype_mem_efficient.py --genotypes /proj/raffieldlab/users/mgillman/data/MESA/wgs/bed/topmed.freeze.10b.allchr.n7872.MESA.pass \
  --pfile /proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/traits_and_covariates/mesa_soma7k_phenotype_file.bed \
  --cfile  /proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/traits_and_covariates/mesa_soma7k_exam1_tensorqtl_covariates_for_trans_tensorqtl.txt \
  --phenotypes /proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/traits_and_covariates/mesa_soma7k_overlapping_phenotypes_list.txt \
  --covariates age1c sex TOPMED_PC1 TOPMED_PC2 TOPMED_PC3 TOPMED_PC4 TOPMED_PC5 TOPMED_PC6 TOPMED_PC7 TOPMED_PC8 TOPMED_PC9 TOPMED_PC10 Prot_PC1 Prot_PC2 Prot_PC3 Prot_PC4 Prot_PC5 Prot_PC6 Prot_PC7 Prot_PC8 Prot_PC9 Prot_PC10 site_3 site_4 site_5 site_6 site_7 site_8 \
  --pval 1e-8 \
  --maf_threshold 0.01 \
  --out /proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/soma7k/trans/per_trait_results/mesa_soma7k_tensorQTL_trans_p_1e-8_MAF_0.01_