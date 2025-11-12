#!/bin/bash
#SBATCH --job-name concatenate_olink_files
#SBATCH --ntasks=1
#SBATCH --mem=32G
#SBATCH --time=4-
#SBATCH --mail-type=END
#SBATCH --output=log/concatenate_olink_files_%j.log
#SBATCH --error=log/concatenate_olink_files_%j.err

cis_pqtl_output_dir="/users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/tensorqtl_pipeline_dec2024_1889/pQTL_adjustment/adj_for_platform_discordant_PAV_fixed_OCT2025/olink3k/cis_nominal"

# Output directory for TXT files
txt_output_dir="${cis_pqtl_output_dir}/cis_nominal_txt"

# Create output directory if it doesn't exist
mkdir -p "${txt_output_dir}"

# Define the output file name
output_file="${txt_output_dir}/mesa.olink3k.allchr.cis.nominal.unmodified.pvalues.txt"

# Get a list of all .txt files in natural order
txt_files=$(ls -1v "${txt_output_dir}"/*.txt)

# Get the first file and process it separately
first_file=$(echo "$txt_files" | head -n 1)

# Write the header from the first file to the output file
head -n 1 "${first_file}" > "${output_file}"

# Append content of all files, skipping headers except for the first file
for file in ${txt_files}; do
    awk 'FNR > 1' "${file}" >> "${output_file}"
done

echo "Concatenation complete. Output: ${output_file}"


#### CHANGE ALL PVAL_NOMINAL=0 VALUES TO 1E-300  ####

# Replace all 0 values in column 7 with 1e-300 in the concatenated file
awk -v OFS="\t" '{$7 = ($7 == 0 ? 1e-300 : $7)}1' "${output_file}" > "${txt_output_dir}"/mesa.olink3k.allchr.cis.nominal.txt

echo "Modification of nominal values complete. Output: mesa.olink3k.allchr.cis.nominal.txt"