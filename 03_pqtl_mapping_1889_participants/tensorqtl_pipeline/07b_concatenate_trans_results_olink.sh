#!/bin/bash
#SBATCH --job-name concatenate_trans_results_olink
#SBATCH -p general
#SBATCH -N 1
#SBATCH --mem=40g
#SBATCH -n 1
#SBATCH -t 1-
#SBATCH --mail-type=END
#SBATCH --mail-user=jnicholas@unc.edu # send-to address
#SBATCH --output=log/concatenate_trans_results_olink.txt

# This script takes all .txt.gz files in a specified directory and concatenates them, outputs result to same directory

# Specify directory with tensorQTL trans mapping results
directory="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/olink3k/trans/per_trait_results"

# Specify output file name
output_file="mesa_olink3k_full_trans_results.txt"

# Function to extract column names from a gzipped file
extract_column_names() {
    zcat "$1" | head -n 1
}

# Initialize a variable to store the header
header=""

# Flag to track if header has been written
header_written=false

# Iterate over each gzipped file in the directory
for file in "$directory"/*.txt.gz; do
    # Skip the output file itself
    if [ "$file" != "$directory/$output_file" ]; then
        # Check if the file has more than one row (header + data)
        line_count=$(zcat "$file" | wc -l)

        if [ "$line_count" -gt 1 ]; then
            if ! $header_written; then
                header=$(extract_column_names "$file")
                echo "$header" > "$directory/$output_file"
                header_written=true
            fi
            # Append data (excluding the header) to the output file
            zcat "$file" | tail -n +2 >> "$directory/$output_file"
        else
            echo "Skipping empty file: $file"
        fi
    fi
done

echo "Complete. Printing the output locus file to: $directory/$output_file"