#!/bin/bash
#SBATCH --job-name join_sumstats_soma
#SBATCH --ntasks=1
#SBATCH --mem=32G
#SBATCH --time=4-
#SBATCH --mail-type=END
#SBATCH --mail-user=jnicholas@unc.edu # send-to address
#SBATCH --output=log/join_sumstats_soma_%j.log
#SBATCH --error=log/join_sumstats_soma_%j.err

# Set the main output directory for result files
output_dir="/users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/tensorqtl_pipeline_dec2024_1889/pQTL_adjustment/adj_for_platform_discordant_PAV_fixed_OCT2025/soma7k"

### CONVERT  PARQUET TO TXT ###

cis_file="${output_dir}/cis_nominal/cis_nominal_txt/mesa.soma7k.allchr.cis.nominal.txt"

cis_susie_output_dir="${output_dir}/cis_nominal_credible_sets/parquet_files"

# Output directory for TXT files
txt_output_dir="${cis_susie_output_dir}/cis_nominal_txt"


#### 3. Join SuSiE and cis-pQTL results ####

# Perform the left join using awk
awk 'NR==FNR{a[$1,$2]=$0; next} {print $0, a[$1,$2]}' "${cis_file}" "${txt_output_dir}/mesa.soma7k.credible.sets.post.PAV.adjustment.txt" > "${txt_output_dir}/mesa_soma7k_credible_sets_post_PAV_adjustment_with_cis_pqtl_sumstats.txt"

echo "cis susie and cis-pQTL results join completed. Output saved to ${txt_output_dir}/mesa_soma7k_credible_sets_post_PAV_adjustment_with_cis_pqtl_sumstats.txt."
