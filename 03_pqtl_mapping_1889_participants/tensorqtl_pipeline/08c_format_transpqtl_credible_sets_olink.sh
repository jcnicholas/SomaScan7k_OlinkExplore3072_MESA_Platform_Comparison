#!/bin/bash

#SBATCH --job-name format_transqtl_credible_sets_olink
#SBATCH -N 1
#SBATCH -t 80:00:00
#SBATCH --mem=60g
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=jnicholas@unc.edu
#SBATCH --output=log/format_transqtl_credible_sets_olink_%a.log
#SBATCH --error=log/format_transqtl_credible_sets_olink_%a.err

credible_sets="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/olink3k/trans/susie/mesa_trans_susie_results_maf0.01_1MBwindow.SuSiE_summary.txt"
qtl_results="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/olink3k/trans/per_trait_results/mesa_olink3k_full_trans_results.txt"
key="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/traits_and_covariates/mesa_soma7k_olink3k_key_n2157proteins.txt"
probes_to_keep="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/traits_and_covariates/mesa_soma7k_olink3k_most_correlated_probe_pairs.txt"
output_dir="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/olink3k"
prefix="mesa.olink3k.trans"
pvalue_threshold="1e-11"

module add R

# Execute R script with defined variables
Rscript /proj/raffieldlab/users/jnichol/proteomics/scripts_for_manuscript1/03_pqtl_mapping/tensorqtl_pipeline/format_transpqtl_credible_sets_olink.R "$credible_sets" "$qtl_results" "$key" "$probes_to_keep" "$output_dir" "$prefix" "$pvalue_threshold"
