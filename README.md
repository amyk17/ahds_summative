What methods have been used in the last 10 years as alternatives to antibiotics to combat antimicrobial resistance? 

This project aims to investigate what alternative strategies are being used instead of broad-spectrum antibiotics when treating bacterial infections in order to combat the growing threat of antimicrobial resistance (AMR). Here we will look at papers investigating such methods over the last 10 years to analyse how the field is adapting and changing, and what strategies appear to be the most widely accepted. 


activate the conda using conda activate then activate the conda environment through the environment.yml file by conda activate env_2394435.
The default setting is True on the config.yml file which will run a test batch of 20 files. Set config to false if running all articles. 
To run the pipeline run snakemake --profile . in the terminal 

***mention .gitignore

***ggwordcloud didn't come from conda, had to be installed through CRAN 

•••could also include what the imputs and outputs are for each script// how they link together

00_install_packages.R
Installs R packages that are not apart of the conda-forge envrionment and need to be installed from CRAN. 

01_PMID_derivation.sh
Creates a URL which uses the esearch command of the E-uilities programme to download a list of PubMed ID's (PMID) in a xml format. 

02_download_articles.sh
Uses the efetch command form the E-utilities programme to obtain the abstract and titles of papers to the corresponding PMID from the list produced in the previous script. 

03_check_data.sh
Checking for any duplicated files
Checking that the number of titles, abstracts and publications dates equalled the total number of articles (incliding book articles)
Involved refomratting the batches of xml files so that awk could be used for extraction
43 articles were removed due to missing abstracts - xml batches were imported to the clean directory 

04_parsing_data.R
Imported cleaned batch xml files as a list which were then read and converted into a tibble containing PMID, Publication year, Title, and Abstract.
Tibble is saved as a .rsd file within the clean directory 

05_prep_LDA.R
Tokenises title and abstract relative to each article and creates a tibble of tokenised words along with their corresponding PMID's and Years. Saved as article_search.rds within the data/clean/

06_LDA.R
Perfoms a seeded Latent Dirichelt Allocation (LDA). Sorts the tokenised words into groups of alternative therapies, removes generic words and numbers from allocations. Therapy groups include: Antibiotics, Antisense therapeutics; Antimicrobial peptides; Bacteriophages, CRISPR, Resistance breakers; Vaccinations. 
Will be saved as a tibble, called top_terms.rds,  containing the top 25 words for each therapy category and each word's corresponding beta values from the LDA.

07_data_visualisation.R
Poduces a wordcloud using ggwordcloud from the LDA genrated top terms. The word cloud is catgorised into colours based on the different therapies. Wordcloud will be saved in results/ as therapy_wordcloud.png 