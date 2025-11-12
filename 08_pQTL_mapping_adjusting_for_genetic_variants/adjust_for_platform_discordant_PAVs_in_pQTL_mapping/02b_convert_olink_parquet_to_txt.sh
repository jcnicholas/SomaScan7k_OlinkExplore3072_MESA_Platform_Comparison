#!/bin/bash
#SBATCH --job-name parquet_to_txt_olink
#SBATCH --ntasks=1
#SBATCH --mem=32G
#SBATCH --time=4-
#SBATCH --mail-type=END
#SBATCH --output=log/parquet_to_txt_olink_%j.log
#SBATCH --error=log/parquet_to_txt_olink_%j.err

cis_pqtl_output_dir="/users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/tensorqtl_pipeline_dec2024_1889/pQTL_adjustment/adj_for_platform_discordant_PAV_fixed_OCT2025/olink3k/cis_nominal"

# Output directory for TXT files
txt_output_dir="${cis_pqtl_output_dir}/cis_nominal_txt"

# Create output directory if it doesn't exist
mkdir -p "${txt_output_dir}"

module load anaconda


# Iterate over all .parquet files in the input directory
for input_file in "$cis_pqtl_output_dir"/*.parquet; do

  # Extract the base name of the input file (without directory or extension)
  base_name=$(basename "$input_file" .parquet)

  # Generate the output file path
  output_file="${txt_output_dir}/${base_name}.txt"

  echo "Processing $input_file -> $output_file..."

  # Run the Python script for the current input and output file
  python3 process_parquet_files.py "${input_file}" "${output_file}"
done

