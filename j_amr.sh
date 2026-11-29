#!/bin/bash

#SBATCH --account=SSCM040064
#SBATCH --job-name=amr_visualisation
#SBATCH --partition=teach_cpu
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=1
#SBATCH --time=0:30:00
#SBATCH --mem=1500M
#SBATCH --output=./slurm_logs/slurm-%j.out

mkdir -p slurm_logs/

source ~/initConda.sh

conda activate 

conda activate env_2394435

mkdir -p logs/

cd "$SLURM_SUBMIT_DIR"

snakemake --profile . all --unlock