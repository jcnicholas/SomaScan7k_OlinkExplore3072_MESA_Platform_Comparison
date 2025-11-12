#!/bin/bash
#SBATCH --job-name delete_soma_txt_files
#SBATCH -N 1
#SBATCH -t 1:00:00
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=jnicholas@unc.edu

# Base directory containing ProtPC* subdirectories
base_dir="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/test_map_with_different_covs"

# Loop through each ProtPC* directory
for protpc_dir in "$base_dir"/ProtPC*/; do
    echo "Cleaning top-level TXT files in: $protpc_dir"

    # Find and delete .txt and .txt.gz files at top level only (not in subdirs)
    find "$protpc_dir" -maxdepth 1 -type f \( -name "*.txt" -o -name "*.txt.gz" \) -exec rm -v {} \;
done

echo "Cleanup complete. easy_strata_output subdirectories and contents preserved."
