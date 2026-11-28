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

echo "CONDA PREFIX:"
echo "$CONDA_PREFIX"

echo "RSCRIPT LOCATION:"
which Rscript

echo "R LIBRARY PATHS:"
Rscript -e 'print(.libPaths())'

echo "TESTING THIS.PATH:"
Rscript -e 'library(this.path); print(packageVersion("this.path"))'

snakemake --profile .