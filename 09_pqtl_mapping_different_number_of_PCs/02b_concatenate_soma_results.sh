#!/bin/bash
#SBATCH --job-name=concat_tensorqtl_results
#SBATCH --array=1-100
#SBATCH -p general
#SBATCH -t 2:00:00
#SBATCH --mem=8G
#SBATCH --output=log/concat_tensorqtl_%A_%a.out
#SBATCH --error=log/concat_tensorqtl_%A_%a.err
#SBATCH --mail-type=FAIL,END
#SBATCH --mail-user=jnicholas@unc.edu

# Base directory where results live
base_dir="/work/users/j/n/jnichol/mesa_proteomics_test_impact_of_PCs_on_pQTL_discovery/soma7k"

# Subdirectory name
covar_tag="ProtPC${SLURM_ARRAY_TASK_ID}"
directory="${base_dir}/${covar_tag}"

# Output file name
output_file="mesa_soma7k_full_cis_results.txt"
output_path="${directory}/${output_file}"

# Function to extract header from first file
extract_header() {
    zcat "$1" | head -n 1
}

# Initialize flag
header_written=false

# Iterate over all .txt.gz files in the directory
for file in "$directory"/*.txt.gz; do
    if [ "$file" != "$output_path" ]; then
        line_count=$(zcat "$file" | wc -l)
        if [ "$line_count" -gt 1 ]; then
            if ! $header_written; then
                extract_header "$file" > "$output_path"
                header_written=true
            fi
            zcat "$file" | tail -n +2 >> "$output_path"
        else
            echo "Skipping empty file: $file"
        fi
    fi
done

echo "Concatenation complete for ${covar_tag}. Output written to ${output_path}"
