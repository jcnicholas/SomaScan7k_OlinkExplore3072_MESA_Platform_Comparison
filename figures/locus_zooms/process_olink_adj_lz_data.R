# Load libraries
library(dplyr)
library(tidyr)
library(data.table)
library(stringr)

# Get arguments from command line
args <- commandArgs(trailingOnly = TRUE)
chr <- args[1]
position <- as.numeric(args[2])
results_dir <- args[3]
output_dir <- args[4]
lead_snp <- args[5]
phenotype <- args[6]
file_path <- args[7]

# Print the input variables
print(paste("Chromosome:", chr))
print(paste("Position of lead variant is:", position))
print(paste("Results directory is:", results_dir))
print(paste("Output directory is:", output_dir))
print(paste("Phenotype is:", phenotype))
print(paste("Results file is:", file_path))

# Read results file
results <- data.table::fread(paste0(file_path))

# Separate variant ID into components
results <- results %>%
  mutate(variant_id_to_sep = variant_id) %>%
  separate(variant_id_to_sep, into = c("chr", "pos", "a1", "a2"), sep = "[:_]", convert = TRUE)

# Define window limits
lower_lim <- position - 1e6
upper_lim <- position + 1e6

# Separate phenotype ID into components
results <- results %>%
  mutate(phenotype_id_to_sep = phenotype_id) %>%
  separate(phenotype_id_to_sep, into = c("probe", "gene"), sep = "[:_]", convert = TRUE)

# Filter for the specific window and phenotype
results <- results %>%
  filter(pos > lower_lim & pos < upper_lim & probe == phenotype) %>%
  rename(SNP = variant_id, CHROM = chr, POS = pos, P = pval_nominal, BETA = slope, SE = slope_se) %>%
  mutate(MarkerName_LZ = paste0("chr", CHROM, ":", POS)) %>%
  select(MarkerName_LZ, SNP, CHROM, POS, P, BETA, SE) %>%
  arrange(POS)

# Replace P-values of 0 with a small value
results <- results %>%
  mutate(P = ifelse(P == 0, 1e-300, P))

# Save results
write.table(
  results,
  file = paste0(output_dir, "/mesa.olink3k.chr", chr, ".", position, ".", phenotype, ".txt"),
  row.names = FALSE,
  col.names = TRUE,
  quote = FALSE,
  sep = "\t"
)

# Read LD file
ld <- data.table::fread(paste0(output_dir, "/temp_mesa_olink_ld_", lead_snp, ".ld"))

# Format LD file
ld <- ld %>%
  mutate(
    snp1 = paste0("chr", str_split_fixed(SNP_B, "_", 2)[, 1], ":", str_split_fixed(SNP_B, "_", 2)[, 2]),
    snp2 = paste0("chr", str_split_fixed(SNP_A, "_", 2)[, 1], ":", str_split_fixed(SNP_A, "_", 2)[, 2]),
    rsquare = R2,
    dprime = 1
  ) %>%
  select(snp1, snp2, rsquare, dprime)

# Save LD file
write.table(
  ld,
  file = paste0(output_dir, "/temp_mesa_olink_ld_formatted_", lead_snp, ".ld"),
  row.names = FALSE,
  col.names = TRUE,
  quote = FALSE,
  sep = "\t"
)