#!/bin/bash
#SBATCH --job-name trans_pqtl_gtex_lookups
#SBATCH -p general
#SBATCH -N 1
#SBATCH --mem=40g
#SBATCH -n 1
#SBATCH -t 1-
#SBATCH --mail-type=END,FAIL
#SBATCH --mail-user=jnicholas@unc.edu # send-to address
#SBATCH --output=log/trans_pqtl_gtex_lookups_soma_%j.log
#SBATCH --error=log/trans_pqtl_gtex_lookups_soma_%j.err

# Define input file
input_dir="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_august2024_run/transpqtl_characterization/all_probes/01_joined_trans_cs"
input="mesa_soma7k_olink3k_all_transpQTL_1E-11_variants_for_gtex.txt"

output_dir="/proj/raffieldlab/users/jnichol/proteomics/tensorQTL/mesa/results/tensorqtl_pipeline_august2024_run/transpqtl_characterization/all_probes/03_gtex_lookups"

### ~~~ SCRIPT ~~~ ###

# Define output directories for eQTL and sQTL results
eqtl_output_dir="${output_dir}/eqtl"
sqtl_output_dir="${output_dir}/sqtl"

# Make output directories
mkdir -p "${eqtl_output_dir}"
mkdir -p "${sqtl_output_dir}"

# eQTL look-ups
for trait in Adipose_Subcutaneous Adipose_Visceral_Omentum Adrenal_Gland Artery_Aorta Artery_Coronary Artery_Tibial Brain_Amygdala Brain_Anterior_cingulate_cortex_BA24 Brain_Caudate_basal_ganglia Brain_Cerebellar_Hemisphere Brain_Cerebellum Brain_Cortex Brain_Frontal_Cortex_BA9 Brain_Hippocampus Brain_Hypothalamus Brain_Nucleus_accumbens_basal_ganglia Brain_Putamen_basal_ganglia Brain_Spinal_cord_cervical_c-1 Brain_Substantia_nigra Breast_Mammary_Tissue Cells_Cultured_fibroblasts Cells_EBV-transformed_lymphocytes Colon_Sigmoid Colon_Transverse Esophagus_Gastroesophageal_Junction Esophagus_Mucosa Esophagus_Muscularis Heart_Atrial_Appendage Heart_Left_Ventricle Kidney_Cortex Liver Lung Minor_Salivary_Gland Muscle_Skeletal Nerve_Tibial Ovary Pancreas Pituitary Prostate Skin_Not_Sun_Exposed_Suprapubic Skin_Sun_Exposed_Lower_leg Small_Intestine_Terminal_Ileum Spleen Stomach Testis Thyroid Uterus Vagina Whole_Blood; do
    zcat /proj/yunligrp/users/jnichol/fibrinogen_gwas/GTex_lookups/GTEx_Analysis_v8_eQTL_independent/${trait}.v8.independent_eqtls.txt.gz | grep -f ${input_dir}/${input} | awk -v TRAIT="${trait}" '{printf "%s %s\n", $0, TRAIT}' > ${eqtl_output_dir}/${trait}.eqtl.lookup.txt
done

# sQTL look-ups -- file 1
for trait in Adipose_Subcutaneous Adipose_Visceral_Omentum Adrenal_Gland Artery_Aorta Artery_Coronary Artery_Tibial Brain_Amygdala Brain_Anterior_cingulate_cortex_BA24 Brain_Caudate_basal_ganglia Brain_Cerebellar_Hemisphere Brain_Cerebellum Brain_Cortex Brain_Frontal_Cortex_BA9 Brain_Hippocampus Brain_Hypothalamus Brain_Nucleus_accumbens_basal_ganglia Brain_Putamen_basal_ganglia Brain_Spinal_cord_cervical_c-1 Brain_Substantia_nigra Breast_Mammary_Tissue Cells_Cultured_fibroblasts Cells_EBV-transformed_lymphocytes Colon_Sigmoid Colon_Transverse Esophagus_Gastroesophageal_Junction Esophagus_Mucosa Esophagus_Muscularis Heart_Atrial_Appendage Heart_Left_Ventricle Kidney_Cortex Liver Lung Minor_Salivary_Gland Muscle_Skeletal Nerve_Tibial Ovary Pancreas Pituitary Prostate Skin_Not_Sun_Exposed_Suprapubic Skin_Sun_Exposed_Lower_leg Small_Intestine_Terminal_Ileum Spleen Stomach Testis Thyroid Uterus Vagina Whole_Blood; do
    zcat /proj/yunligrp/users/jnichol/fibrinogen_gwas/GTex_lookups/GTEx_Analysis_v8_sQTL_independent/${trait}.v8.independent_sqtls.txt.gz | grep -f ${input_dir}/${input} | awk -v TRAIT="${trait}" '{printf "%s %s\n", $0, TRAIT}' > ${sqtl_output_dir}/${trait}.sqtl.lookup.txt
done


# Concatenate all eQTL results files
cat ${eqtl_output_dir}/*.txt > ${eqtl_output_dir}/all_gtex_eqtl.txt

# Concatenate all sQTL results files
cat ${sqtl_output_dir}/*.txt > ${sqtl_output_dir}/all_gtex_sqtl.txt

