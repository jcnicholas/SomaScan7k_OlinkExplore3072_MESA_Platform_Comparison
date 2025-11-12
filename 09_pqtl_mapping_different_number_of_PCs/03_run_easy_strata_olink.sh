#!/bin/bash
#SBATCH --job-name=easystrata_loci_percov
#SBATCH --array=1-100
#SBATCH -p general
#SBATCH -N 1
#SBATCH --mem=50G
#SBATCH -n 1
#SBATCH -t 1-00:00:00
#SBATCH --output=log/easystrata_per_protpc_%A_%a.out
#SBATCH --error=log/easystrata_per_protpc_%A_%a.err
#SBATCH --mail-type=END,FAIL

# Set covariate tag
covar_tag="ProtPC${SLURM_ARRAY_TASK_ID}"

# Set input directory
input_directory="/work/users/j/n/jnichol/mesa_proteomics_test_impact_of_PCs_on_pQTL_discovery/olink3k/${covar_tag}"

# Set output directory
output_directory="${input_directory}/easy_strata_output"
mkdir -p "$output_directory"

# Define file prefix
prefix="mesa_olink3k"

# Define R script and arguments
r_script="run_easy_strata.R"
ecf_filename="run_easy_strata_${prefix}_${covar_tag}.ecf"
pathOut="$output_directory"
acolIn="VARIANT_ID;PHENOTYPE;PVAL;B;B_SE;EAF;chrom;pos;EA;NEA"
acolInClasses="character;character;numeric;numeric;numeric;numeric;character;numeric;character;character"
distanceCriterion="500"
pValueCriterion="5e-8"
posLimit="500000"
addInfo="0"
stepDown="0"

# Step 1: Generate list of non-empty files
file_names=("$input_directory"/*.txt)

non_empty_files=()
for file in "${file_names[@]}"; do
  if awk 'NR > 1 { exit 0 } END { if (NR == 1) exit 1 }' "$file"; then
    non_empty_files+=("$file")
  fi
done

# Save file list
file_list="${output_directory}/${prefix}_${covar_tag}_file_names_list.txt"
printf "%s\n" "${non_empty_files[@]}" > "$file_list"

module add r

# Step 2: Run EasyStrata
Rscript "$r_script" \
    "$file_list" \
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

# Step 3: Concatenate .indepX.txt results to a final locus file
tmp_output_file="${output_directory}/${prefix}_${covar_tag}_locus_file.txt"
header_written=false
header=""

for file in "$output_directory"/*.indepX.txt; do
    if [ "$file" != "$tmp_output_file" ]; then
        if [ $(wc -l < "$file") -gt 1 ]; then
            if ! $header_written; then
                header=$(head -n 1 "$file")
                echo "$header" > "$tmp_output_file"
                header_written=true
            fi
            tail -n +2 "$file" >> "$tmp_output_file"
        fi
    fi
done

echo "Locus file written to: $tmp_output_file"