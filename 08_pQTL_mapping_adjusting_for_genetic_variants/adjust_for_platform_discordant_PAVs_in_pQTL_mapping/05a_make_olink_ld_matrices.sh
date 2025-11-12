#!/bin/bash
#SBATCH --job-name make_primary_lead_ld_matrices
#SBATCH -p general
#SBATCH -N 1
#SBATCH --mem=150g
#SBATCH -n 1
#SBATCH -t 1-
#SBATCH --mail-type=END
#SBATCH --output=log/make_primary_lead_ld_matrices.out

# Set directories and file paths
base_dir="/users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/tensorqtl_pipeline_dec2024_1889/pQTL_adjustment/adj_for_platform_discordant_PAV_as_covariate/"
participants="/users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/adjust_for_platform_concordant_PAVs_aug2025/ld_info/mesa_participants_1889.txt"
variant_list="/users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/tensorqtl_pipeline_dec2024_1889/pQTL_adjustment/adj_for_platform_discordant_PAV_as_covariate/traits_and_covariate_files/olink_discordant_PAVs_and_secondary_snps_for_LD_matrices_AUG2025.txt"
output_dir="/users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/tensorqtl_pipeline_dec2024_1889/pQTL_adjustment/adj_for_platform_discordant_PAV_as_covariate/ld_info/NEW_matrices"

# Load PLINK
module load module load plink/1.90b6.21
plink_path="/nas/longleaf/apps/plink/1.90b6.21/bin/plink"

# Read tab-delimited input without skipping the header
while IFS=$'\t' read -r variant_id chr lower_limit upper_limit; do
  # Extract position from variant_id (format assumed: chr_pos)
  pos=$(echo "$variant_id" | cut -d'_' -f2)

  # Directories
  bfile="/users/j/n/jnichol/mesa_bed_files/bed/topmed.freeze.10b.allchr.n7872.MESA.pass"
  mkdir -p "$output_dir"
  ld_output_file="${output_dir}/${variant_id}"

  echo "Running PLINK for $variant_id (chr${chr}:${pos}) from $lower_limit to $upper_limit"

  $plink_path \
    --bfile "$bfile" \
    --r2 --ld-snp "$variant_id" \
    --ld-window-r2 0 --ld-window 99999 \
    --keep "$participants" \
    --out "$ld_output_file"

done < "$variant_list"