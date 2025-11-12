args <- commandArgs(trailingOnly = TRUE)

DATA_FILE <- args[1]
KEY_FILE <- args[2]
PROBES_FILE <- args[3]
output_dir <- args[4]
prefix <- args[5]
pvalue_threshold <- as.numeric(args[6])

print(paste("Input data file is", DATA_FILE, "\n"))
print(paste("Input key file is", KEY_FILE, "\n"))

# Call these variables within R script 
dat <- read.delim(DATA_FILE)
key <- read.delim(KEY_FILE)
probes_to_keep <- read.delim(PROBES_FILE)

library(dplyr)

### FORMAT CREDIBLE SETS ###
# Split the column that merged in the join
dat <- dat %>% 
  tidyr::separate(col=cs_id.phenotype_id, 
                  into=c("cs_id", "phenotype_id.1"), sep=" ")

# Get rid of extra columns 
dat$phenotype_id.1<-NULL
dat$variant_id.1<-NULL
dat$af.1<-NULL

# Split credible set phenotype_id column into probe ID and entrez gene ID 
dat <- dat %>% tidyr::separate(col=phenotype_id, into=c("SeqId_Soma", "Entrez.Gene.Name"),sep="_")

# Slim down the key 
key<-key%>%
  dplyr::select(SeqId_Soma, UniProt)%>%
  distinct(SeqId_Soma, UniProt, .keep_all = T)

# Merge keys with respective credible set dataframes to get UniProt IDs into dataframe
dat<-merge(dat, key, by="SeqId_Soma")

# Format variant IDs

# Function to convert variant_id format
convert_variant_id <- function(variant_id) {
  parts <- strsplit(variant_id, "_")[[1]]
  chr <- paste0("chr", parts[1])
  pos <- parts[2]
  ref <- parts[3]
  alt <- parts[4]
  new_format <- paste(chr, ":", pos, ":", ref, ":", alt, sep = "")
  return(new_format)
}

# Apply the function to the variant_id column
dat$variant_id <- sapply(dat$variant_id, convert_variant_id)


# Convert pvalue threshold to numeric value
pvalue_threshold<-as.numeric(paste(pvalue_threshold))

# Create an indicator column to identify significant credible sets
dat <- dat %>%
  group_by(SeqId_Soma, cs_id) %>%
  mutate(
    credible_set_is_significant = any(pval_nominal < pvalue_threshold), # Create indicator column
    min_pvalue_in_credible_set = min(pval_nominal)  # Calculate the minimum p-value within each group
  ) %>%
  ungroup()

# Create a new cs_id column where credible set is numbered by significance (for each probe, the credible set containing most significant variant is credible set 1, so on)
# Create a column listing the total number of credible sets per probe
dat<-dat %>% group_by(SeqId_Soma, cs_id) %>%
  arrange(SeqId_Soma, min_pvalue_in_credible_set)%>%
  ungroup()%>%
  group_by(SeqId_Soma)%>%
  mutate(cs_id_new = dense_rank(min_pvalue_in_credible_set))%>% # create a new cs_id column for significant credible sets
  mutate(total_credible_sets_per_probe = max(cs_id_new))

dat$cs_id<-NULL

# Make a column to name credible sets 
dat<-dat%>%mutate(cs_id = paste(SeqId_Soma, cs_id_new, sep = "_"))%>%
  select(cs_id, SeqId_Soma, Entrez.Gene.Name, UniProt, everything())

# Make a column to denote the number of variants per credible set 
dat<-dat%>%group_by(cs_id)%>%
  mutate(variants_per_credible_set = n_distinct(variant_id))

# Create a version of the data with only significant credible sets
significant<-dat %>%
  group_by(SeqId_Soma, cs_id) %>%
  filter(credible_set_is_significant == TRUE) %>% # Filter by previously created indicator column
  ungroup()%>%
  group_by(SeqId_Soma)%>%
  mutate(total_significant_credible_sets_per_probe = max(cs_id_new))%>% # create a new column to indicate total number of SIGNIFICANT credible sets per probe
  ungroup() 

