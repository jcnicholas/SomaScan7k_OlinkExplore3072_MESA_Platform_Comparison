#!/bin/bash
#SBATCH --job-name concatenate_trans_results_olink
#SBATCH -p general
#SBATCH -N 1
#SBATCH --mem=40g
#SBATCH -n 1
#SBATCH -t 1-
#SBATCH --mail-type=END
#SBATCH --mail-user=jnicholas@unc.edu
#SBATCH --output=log/concatenate_trans_results_olink.txt

# This script concatenates all gzipped trans mapping result files
# in a directory that have "olink" in the filename.

# Specify directory with tensorQTL trans mapping results
directory="/users/j/n/jnichol/mesa_proteomics_comparison_n1889_dec2024/protein_PC_gwas_results/soma7k"

# Output file name
output_file="mesa_olink3k_full_trans_results.txt"

# Function to extract column names from a gzipped file
extract_column_names() {
    zcat "$1" | head -n 1
}

# Initialize a variable to store the header
header=""
header_written=false

# Iterate over each gzipped file in the directory with "olink" in the name
for file in "$directory"/*olink*.txt.gz; do
    # Skip the output file itself in case it exists
    if [[ "$file" != "$directory/$output_file" && -f "$file" ]]; then
        # Check if file has more than one row (header + at least one data line)
        line_count=$(zcat "$file" | wc -l)

        if [ "$line_count" -gt 1 ]; then
            if ! $header_written; then
                header=$(extract_column_names "$file")
                echo "$header" > "$directory/$output_file"
                header_written=true
            fi
            # Append data excluding the header
            zcat "$file" | tail -n +2 >> "$directory/$output_file"
        else
            echo "Skipping empty file: $file"
        fi
    fi
done

echo "Complete. Output written to: $directory/$output_file"
