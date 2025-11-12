library(EasyStrata)

# Extract command-line arguments
args <- commandArgs(trailingOnly = TRUE)

# Convert args to named list
arg_list <- as.list(args)

# Extract command-line arguments
args <- commandArgs(trailingOnly = TRUE)

# Extract input arguments by name
file_names_list <- args[1]
output_directory <- args[2]

# Additional arguments
ecf_filename <- args[3]
pathOut <- args[4]
acolIn <- args[5]
acolInClasses <- args[6]
distanceCriterion <- args[7]
pValueCriterion <- args[8]
posLimit <- args[9]
addInfo <- args[10]
stepDown <- args[11]

# Read the file names from the file
file_names <- readLines(file_names_list)

# Remove any leading or trailing whitespace from the file names
file_names <- trimws(file_names)

# Construct the content of the .ecf file
ecf_content <- c(
  paste("#################################################################################################################"),
  paste("##### EasyStrata-script to count loci"),
  paste("##### Jayna - Count significant loci separated by +/- 500kb"),
  paste("##### EasyStrata version"),
  paste("##### Programmer: Thomas Winkler, 2014-09-22"),
  paste("##### Contact: thomas.winkler@klinik.uni-regensburg.de"),
  paste("#################################################################################################################"),
  paste("### Please DEFINE here format and input columns of the following EASYIN files"),
  paste("DEFINE  --pathOut", pathOut),
  paste("         --acolIn", acolIn),
  paste("         --acolInClasses", acolInClasses)
)

# Initialize an empty vector to store the EASYIN lines
file_content <- character(0)

for (fileIn_arg in file_names) {
  # Skip empty lines
  if (fileIn_arg == "") next
  
  # Construct individual EASYIN --fileIn line for each file
  ecf_content <- c(ecf_content, paste0("EASYIN --fileIn ", fileIn_arg))
}

# Add the remaining EasyStrata commands
ecf_content <- c(paste(ecf_content),
  paste("#################################################################################################################"),
  paste("#################################################################################################################"),
  paste("START EASYSTRATA"),
  paste("################"),
  paste("### Independentize results according to physical distance criterion d<500Kb"),
  paste("INDEP    --rcdCriterion PVAL<", pValueCriterion),
  paste(" --colIndep PVAL"),
  paste(" --blnIndepMin 1"),
  paste(" --colInChr chrom"),
  paste(" --colInPos pos"),
  paste(" --numPosLim", posLimit),
  paste(" --blnAddIndepInfo", addInfo),
  paste(" --blnStepDown", stepDown),
  paste("STOP EASYSTRATA"),
  paste("#################################################################################################################"),
  paste("#################################################################################################################")
)


# Define the full path for the .ecf file
ecf_file <- paste(ecf_filename, sep = "")

# Write the content to the .ecf file
writeLines(ecf_content, ecf_file)

# Run EasyStrata with the modified .ecf file
EasyStrata(ecf_file)

# Print the full path of the .ecf file for review
print(ecf_file)
