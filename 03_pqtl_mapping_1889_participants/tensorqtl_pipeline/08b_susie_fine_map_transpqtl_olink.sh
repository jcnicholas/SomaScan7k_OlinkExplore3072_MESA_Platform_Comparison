#!/bin/bash
#SBATCH --job-name trans_fine_mapping_olink
#SBATCH -p l40-gpu
#SBATCH --qos gpu_access
#SBATCH --gres=gpu:1
#SBATCH -N 1
#SBATCH -t 80:00:00
#SBATCH --mem=200g
#SBATCH --mail-type=START,END,FAIL
#SBATCH --mail-user=jnicholas@unc.edu
#SBATCH --output=log/run_tensor_trans_fine_mapping_olink_%j.log
#SBATCH --error=log/run_tensor_trans_fine_mapping_olink_%j.err

module load anaconda/2021.11.ood

# Execute Python script with input arguments
python /proj/raffieldlab/users/jnichol/proteomics/tensorQTL/run_tensorQTL/run_trans_susie.py \
    --genotypes /proj/raffieldlab/users/mgillman/data/MESA/wgs/bed/topmed.freeze.10b.allchr.n7872.MESA.pass \
    --pfile /proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/traits_and_covariates/mesa_olink3k_phenotype_file.bed \
    --covariates age1c sex TOPMED_PC1 TOPMED_PC2 TOPMED_PC3 TOPMED_PC4 TOPMED_PC5 TOPMED_PC6 TOPMED_PC7 TOPMED_PC8 TOPMED_PC9 TOPMED_PC10 Prot_PC1 Prot_PC2 Prot_PC3 Prot_PC4 Prot_PC5 Prot_PC6 Prot_PC7 Prot_PC8 Prot_PC9 Prot_PC10 site_3 site_4 site_5 site_6 site_7 site_8 \
    --cfile /proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/traits_and_covariates/mesa_olink3k_exam1_tensorqtl_covariates_for_trans_tensorqtl.txt \
    --maf_threshold 0.01 \
    --window 1000000 \
    --susie_loci /proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/olink3k/trans/easy_strata_output/mesa_olink3k_trans_locus_file.txt \
    --out /proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/olink3k/trans/susie/mesa_trans_susie_results_maf0.01_1MBwindow

echo "Complete. Results printed to: $out.SuSiE_summary.txt"