# Create a column to indicate the lead variants in each credible set
significant <- significant %>%
  group_by(cs_id) %>%
  mutate(
    lead = row_number() == which.min(pval_nominal)
  ) %>%
  ungroup()


#### MAKE LIST OF ALL VARIANTS IN SIGNIFICANT CREDIBLE SETS FOR VEP ####
all_variants<-significant%>%select(variant_id)%>%
  distinct(variant_id)

#### FORMAT LIST OF ALL VARIANTS IN SIGNIFICANT CREDIBLE SETS FOR GTEX LOOKUPS ####
all_variants_gtex<-all_variants
colnames(all_variants_gtex)[colnames(all_variants_gtex) == 'V1'] <- 'variant_id'


all_variants_gtex$variant_id <- gsub(":", "_", all_variants_gtex$variant_id, fixed = TRUE)
all_variants_gtex$variant_id <- paste0(all_variants_gtex$variant_id, "_b38")

## MAKE A VERSION OF GTEX FORMATTED VARIANTS WITH ALLELES FLIPPED FOR LOOKUPS 
all_variants_gtex_flipped<-all_variants_gtex %>% 
  tidyr::separate(col=variant_id, 
                  into=c("chr", "pos", "ref", "alt", "_b38"), sep="_")

all_variants_gtex_flipped$variant_id <- paste0(all_variants_gtex_flipped$chr, "_",
                                               all_variants_gtex_flipped$pos, "_",
                                               all_variants_gtex_flipped$alt, "_",
                                               all_variants_gtex_flipped$ref, "_b38")

all_variants_gtex_flipped<-all_variants_gtex_flipped%>%select(variant_id)

### BIND ALL GTEX FORMATTED VARIANTS TOGETHER
all_variants_gtex<-rbind(all_variants_gtex, all_variants_gtex_flipped)


#### MAKE LIST OF ALL LEAD VARIANTS IN SIGNIFICANT CREDIBLE SETS FOR TOPLD ####
leads<-significant%>%filter(lead==TRUE)%>%
  select(variant_id)%>%
  distinct(variant_id)

# Create a version of the significant results containing only the credible sets for probes in the selected set (one probe per uniprot ID, chosen for highest correlation to other platform's probe measure)
significant_filtered_probes<-significant %>%
  filter(SeqId_Soma%in%probes_to_keep$SeqId)


results_output<-paste0(output_dir, "/cis_nominal_credible_sets/formatted_results")
variant_output<-paste0(output_dir, "/cis_nominal_credible_sets/variant_lists")

# Check if the output directory exists, if not, create it
if (!file.exists(results_output)) {
  dir.create(results_output)
}

if (!file.exists(variant_output)) {
  dir.create(variant_output)
}

# Write full results to table
write.table(dat, 
            file = paste0(results_output, "/", prefix, ".unfiltered.output.cis.susie.credible.sets.txt"), 
            row.names = FALSE, 
            col.names = TRUE, 
            quote = FALSE, 
            sep = '\t')

# Write significant results to table
write.table(significant, 
            file = paste0(results_output, "/", prefix, ".p",pvalue_threshold, ".significant.cis.susie.credible.sets.txt"), 
            row.names = FALSE, 
            col.names = TRUE, 
            quote = FALSE, 
            sep = '\t')

# Write significant results filtered to one probe per UniProt to a table
write.table(significant_filtered_probes, 
            file = paste0(results_output, "/", prefix,".p", pvalue_threshold, ".significant.cis.susie.credible.sets.one.probe.per.uniprot.txt"), 
            row.names = FALSE, 
            col.names = TRUE, 
            quote = FALSE, 
            sep = '\t')

# Write all variants from significant credible sets to a table for VEP
write.table(all_variants, 
            file = paste0(variant_output, "/", prefix, ".all.variants.from.significant.",pvalue_threshold,".credible.sets.for.vep.txt"), 
            row.names = FALSE, 
            col.names = FALSE, 
            quote = FALSE, 
            sep = '\t')

