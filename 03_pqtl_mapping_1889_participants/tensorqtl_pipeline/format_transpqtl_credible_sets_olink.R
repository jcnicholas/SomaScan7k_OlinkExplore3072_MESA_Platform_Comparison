args <- commandArgs(trailingOnly = TRUE)

DATA_FILE <- args[1]
QTL_FILE <- args[2]
KEY_FILE <- args[3]
PROBES_FILE <- args[4]
output_dir <- args[5]
prefix <- args[6]
pvalue_threshold <- as.numeric(args[7])

print(paste("Input data file is", DATA_FILE, "\n"))
print(paste("Input key file is", KEY_FILE, "\n"))

# Call these variables within R script 
cs<-data.table::fread(DATA_FILE)

# Read in concatenated trans-pQTL summary statistics
qtl<-data.table::fread(QTL_FILE)

# Set the key file with full set of overlapping probe IDs and Uniprot ID 
key<-read.delim(KEY_FILE)

# Read in probes to keep key 
probes_to_keep<-read.delim(PROBES_FILE)

library(dplyr)

# When fine-mapping the trans-pQTL signals, you get both a locus id and a credible set ID. 
# This makes sense because there can be multiple loci per trait when looking in trans. For instance, could be a signal for phenotype X on chr1 and another signal on chr22. 
# Within each signal, there could be multiple credible sets. 
# In this script, I format credible set IDs to the following format: ProbeID_GeneID_locusid_csid

# Make a new phenotype_id column to split up
cs$phenotype_id.1<-cs$phenotype_id

# Split phenotype_id column into probe ID and entrez gene ID in credible sets
cs <- cs %>% tidyr::separate(col=phenotype_id.1, into=c("OlinkID", "Entrez.Gene.Name"),sep="_")

# Slim down the key 
key<-key%>%dplyr::select(OlinkID, UniProt)
key<-key%>%distinct(OlinkID, UniProt, .keep_all = T)

# Merge key with respective credible set dataframes to get UniProt IDs into dataframe
cs<-merge(cs, key)

# Join in trans-pQTL mapping summary statistics for all variants with p<1e-5 
dat<-left_join(cs, qtl, by=c("variant_id"="VARIANT_ID", "phenotype_id"="PHENOTYPE")) #25,829


### FORMATTING TRANS PQTL CREDIBLE SET DATAFRAME ###

# Make a new key column to indicate locus and cs_id per phenotype 
dat$trans_cs_id <- paste0(dat$locus_id, "_", dat$cs_id) # Format == ProbeID_EntrezGeneName_LocusID_CSID

# Get rid of old cs_id column
dat$cs_id<-NULL

# Change trans_cs_id column name to cs_id
colnames(dat)[colnames(dat) == 'trans_cs_id'] <- 'cs_id'


# Format variant IDs from A_POS_REF_ALT to chrA:POS:REF:ALT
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

# Apply the function to the variant_id column to convert variant IDs
dat$variant_id <- sapply(dat$variant_id, convert_variant_id)

# Convert pvalue threshold to numeric value
pvalue_threshold<-as.numeric(paste(pvalue_threshold))


# Create an indicator column to identify significant credible sets
dat <- dat %>%
  group_by(cs_id) %>%
  mutate(
    credible_set_is_significant = any(PVAL < pvalue_threshold), # Create indicator column
    min_pvalue_in_credible_set = min(PVAL)  # Calculate the minimum p-value within each group
  ) %>%
  ungroup()


# Create a new cs_id column where credible set is numbered by significance (for each probe, the credible set containing most significant variant is credible set 1, so on)
dat<-dat %>% group_by(cs_id) %>%
  arrange(cs_id, min_pvalue_in_credible_set)%>%
  mutate(cs_id_new = dense_rank(min_pvalue_in_credible_set))%>% # Create a new cs_id column ordered by significance of the credible set
  ungroup()%>%
  group_by(OlinkID)%>%
  mutate(total_credible_sets_per_probe = n_distinct(cs_id)) # Create a column listing the total number of significant credible sets per probe

dat$cs_id<-NULL

