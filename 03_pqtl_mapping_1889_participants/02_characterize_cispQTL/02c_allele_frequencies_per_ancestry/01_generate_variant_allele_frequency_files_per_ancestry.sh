#!/bin/bash
#SBATCH --job-name make_allele_frequency_files
#SBATCH --ntasks=1
#SBATCH --time=3:00:00
#SBATCH --mem=12g
#SBATCH --mail-type=END
#SBATCH --mail-user=jnicholas@unc.edu # send-to address
#SBATCH --output=logs/allele_freqs_files_%j.log
#SBATCH --error=logs/allele_freqs_files_%j.err

module load plink/1.90b3

# Define directories
input_dir=/proj/raffieldlab/users/jnichol/proteomics/data/mesa/participant_lists/per_ancestry_cluster_n1889
output_dir=/proj/raffieldlab/users/jnichol/proteomics/wgs/mesa/freeze10_allele_frequency_files

# Define number of participants
n_AFR=433
n_AMR=220
n_EAS=267
n_EUR=932
n_ALL=1889

# AFR
plink --bfile /proj/raffieldlab/users/mgillman/data/MESA/wgs/bed/topmed.freeze.10b.allchr.n7872.MESA.pass \
      --a1-allele ${output_dir}/allele_reference_file.txt \
      --keep ${input_dir}/AFR_n${n_AFR}.txt \
      --freq \
      --out ${output_dir}/mesa_freeze10_allele_frequencies_allchr_AFR_${n_AFR}

# AMR
plink --bfile /proj/raffieldlab/users/mgillman/data/MESA/wgs/bed/topmed.freeze.10b.allchr.n7872.MESA.pass \
      --a1-allele ${output_dir}/allele_reference_file.txt \
      --keep ${input_dir}/AMR_n${n_AMR}.txt \
      --freq \
      --out ${output_dir}/mesa_freeze10_allele_frequencies_allchr_AMR_${n_AMR}

# EAS
plink --bfile /proj/raffieldlab/users/mgillman/data/MESA/wgs/bed/topmed.freeze.10b.allchr.n7872.MESA.pass \
      --a1-allele ${output_dir}/allele_reference_file.txt \
      --keep ${input_dir}/EAS_n${n_EAS}.txt \
      --freq \
      --out ${output_dir}/mesa_freeze10_allele_frequencies_allchr_EAS_${n_EAS}

# EUR
plink --bfile /proj/raffieldlab/users/mgillman/data/MESA/wgs/bed/topmed.freeze.10b.allchr.n7872.MESA.pass \
      --a1-allele ${output_dir}/allele_reference_file.txt \
      --keep ${input_dir}/EUR_n${n_EUR}.txt \
      --freq \
      --out ${output_dir}/mesa_freeze10_allele_frequencies_allchr_EUR_${n_EUR}

# ALL
plink --bfile /proj/raffieldlab/users/mgillman/data/MESA/wgs/bed/topmed.freeze.10b.allchr.n7872.MESA.pass \
       --a1-allele ${output_dir}/allele_reference_file.txt \
       --keep ${input_dir}/ALL_n${n_ALL}.txt \
       --freq \
       --out ${output_dir}/mesa_freeze10_allele_frequencies_allchr_all_${n_ALL}
