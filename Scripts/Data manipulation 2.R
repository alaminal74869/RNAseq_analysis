library (tidyverse) 
library (GEOquery) 
library(ggpubr) 
library(openxlsx) 
library (naniar)
#Import raw counts data
counts_data <- read.csv("data/GSE183947_fpkm.csv")
#get Metadata 
res <- getGEO(GEO = "GSE183947", GSEMatrix = T)
class(res)
head(res)
summary(res)

#metdata

#metadata <- pData(phenoData(res[[1]]))
library(SummarizedExperiment)
metadata <- as.data.frame(colData(res[[1]]))
metadata %>%
  head()

#Sub-set meta data
metadata_subset <- metadata %>%
  select(c(1, 10, 11, 17))
#data pre-prosessing
head (metadata_subset)

main_data <- metadata_subset %>%
  dplyr::rename(tissue = characteristics_ch1, metastasis = characteristics_ch1.1) %>%
  mutate(tissue = gsub("tissue: ", "", tissue))%>%
  mutate(metastasis = gsub("metastasis: ", "", metastasis))
head(main_data)

#Reshaping data

new_counts <- counts_data %>%
  dplyr::rename (Gene = X)
head(new_counts)

raw_data <- new_counts %>%
  pivot_longer(-Gene,
               names_to = "Sample",
               values_to = "fpkm")
head(raw_data)

#Joining data

final_data <- raw_data %>%
  left_join(main_data, by = c("Sample" = "description"))
head(final_data)

#export data

write.csv(final_data, "data/counts_final_GSE183947_data.csv", row.names = F)