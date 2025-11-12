#!/bin/bash
#SBATCH --job-name extract_lead_variants_transpqtl_soma
#SBATCH -p general
#SBATCH -N 1
#SBATCH --mem=60g
#SBATCH -n 1
#SBATCH -t 1-
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=jnicholas@unc.edu # send-to address
#SBATCH --output=log/extract_lead_variants_transpqtl_soma_%j.log
#SBATCH --error=log/extract_lead_variants_transpqtl_soma_%j.err

# Define the directory containing the input files
input_directory="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/soma7k/trans/per_trait_results"

# Define the output directory
output_directory="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/soma7k/trans/easy_strata_output"

# Define which platform's reuslts you are working with 
prefix="soma"

# Define the name for the final output file
output_locus_file="mesa_soma7k_trans_locus_file.txt"

# Define R script arguments
pathOut="$output_directory"
acolIn="VARIANT_ID;PHENOTYPE;PVAL;B;B_SE;EAF;chrom;pos;EA;NEA"
acolInClasses="character;character;numeric;numeric;numeric;numeric;character;numeric;character;character"
distanceCriterion="500"
pValueCriterion="5e-8"
posLimit="500000"
addInfo="0"
stepDown="0"

#### PART 1 --- RUN EASY STRATA --- ####
## Note: this script will generate an ecf file for you. You just need to specify inputs and have run_easy_strata.R present in directory with shell script. 
mkdir -p "$output_directory"

# Define the path to the R script - just copy R script into directory. Same R script used as base for Soma and Olink.
r_script="run_easy_strata.R"

# Define R script arguments
ecf_filename="run_easy_strata_${prefix}.ecf"

# Collect all file names in the directory
file_names=("$input_directory"/*.txt.gz)

# Collect all file names in the directory
file_names=("$input_directory"/*.txt.gz)

# Initialize an empty array to store non-empty file names
non_empty_files=()

# Loop through each file and check if it has more than one row
for file in "${file_names[@]}"; do
  if zcat "$file" | awk 'NR > 1 { exit 0 } END { if (NR == 1) exit 1 }'; then
    # If the file has more than one row, add it to the non_empty_files array
    non_empty_files+=("$file")
  fi
done

# Write the non-empty file names to an output file
printf "%s\n" "${non_empty_files[@]}" > "$output_directory/${prefix}_file_names_list.txt"

# Pass the .txt file names in the input directory and the output directory as arguments to the R script
# Pass the arguments to the R script
# Pass the .txt file names in the input directory and the output directory as arguments to the R script
Rscript "$r_script" \
    "$output_directory/${prefix}_file_names_list.txt" \
    "$output_directory" \
    "$ecf_filename" \
    "$pathOut" \
    "$acolIn" \
    "$acolInClasses" \
    "$distanceCriterion" \
    "$pValueCriterion" \
    "$posLimit" \
    "$addInfo" \
    "$stepDown"
    
#### PART 2 --- MAKE LOCUS FILE IN SUSIE FORMAT --- ####

# Temporary output file name
tmp_output_file="concatenated_loci.txt"

header_written=false

# Initialize a variable to store the header
header=""

# Iterate over each file with extension .indepX.txt in the directory
for file in "$output_directory"/*.indepX.txt; do
    # Skip the output file itself
    if [ "$file" != "$output_directory/$tmp_output_file" ]; then
        # Check if the file has more than one line
        if [ $(wc -l < "$file") -gt 1 ]; then
            # Set the header from this file if not set already
            if [ -z "$header" ]; then
                header=$(head -n 1 "$file")
                echo "$header" > "$output_directory/$tmp_output_file"
            fi
            # Append the content of the file past the first row to the output file
            tail -n +2 "$file" >> "$output_directory/$tmp_output_file"
        fi
    fi
done

module add R

Rscript -e "library(dplyr);
            var <- read.delim('$output_directory/$tmp_output_file');
            var <- var %>% dplyr::rename(phenotype_id = PHENOTYPE, chr = chrom, position = pos) %>%
            select(phenotype_id, chr, position);
            write.table(var, file = '$output_directory/$output_locus_file', row.names = FALSE, col.names = TRUE, quote = FALSE, sep = '\t')"
            
echo "Complete. Printing the output locus file to: $output_directory/$output_locus_file"
    