# Write all variants from significant credible sets in GTEx format to file
write.table(all_variants_gtex, 
            file = paste0(variant_output, "/", prefix, ".all.variants.from.significant.",pvalue_threshold,".credible.sets.for.gtex.txt"), 
            row.names = FALSE, 
            col.names = FALSE, 
            quote = FALSE, 
            sep = '\t')

# Write all lead variants from significant credible sets to a table for TOPLD -- in chunks of 999 variants bc this is maximum TOPLD API can take
# Split leads into chunks of 999 variants
chunk_size <- 999
num_chunks <- ceiling(nrow(leads) / chunk_size)

for (i in 1:num_chunks) {
  start_index <- (i - 1) * chunk_size + 1
  end_index <- min(i * chunk_size, nrow(leads))
  chunk <- leads[start_index:end_index, , drop = FALSE]
  
  # Write each chunk to a separate file
  write.table(chunk, 
              file = paste0(variant_output, "/", prefix,".lead.variants.from.significant.credible.sets.for.topld_", i, '.txt'), 
              row.names = FALSE, 
              col.names = FALSE, 
              quote = FALSE, 
              sep = '\t')
}



### SUMMARY STATS FOR ALL RESULTS ###
print(paste("Total counts (unfiltered for significance)", sep = ""))

# Print the total number of credible sets.
print(paste("    Credible sets =", length(unique(dat$cs_id)), sep = " "))

# Print the total number of credible sets with just one variant. 
print(paste("    Credible sets with 1 variant =", length(unique(dat$cs_id[dat$variants_per_credible_set == 1])), sep = " "))

# Print the total number of probes with any credible set. 
print(paste("    Probes with a credible set =", length(unique(dat$SeqId_Soma)), sep = " "))

# Print the number of distinct UniProt IDs with a credible set.
print(paste("    UniProt IDs with a credible set =", length(unique(dat$UniProt)), sep = " "))


### SUMMARY STATS FOR SIGNIFICANT RESULTS ###
print(paste("Counts filtered to significant credible sets (containing at least one variant with pvalue <", pvalue_threshold, "):", sep = ""))

# Print the number of credible sets with a significant variant (pval_nominal<significance_threshold)
print(paste("    Credible sets =", length(unique(significant$cs_id)), sep = " "))

# Print the number of significant credible sets with just one variant. 
print(paste("    Credible sets with 1 variant =", length(unique(significant$cs_id[significant$variants_per_credible_set == 1])), sep = " "))

# Print the number of distinct probe IDs with a significant credible set (contains at least one variant with pval_nominal<significance_threshold)
print(paste("    Probes with a credible set =", length(unique(significant$SeqId_Soma)), sep = " "))

# Print the number of distinct UniProt IDs with a significant credible set (contains at least one variant with pval_nominal<significance_threshold)
print(paste("    UniProt IDs with a credible set =", length(unique(significant$UniProt)), sep = " "))



### SUMMARY STATS FOR SIGNIFICANT RESULTS FILTERED TO ONE PROBE PER UNIPROT ID ###
print(paste("Counts filtered to significant credible sets (containing at least one variant with pvalue <", pvalue_threshold, ") AND one probe per UniProt:", sep = ""))

# Print the number of credible sets with a significant variant (pval_nominal<significance_threshold)
print(paste("    Credible sets =", length(unique(significant_filtered_probes$cs_id)), sep = " "))

# Print the number of significant credible sets with just one variant. 
print(paste("    Credible sets with 1 variant =", length(unique(significant_filtered_probes$cs_id[significant_filtered_probes$variants_per_credible_set == 1])), sep = " "))

# Print the number of distinct probe IDs with a significant credible set (contains at least one variant with pval_nominal<significance_threshold)
print(paste("    Probes with a credible set =", length(unique(significant_filtered_probes$SeqId_Soma)), sep = " "))

# Print the number of distinct UniProt IDs with a significant credible set (contains at least one variant with pval_nominal<significance_threshold)
print(paste("    UniProt IDs with a credible set =", length(unique(significant_filtered_probes$UniProt)), sep = " "))