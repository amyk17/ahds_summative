#!/bin/Rscript
####installing packages from CRAN needed in R that were not available in conda-forge

#make directory for snakemake logs
dir.create("../logs")

##linking CRAN
options(repos= c(CRAN = "https://cloud.r-project.org"))

##setting packages library to env_2394435
my_library <- file.path(Sys.getenv("CONDA_PREFIX"), "lib/R/library")

##using new library
.libPaths(c(my_library, .libPaths()))

##Packages needed for Rscripts
packages <- c("ggwordcloud", "tidylda", "topicmodels", "this.path", "XML", "png", "gridtext")

##identifying packages that have been installed in this library
installed <- rownames(installed.packages(lib.loc = my_library))

##identifying missing packages 
missing <- setdiff(packages, installed)

##installing any missing packages into new library
if(length(missing)){
    install.packages(missing, lib = my_library)
}