# Make a new cs_id column to name credible sets 
dat<-dat%>%mutate(cs_id = paste(locus_id, cs_id_new, sep = "_"))%>%
  select(cs_id, OlinkID, Entrez.Gene.Name, UniProt, everything())

# Make a column to denote the number of variants per credible set 
dat<-dat%>%group_by(cs_id)%>%
  mutate(variants_per_credible_set = n_distinct(variant_id))

# CREATE VERSION OF DATAFRAME WITH SIGNIFICANT CREDIBLE SETS ONLY
significant<-dat %>%
  filter(credible_set_is_significant == TRUE) %>% # Filter by previously created indicator column
  group_by(OlinkID)%>%
  mutate(total_significant_credible_sets_per_probe = n_distinct(cs_id_new))%>% # create a new column to indicate total number of SIGNIFICANT credible sets per probe
  ungroup() 

# Create a column to indicate the lead variants in each significant credible set
significant <- significant %>%
  group_by(cs_id) %>%
  mutate(
    lead = row_number() == which.min(PVAL)
  ) %>%
  ungroup()

# CREATE VERSION OF DATAFRAME WITH SIGNIFICANT CREDIBLE SETS AND ONE PROBE PER UNIPROT ID ONLY
# These are the significant results for only the credible sets for probes in the selected set (one probe per UniProt ID, chosen for highest correlation to other platform's probe measure)
significant_filtered_probes<-significant %>%
  filter(OlinkID%in%probes_to_keep$OlinkID)


# AMONG ALL SIGNIFICANT CREDIBLE SETS -- Make indicator column that, for each variant, counts the number of proteins significantly associated with that variant. will be used to find trans-pQTL hotspots. 
significant<-significant %>%
  group_by(variant_id) %>%
  mutate(variant_is_associated_with_n_Uniprots = n_distinct(UniProt))%>%
  ungroup()

# AMONG FILTERED SIGNIFICANT CREDIBLE SETS -- Make indicator column that, for each variant, counts the number of proteins significantly associated with that variant. will be used to find trans-pQTL hotspots. 
significant_filtered_probes<-significant_filtered_probes %>%
  group_by(variant_id) %>%
  mutate(variant_is_associated_with_n_Uniprots = n_distinct(UniProt))%>%
  ungroup()

#### MAKE LIST OF ALL VARIANTS IN SIGNIFICANT CREDIBLE SETS FOR VEP ####
all_variants<-significant%>%select(variant_id)%>%
  distinct(variant_id)


#### MAKE LIST OF ALL LEAD VARIANTS IN SIGNIFICANT CREDIBLE SETS FOR TOPLD ####
leads<-significant%>%filter(lead==TRUE)%>%
  select(variant_id)%>%
  distinct(variant_id)

#### Define output directories
results_output<-paste0(output_dir, "/trans/formatted_credible_sets")
variant_output<-paste0(output_dir, "/trans/credible_set_variants_lists")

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



#### GENERATE COUNTS ####

#### AVERAGE VARIANTS/CS ####
## Among all results, calculate mean number of variants per credible set
avg_var_per_cs<-dat%>%
  distinct(cs_id, .keep_all = T)
avg_var_per_cs<-mean(avg_var_per_cs$variants_per_credible_set)

## Among significant results, calculate mean number of variants per credible set
avg_var_per_sig_cs<-significant%>%
  distinct(cs_id, .keep_all = T)
avg_var_per_sig_cs<-mean(avg_var_per_sig_cs$variants_per_credible_set)

avg_var_per_sig_fil_cs<-significant_filtered_probes%>%
  distinct(cs_id, .keep_all = T)
avg_var_per_sig_fil_cs<-mean(avg_var_per_sig_fil_cs$variants_per_credible_set)

#### POS VS. NEGATIVE ####
## Among all significant results, count positive credible sets where lead variant has a positive effect size
pos_effect_sig<-significant%>%
  filter(lead=="TRUE")%>%
  filter(B>0)%>%
  distinct(cs_id)

## Among all significant results, count positive credible sets where lead variant has a positive effect size
neg_effect_sig<-significant%>%
  filter(lead=="TRUE")%>%
  filter(B<0)%>%
  distinct(cs_id)

