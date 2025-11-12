#!/bin/bash
#SBATCH --job-name make_olink_adj_lz_plot
#SBATCH -p general
#SBATCH -N 1
#SBATCH --mem=40g
#SBATCH -n 1
#SBATCH -t 1-
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=jnicholas@unc.edu
#SBATCH --output=log/make_olink_adj_lz_plot_%j.log
#SBATCH --error=log/make_olink_adj_lz_plot_%j.err

# Input file with plot details
input_file="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/pQTL_adjustment/adj_for_platform_discordant_PAV_as_covariate/summary_tables/mesa_olink3k_non_PAV_signals_for_locus_zooms.txt"

out_dir="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/pQTL_adjustment/adj_for_platform_discordant_PAV_as_covariate/locus_zooms"

results_dir="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_dec2024_1889/pQTL_adjustment/adj_for_platform_discordant_PAV_as_covariate/olink3k/cis_nominal/cis_nominal_txt"

# Skip the header row and loop through each line
tail -n +2 "$input_file" | while IFS=$'\t' read -r lead_snp snp2 phenotype gene; do

    # Define directories
    output_dir="${out_dir}/mesa_olink_adjusted_${gene}_${phenotype}"

    # Create the output directory
    mkdir -p "$output_dir"

    # Extract chromosome and positions
    chr=$(echo "$lead_snp" | cut -d'_' -f1)
    position=$(echo "$lead_snp" | cut -d'_' -f2)
    position2=$(echo "$snp2" | cut -d'_' -f2)
    
    echo "Chromosome: $chr"
    echo "Position: $position"
    echo "Position2: $position2"

    start_250=$((position - 250000))
    end_250=$((position + 250000))
    start_1MB=$((position - 1000000))
    end_1MB=$((position + 1000000))
    

    # Create a temporary file with the list of SNPs
    snp_list_file="${output_dir}/snp_list.txt"
    echo -e "$lead_snp\n$snp2" > "$snp_list_file"

    module load plink/1.90b3

    # Generate LD file
    plink --bfile /proj/raffieldlab/users/mgillman/data/MESA/wgs/bed/topmed.freeze.10b.chr${chr}.n7872.MESA.pass \
          --r2 --ld-snp-list "$snp_list_file" \
          --ld-window 99999 --ld-window-kb 1000 --ld-window-r2 0 \
          --out ${output_dir}/temp_mesa_olink_ld_${lead_snp}
    
    # Build the search string for the file name
    search_prefix="mesa.olink3k_${phenotype}_${gene}_${lead_snp}"

     # Find the file containing the search prefix
    matching_file=$(find "$results_dir" -type f -name "*${search_prefix}*" | head -n 1)

    # Check if a matching file was found
    if [ -z "$matching_file" ]; then
        echo "Error: No file found containing the string: ${search_prefix}"
        exit 1
    fi

    # Get the full path of the matched file
    full_path="${matching_file}"

    # Print the matched file for debugging
    echo "Matched file: $full_path"
    
    
    module load r
    Rscript process_olink_adj_lz_data.R "$chr" "$position" "$results_dir" "$output_dir" "$lead_snp" "$phenotype" "$full_path"
    
    module load locuszoom

    # Generate LocusZoom plots
    locuszoom --metal ${output_dir}/mesa.olink3k.chr${chr}.${position}.${phenotype}.txt --markercol MarkerName_LZ --pvalcol P --delim "\t" \
        --refsnp chr${chr}:${position} --build hg38 --chr ${chr} --start ${start_250} --end ${end_250} \
        --ld ${output_dir}/temp_mesa_olink_ld_formatted_${lead_snp}.ld --plotonly \
        --prefix ${output_dir}/mesa.olink3k.${phenotype}.PAVsnp.250kbflank \
        condLdColors="gray60,#EE3B3B,#000EEE,#E69F00,#009700,#FF69B4,#E69F00,#A33AEE,#000000" \
        condLdLow="gray70" condPch="4,16,17,15,25,12,7,13,8,9,10" legend=none drawMarkerNames=T width=6 height=8

    locuszoom --metal ${output_dir}/mesa.olink3k.chr${chr}.${position}.${phenotype}.txt --markercol MarkerName_LZ --pvalcol P --delim "\t" \
        --refsnp chr${chr}:${position} --build hg38 --chr ${chr} --start ${start_1MB} --end ${end_1MB} \
        --ld ${output_dir}/temp_mesa_olink_ld_formatted_${lead_snp}.ld --plotonly \
        --prefix ${output_dir}/mesa.olink3k.${phenotype}.PAVsnp.1MBflank \
        condLdColors="gray60,#EE3B3B,#000EEE,#E69F00,#009700,#FF69B4,#E69F00,#A33AEE,#000000" \
        condLdLow="gray70" condPch="4,16,17,15,25,12,7,13,8,9,10" legend=none drawMarkerNames=T width=6 height=8
        
    # Generate LocusZoom plots with secondary SNP as LD reference
    locuszoom --metal ${output_dir}/mesa.olink3k.chr${chr}.${position}.${phenotype}.txt --markercol MarkerName_LZ --pvalcol P --delim "\t" \
        --refsnp chr${chr}:${position2} --build hg38 --chr ${chr} --start ${start_250} --end ${end_250} \
        --ld ${output_dir}/temp_mesa_olink_ld_formatted_${lead_snp}.ld --plotonly \
        --prefix ${output_dir}/mesa.olink3k.${phenotype}.ALTsnp.250kbflank \
        condLdColors="gray60,#EE3B3B,#000EEE,#E69F00,#009700,#FF69B4,#E69F00,#A33AEE,#000000" \
        condLdLow="gray70" condPch="4,16,17,15,25,12,7,13,8,9,10" legend=none drawMarkerNames=T width=6 height=8

    locuszoom --metal ${output_dir}/mesa.olink3k.chr${chr}.${position}.${phenotype}.txt --markercol MarkerName_LZ --pvalcol P --delim "\t" \
        --refsnp chr${chr}:${position2} --build hg38 --chr ${chr} --start ${start_1MB} --end ${end_1MB} \
        --ld ${output_dir}/temp_mesa_olink_ld_formatted_${lead_snp}.ld --plotonly \
        --prefix ${output_dir}/mesa.olink3k.${phenotype}.ALTsnp.1MBflank \
        condLdColors="gray60,#EE3B3B,#000EEE,#E69F00,#009700,#FF69B4,#E69F00,#A33AEE,#000000" \
        condLdLow="gray70" condPch="4,16,17,15,25,12,7,13,8,9,10" legend=none drawMarkerNames=T width=6 height=8

    # Clean up temporary files
    rm ${output_dir}/temp_mesa_olink_ld_${lead_snp}.ld
    rm ${output_dir}/temp_mesa_olink_ld_formatted_${lead_snp}.ld
    rm ${output_dir}/mesa.olink3k.chr${chr}.${position}.${phenotype}.txt
    rm ${output_dir}/temp_mesa_olink_ld_${lead_snp}.log
    rm ${output_dir}/temp_mesa_olink_ld_${lead_snp}.nosex
    
done 



