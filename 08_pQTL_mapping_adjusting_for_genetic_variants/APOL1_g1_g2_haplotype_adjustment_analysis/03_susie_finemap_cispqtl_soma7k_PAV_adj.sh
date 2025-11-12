#!/bin/bash

#SBATCH --job-name run_tensorQTL_cis_susie_soma_APOL_adj
#SBATCH -p l40-gpu
#SBATCH --qos gpu_access
#SBATCH --gres=gpu:1
#SBATCH -N 1
#SBATCH -t 80:00:00
#SBATCH --mem=60g
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=jnicholas@unc.edu
#SBATCH --output=log/run_tensor_susie_soma7k_%a.log
#SBATCH --error=log/run_tensor_susie_soma7k_%a.err

#### ~~~ SPECIFY INPUTS ~~~ ####

# Specify the cis QTL results file (previously generated in script 06a_1)
cis_file="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/sensitivity_analyses/adjust_for_apol1_g1_g2/cis_pqtl/soma7k/cis_nominal/cis_nominal_txt/mesa.soma7k.allchr.cis.nominal.txt"


# # Set the genotype file name -- exclude .bed suffix
genotypes="/proj/raffieldlab/users/mgillman/data/MESA/wgs/bed/topmed.freeze.10b.allchr.n7872.MESA.pass"

# Set the output directory for result files
output_dir="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/sensitivity_analyses/adjust_for_apol1_g1_g2/cis_pqtl/soma7k"

# Set the output file prefix
prefix="mesa.soma7k.allchr"

# Set the covariates file name -- prepared in script 03. tensorQTL will adjust for all covariates in this file
covariates="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/sensitivity_analyses/adjust_for_apol1_g1_g2/input_files/mesa_soma7k_exam1_covariates_for_cis_tensorqtl_APOL1_snps.txt"

# Set the phenotype bed file name -- prepared in script 05
phenotypes="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/sensitivity_analyses/adjust_for_apol1_g1_g2/input_files/mesa_soma_exam1_APOL1_phenotypes.bed"


# Set the file with UniProt IDs 
key="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/traits_and_covariates/mesa_soma7k_olink3k_key_n2157proteins.txt"

# Set the file with the list of most correlated probe ID pairs per UniProt ID (script 00c)
probes_to_keep="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/traits_and_covariates/mesa_soma7k_olink3k_most_correlated_probe_pairs.txt"

# Set the thresholds
pvalue_threshold="5e-8"
maf_threshold="0.01"


#### ~~~ FINE-MAPPING ~~~ ####

#### 1. Run cis susie ####

mode="cis_susie"

cis_susie_output_dir="${output_dir}/cis_nominal_credible_sets/parquet_files"

# Create output directory for cis-susie parquet files if it doesn't exist
mkdir -p "${cis_susie_output_dir}"

cis_susie_output="${cis_susie_output_dir}/${prefix}"


module load anaconda/2021.11.ood

# Run the Python command
python3 -m tensorqtl --seed 2021 --mode "${mode}" --cis_output "${cis_file}" --maf_threshold "${maf_threshold}" --covariates "${covariates}" "${genotypes}" "${phenotypes}" "${cis_susie_output}"


#### 2. Convert parquet file to txt file ####

# Make output directory for text files
cis_susie_txt_output_dir="${output_dir}/cis_nominal_credible_sets/txt_file"

# Create output directory for cis-susie txt files if it doesn't exist
mkdir -p "${cis_susie_txt_output_dir}"

# Run the Python script to convert .parquet file to .txt file
python3 process_parquet_files.py "${cis_susie_output}.SuSiE_summary.parquet" "${cis_susie_txt_output_dir}/${prefix}.cis.SuSiE_summary.txt"

echo "Parquet to txt complete. Output: ${cis_susie_txt_output_dir}/${prefix}.cis.SuSiE_summary.txt"

#### 3. Join SuSiE and cis-pQTL results ####

# Perform the left join using awk
awk 'NR==FNR{a[$1,$2]=$0; next} {print $0, a[$1,$2]}' "${cis_file}" "${cis_susie_txt_output_dir}/${prefix}.cis.SuSiE_summary.txt" > "${cis_susie_txt_output_dir}/${prefix}.cis.SuSiE_summary_with_cis_pqtl_sumstats.txt"

echo "cis susie and cis-pQTL results join completed. Output saved to ${cis_susie_txt_output_dir}/${prefix}.cis.SuSiE_summary_with_cis_pqtl_sumstats.txt."

#### 4. Execute R script to format credible sets and generate lists of variants

module add R

# Execute R script with defined variables
Rscript /proj/raffieldlab/users/jnichol/proteomics/scripts_for_manuscript1/03_pqtl_mapping/tensorqtl_pipeline/format_cispqtl_credible_sets_somascan.R "${cis_susie_txt_output_dir}/${prefix}.cis.SuSiE_summary_with_cis_pqtl_sumstats.txt" "$key" "$probes_to_keep" "$output_dir" "$prefix" "$pvalue_threshold"
