#!/bin/bash
#SBATCH --job-name calculate_ld_of_transpqtl_snps
#SBATCH --ntasks=1
#SBATCH --mem=40G
#SBATCH --time=72:00:00
#SBATCH --mail-type=END
#SBATCH --mail-user=jnicholas@unc.edu # send-to address
#SBATCH --output=logs/filter_genotypes_to_MESA_samples_%j.log
#SBATCH --error=logs/filter_genotypes_to_MESA_samples_%j.err

module load plink/1.90b3

plink --bfile /proj/raffieldlab/users/mgillman/data/MESA/wgs/bed/topmed.freeze.10b.allchr.n7872.MESA.pass \
      --r2 gz \
      --ld-window 1000000 \
      --ld-window-kb 1000 \
      --ld-snp-list /proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/ld/plink_input/mesa_transpQTL_snps_allprobes.txt \
      --keep /proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/ld/plink_input/mesa_participants.txt \
      --out /proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/ld/ld_matrices/mesa_transpQTL_snp_ld