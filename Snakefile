#Snakefile
configfile: "config.yaml"

##Test settings
test_batch = str(config.get("test_run", False)).lower() == "true"
test_number = 20

rule all: 
    input:
        "logs/slurm_activate.log",
        "logs/00_install_packages.log",
        "logs/01_pmid_derivation.log",
        "logs/02_download_articles.log",
        "logs/03_check_data.log",
        "data/clean/article_information.rds",
        "data/clean/article_search.rds",
        "data/clean/top_terms.rds",
        "results/therapy_wordcloud.png"

rule slurm_activate:
    input:
        "code/README.md"
    output:
        "logs/slurm_activate.log"
    shell:
        """
        sbatch --wait j_amr.sh > logs/slurm_activate.log
        """

rule install_packages:
    input:
        "logs/slurm_activate.log"
    output:
        "logs/00_install_packages.log"
    shell:
        """
        cd code
        Rscript 00_install_rpackages.R > ../logs/00_install_packages.log
        """

rule derive_pmid:
    input: 
        "logs/00_install_packages.log"
    output:
        "logs/01_pmid_derivation.log"
    params: 
        test_run= "TRUE" if test_batch else "FALSE",
        n_test=test_number
    shell:
        """
        cd code
        test_batch={params.test_run} test_number={params.n_test} bash 01_PMID_derivation.sh > ../logs/01_pmid_derivation.log
        """

rule download_articles:
    input:
        "logs/01_pmid_derivation.log"
    output:
        "logs/02_download_articles.log"
    shell:
        """
        cd code
        bash 02_download_articles.sh > ../logs/02_download_articles.log
        """

rule check_data:
    input:
        "logs/02_download_articles.log"
    output:
        "logs/03_check_data.log"
    shell:
        """
        cd code
        bash 03_check_data.sh > ../logs/03_check_data.log
        """

rule parse_data:
    input:
        "logs/03_check_data.log"
    output:
        "data/clean/article_information.rds"
    shell:
        """
        cd code
        Rscript 04_parsing_data.R
        """

rule lda_preparation:
    input:
        "data/clean/article_information.rds"
    output:
        "data/clean/article_search.rds"
    shell:
        """
        cd code
        Rscript 05_prep_LDA.R
        """

rule lda:
    input:
        "data/clean/article_search.rds"
    output:
        "data/clean/top_terms.rds"
    shell:
        """
        cd code
        Rscript 06_LDA.R
        """

rule visualisation:
    input:
        "data/clean/top_terms.rds"
    output:
        "results/therapy_wordcloud.png"
    params:
        test_run= "TRUE" if test_batch else "FALSE",
        n_test=test_number
    shell:
        """
        cd code
        test_batch={params.test_run} test_number={params.n_test} Rscript 07_data_visualisation.R
        """

rule clean:
    shell:"""
    if [ -d results ]; then
        rm -r results  
    else
        echo directory results does not exist
    fi
    if [ -d data/clean ]; then
        rm -r data/clean 
    else
        echo directory clean does not exist
    fi
    if [ -d data/raw ]; then
        rm -r data/raw
    else
        echo directory raw does not exist 
    fi
    if [ -d logs ]; then
        rm -r logs
    else
        echo directory logs does not exist
    fi
    """


