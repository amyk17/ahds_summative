# What methods have been used in the last 10 years as alternatives to antibiotics to combat antimicrobial resistance? 

## Overview:
This project aims to investigate alternatives to broad-spectrum antibiotics for treating bacterial infections to combat the growing threat of antimicrobial resistance (AMR). Papers on such methods, published between 2017 and 2026, were analysed to investigate how the field is adapting and changing, and which strategies are most prominent in ccurrent literature. Articles have been extracted from PubMed and analysed using a seeded Latent Dirichlet Allocation (LDA). An LDA is a probability based model which assigns each topic a probability distribution over words (beta values), based on how frequently they co-occur across documents. A seeded LDA will be used to guide model towards seed words chosen for each pre-defined category. 

Since the dates used are live (2017-2026) the project is rolling and may require further adaptation to remove any new articles that are missing other information that hasn't been accounted for. 

## Running the project:

### Pre-requisites:
Conda must be available 
Requires Snakemake verison 7.26
Requires R version 4.4.3
Internet access is required to access NCBI

### On BP1 (in the project's root directory):
source ~/initConda.sh
conda activate
conda env create -f environment.yml
conda activate env_2394435
snakemake --profile . 

The default setting in config.yaml is test_run=True, which will run a test batch of 20 articles
Setting test_run=False will run all the articles available that match the criteria.  

The pipeline will end with the production of therapy_wordcloud.png located in results/. 
It may take a few minutes from project completion to the appearance of this file within the results directory. 
data/raw and data/clean directories will be created within scripts

.gitignore directory, contains data/, results/, RHistroy, Rdata, slurm_logs, & snakemake directories and files.
Data and results directories are contained in the .gitignore folder to prevent public access.

### Snakefile:
snakemake --profile . runs the whole snakefile.
snakemake clean removes data/raw, data/clean, logs/, & results/ directories and all their contents. 

## Scripts:
### 00_install_packages.R
Installs R packages "this.path", "ggwordcloud", "topicmodels", "tidylda", "XML", "png" & "gridtext". These packages are not apart of conda-forge and therefore had to be downloaded directly from CRAN. 
"this.path", "ggwordcloud", "topicmodels", "tidylda", "XML" are all required for the Rscripts. "png" and "gridtext" are both dependencies for "ggwordcloud" to run. 

### 01_PMID_derivation.sh
Creates a URL which uses the esearch command of the E-uilities programme to download a list of PubMed ID's (PMID) in a xml format to "PMID_amr.xml" in data/raw. 
When test_run=True only the first 20 PMID's are searched for via "$RETMAX"

### 02_download_articles.sh
Uses the efetch command form the E-utilities programme to obtain the abstract and titles of papers to the corresponding PMID from the list produced in the previous script. 
Articles are downloaded as batches of 250 to prevent overloading NCBI and cancelling the request. 

### 03_check_data.sh
Checking for any duplicated files
Checking that the number of titles, abstracts and publications dates equalled the total number of articles (including book articles).
Involved reformatting the batches of xml files so that awk could be used for extraction.
As of a full run on 29/11/2026 43 articles were removed due to missing abstracts - xml batches were imported to the clean directory. 

### 04_parsing_data.R
Imported cleaned batches of xml files as a list and converted into a tibble containing PMID, Publication year, Title, and Abstract.
Tibble saved as article_information.rds in data/clean.
Whole text matching allows multiword terms, suchas "anti-microbial resistance" to be detected.  

### 05_prep_LDA.R
Tokenises title and abstract relative to each article, and combined into 1 column.
Creates a tibble of tokenised words along with corresponding PMID's and Years. 
Saved as article_search.rds within the data/clean/

### 06_LDA.R
Perfoms a seeded LDA, using tidylda. 
Sorts the tokenised words into groups of alternative therapies, removes generic words and numbers from allocations. 
Therapy groups include: Antibodies, Antisense therapeutics; Antimicrobial peptides; Bacteriophages, CRISPR, Resistance breakers; Vaccinations. 
The eta parameter of the LDA is low since its a seeded topic defined allocation.
Saved as a tibble :top_terms.rds in data/cleans
top_terms contains the top 25 words for each therapy category and each word's corresponding beta values from the LDA.

### 07_data_visualisation.R
Poduces a wordcloud using ggwordcloud from the LDA genrated top terms. 
The word cloud is catgorised into colours based on the different therapies assigned in the LDA.
Wordcloud will be saved in results/ as therapy_wordcloud.png 
When test_run=True the wordcloud produced will only contain 5 words for each therapy category, whereas when test_run=False the wordcloud will return 20 words per therapy category. 