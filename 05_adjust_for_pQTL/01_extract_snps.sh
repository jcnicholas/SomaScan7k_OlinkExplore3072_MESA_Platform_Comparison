
#!/bin/bash

# Load the required module
module load plink

# Define the base directory for the bfile
base_dir="/proj/raffieldlab/users/mgillman/data/MESA/wgs/bed/topmed.freeze.10b.chr"

# Define the output directory
output_dir="/proj/raffieldlab/users/jnichol/proteomics/wgs/mesa/freeze10_mesa_extracted_snps/platform_discordant"

# Read SNP IDs from the file
snp_file="snps_to_extract.txt"
while IFS= read -r snp; do
  # Extract chromosome number from the SNP ID
  chr=$(echo "$snp" | cut -d'_' -f1)
  
  # Construct the bfile path
  bfile="${base_dir}${chr}.n7872.MESA.pass"
  
  # Construct the output file name
  output_file="${output_dir}/$(echo "$snp" | sed 's/_/./g')"
  
  # Run the plink command
  plink --bfile "$bfile" --recodeA --out "$output_file" --snps "$snp"
done < "$snp_file"