## Among all significant results, count credible sets where lead variant has a positive effect size
pos_effect_sig_filtered<-significant_filtered_probes%>%
  filter(lead=="TRUE")%>%
  filter(B>0)%>%
  distinct(cs_id)

## Among all significant results, count credible sets where lead variant has a negative effect size
neg_effect_sig_filtered<-significant_filtered_probes%>%
  filter(lead=="TRUE")%>%
  filter(B<0)%>%
  distinct(cs_id)

#### UNIPROTS/PROBES with >1 CS ####
## Among all significant results, count number of uniprot ids with >1 credible sets
uniprot_multiple_cs_sig <- significant %>%
  group_by(UniProt) %>%
  filter(n_distinct(cs_id) >= 2)%>%
  ungroup()

probe_multiple_cs_sig <- significant %>%
  group_by(OlinkID) %>%
  filter(n_distinct(cs_id) >= 2)%>%
  ungroup()

## Among all significant filtered results, count number of probe/uniprot ids with >1 credible sets
uniprot_multiple_cs_sig_fil <- significant_filtered_probes %>%
  group_by(UniProt) %>%
  filter(n_distinct(cs_id) >= 2)%>%
  ungroup()


### COUNT TRANS PQTL HOTSPOT VARIANTS ###

### In ALL significant credible sets ###
hotspot_vars <- significant %>%
  filter(variant_is_associated_with_n_Uniprots>=5)%>%
  summarise(n = n_distinct(variant_id)) %>%
  pull(n)

hotspot_cs <- significant %>%
  filter(variant_is_associated_with_n_Uniprots>=5)%>%
  summarise(n = n_distinct(cs_id)) %>%
  pull(n)

hotspot_prots <- significant %>%
  filter(variant_is_associated_with_n_Uniprots>=5)%>%
  summarise(num_unique_UniProt = n_distinct(UniProt)) %>%
  pull(num_unique_UniProt)


### In filtered significant credible sets ###
hotspot_vars_fil <- significant_filtered_probes %>%
  filter(variant_is_associated_with_n_Uniprots>=5)%>%
  summarise(n = n_distinct(variant_id)) %>%
  pull(n)

hotspot_cs_fil <- significant_filtered_probes %>%
  filter(variant_is_associated_with_n_Uniprots>=5)%>%
  summarise(n = n_distinct(cs_id)) %>%
  pull(n)

hotspot_prots_fil <- significant_filtered_probes %>%
  filter(variant_is_associated_with_n_Uniprots>=5)%>%
  summarise(num_unique_UniProt = n_distinct(UniProt)) %>%
  pull(num_unique_UniProt)



### PRINT SUMMARY STATS FOR ALL RESULTS ###
print(paste("Total counts (unfiltered for significance)", sep = ""))

# Print the total number of credible sets.
print(paste("    Credible sets =", length(unique(dat$cs_id)), sep = " "))

# Print the total number of credible sets with just one variant. 
print(paste("    Credible sets with 1 variant =", length(unique(dat$cs_id[dat$variants_per_credible_set == 1])), sep = " "))

# Print the average number of variants per credible set. 
print(paste("    Average Variants per Credible Set =", avg_var_per_cs, sep = " "))

# Print the total number of probes with any credible set. 
print(paste("    Probes with a credible set =", length(unique(dat$OlinkID)), sep = " "))

# Print the number of distinct UniProt IDs with a credible set.
print(paste("    UniProt IDs with a credible set =", length(unique(dat$UniProt)), sep = " "))




### PRINT SUMMARY STATS FOR SIGNIFICANT RESULTS ###
print(paste("Counts filtered to significant credible sets (containing at least one variant with pvalue <", pvalue_threshold, "):", sep = ""))

# Print the number of credible sets with a significant variant (pval_nominal<significance_threshold)
print(paste("    Credible sets =", length(unique(significant$cs_id)), sep = " "))

# Print the number of significant credible sets with positive effect size
print(paste("    Credible sets with positive effect size =", length(unique(pos_effect_sig$cs_id)), sep = " "))

