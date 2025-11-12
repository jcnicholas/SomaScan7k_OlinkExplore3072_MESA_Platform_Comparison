#!/bin/bash
#SBATCH --job-name parquet_to_txt_olink
#SBATCH --ntasks=1
#SBATCH --mem=32G
#SBATCH --time=4-
#SBATCH --mail-type=END
#SBATCH --mail-user=jnicholas@unc.edu # send-to address
#SBATCH --output=log/parquet_to_txt_olink_%j.log
#SBATCH --error=log/parquet_to_txt_olink_%j.err

# Set the main output directory for result files
output_dir="/users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/tensorqtl_pipeline_dec2024_1889/pQTL_adjustment/adj_for_platform_discordant_PAV_fixed_OCT2025/olink3k"


### CONVERT  PARQUET TO TXT ###

cis_susie_output_dir="${output_dir}/cis_nominal_credible_sets/parquet_files"

# Output directory for TXT files
txt_output_dir="${cis_susie_output_dir}/cis_nominal_txt"

# Create output directory if it doesn't exist
mkdir -p "${txt_output_dir}"

module load anaconda

# Iterate over all .parquet files in the input directory
for input_file in "$cis_susie_output_dir"/*.parquet; do

  # Extract the base name of the input file (without directory or extension)
  base_name=$(basename "$input_file" .parquet)

  # Generate the output file path
  output_file="${txt_output_dir}/${base_name}.txt"

  echo "Processing $input_file -> $output_file..."

  # Run the Python script for the current input and output file
  python3 process_parquet_files.py "${input_file}" "${output_file}"
done

# Output directory for TXT files
txt_output_dir="${cis_susie_output_dir}/cis_nominal_txt"

# Create output directory if it doesn't exist
mkdir -p "${txt_output_dir}"

### CONCATENATE CREDIBLE SETS ###

# Define the output file name
output_file="${txt_output_dir}/mesa.olink3k.credible.sets.post.PAV.adjustment.txt"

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