# Print the number of significant credible sets with negative effect size
print(paste("    Credible sets with negative effect size =", length(unique(neg_effect_sig$cs_id)), sep = " "))

# Print the number of significant credible sets with just one variant. 
print(paste("    Credible sets with 1 variant =", length(unique(significant$cs_id[significant$variants_per_credible_set == 1])), sep = " "))

# Print the average number of variants per credible set. 
print(paste("    Average Variants per Credible Set =", avg_var_per_sig_cs, sep = " "))

# Print the number of distinct probe IDs with a significant credible set (contains at least one variant with pval_nominal<significance_threshold)
print(paste("    Probes with a credible set =", length(unique(significant$OlinkID)), sep = " "))

# Print the number of distinct UniProt IDs with a significant credible set (contains at least one variant with pval_nominal<significance_threshold)
print(paste("    UniProt IDs with a credible set =", length(unique(significant$UniProt)), sep = " "))

# Print the number of distinct UniProt IDs with a significant credible set (contains at least one variant with pval_nominal<significance_threshold)
print(paste("    UniProt IDs with >=2 credible sets =", length(unique(uniprot_multiple_cs_sig$UniProt)), sep = " "))

# Print the number of distinct UniProt IDs with a significant credible set (contains at least one variant with pval_nominal<significance_threshold)
print(paste("    Probe IDs with >=2 credible sets =", length(unique(probe_multiple_cs_sig$OlinkID)), sep = " "))

# Print the number of trans-pQTL hotspot variants
print(paste("    Number of variants associated with >=5 UniProt IDs =", hotspot_vars, sep = " "))

# Print the number of trans-pQTL hotspot credible sets
print(paste("    Number of credible sets containing variants associated with >=5 UniProt IDs =", hotspot_cs, sep = " "))

# Print the number of trans-pQTL hotspot proteins
print(paste("    Number of proteins associated with a trans-pQTL hotspot =", hotspot_prots, sep = " "))


### PRINT SUMMARY STATS FOR SIGNIFICANT RESULTS FILTERED TO ONE PROBE PER UNIPROT ID ###
print(paste("Counts filtered to significant credible sets (containing at least one variant with pvalue <", pvalue_threshold, ") AND one probe per UniProt:", sep = ""))

# Print the number of credible sets with a significant variant (pval_nominal<significance_threshold)
print(paste("    Credible sets =", length(unique(significant_filtered_probes$cs_id)), sep = " "))

# Print the number of significant credible sets with positive effect size
print(paste("    Credible sets with positive effect size =", length(unique(pos_effect_sig_filtered$cs_id)), sep = " "))

# Print the number of significant credible sets with positive effect size
print(paste("    Credible sets with negative effect size =", length(unique(neg_effect_sig_filtered$cs_id)), sep = " "))

# Print the number of significant credible sets with just one variant. 
print(paste("    Credible sets with 1 variant =", length(unique(significant_filtered_probes$cs_id[significant_filtered_probes$variants_per_credible_set == 1])), sep = " "))

# Print the average number of variants per credible set. 
print(paste("    Average Variants per Credible Set =", avg_var_per_sig_fil_cs, sep = " "))

# Print the number of distinct probe IDs with a significant credible set (contains at least one variant with pval_nominal<significance_threshold)
print(paste("    Probes with a credible set =", length(unique(significant_filtered_probes$OlinkID)), sep = " "))

# Print the number of distinct UniProt IDs with a significant credible set (contains at least one variant with pval_nominal<significance_threshold)
print(paste("    Uniprot/Probe IDs with >=2 credible sets =", length(unique(uniprot_multiple_cs_sig_fil$UniProt)), sep = " "))

# Print the number of trans-pQTL hotspot variants
print(paste("    Number of variants associated with >=5 UniProt IDs =", hotspot_vars_fil, sep = " "))

# Print the number of trans-pQTL hotspot credible sets
print(paste("    Number of credible sets containing variants associated with >=5 UniProt IDs =", hotspot_cs_fil, sep = " "))

# Print the number of trans-pQTL hotspot proteins
print(paste("    Number of proteins associated with a trans-pQTL hotspot =", hotspot_prots_fil, sep = " "))
