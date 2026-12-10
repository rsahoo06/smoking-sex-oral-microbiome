# Run from the repository root (e.g. Rscript scripts/<name>.R)
charlson <- read.table("data/metadata/Charlson_mapping_file.txt",
                       comment = "",
                       header = T,
                       sep = "\t",
                       #skip = 1,
                       as.is=T,
                       check.names = F,
                       row = 1)


charlson_map <- read.delim("data/metadata/Charlson_mapping_file.txt",comment = "",
                           header = T,
                           sep = "\t",
                           as.is=T,
                           check.names = F,
                           row = 1) 
# subsetting into male and female
females <- subset(charlson_map, SEX == 'female')
males <- subset(charlson_map, SEX == 'male')

# subset into smokers and nonsmokers 
female_smokers <- subset(females, SMOKER == 'y')
#ID_numbers <- (charlson_map$X.SampleID)
male_smokers <- subset(males, SMOKER == 'y')
female_nonsmokers <- subset(females, SMOKER == 'n')
male_nonsmokers <- subset(males, SMOKER == 'n')


#add a column to denote the different groups 
female_smokers$group<-"female smoker"
male_smokers$group<-"male smoker"
female_nonsmokers$group<-"female nonsmoker"
male_nonsmokers$group<-"male nonsmoker"
# this the clean metadata dataframes combined into 1 daga frame 
meta<-rbind(female_smokers,male_smokers,female_nonsmokers,male_nonsmokers)
# filtered <- data.frame(charlson_map$SMOKER,charlson_map$SEX)
# filtered <- merge(filtered, ID_numbers)
# 
# sink("Subsetted_data")
# female_nonsmokers
# female_smokers
# male_nonsmokers
# male_smokers
# sink()

#install.packages("dplyr")
#library(dplyr)
# read in alpha diversity table 
alpha.diversity <- read.delim("results/qiime/core-metrics/shannon_vector_tsv/alpha-diversity.tsv", row.names = 1, header= T)
alpha <- alpha.diversity
#subsetted_data <- read.delim("Subsetted_data")

ids_keep<-intersect(rownames(alpha),rownames(meta))

meta2<-meta[ids_keep,]

#meta2$names<-row.names(meta2)

#alpha2$names<-row.names(alpha2)
alpha2<-alpha[ids_keep,,  drop =F]

meta3<-cbind(meta2,alpha2)
#metadata <- read.delim("data/metadata/Charlson_mapping_file.txt") # already read it in so doing it again wiil remove filterering 

# find out what the column names are 
#colnames(metadata)
#metadata[,'SEX']
#class(metadata[,'X.SampleID'])
#class(otu)

# load in packages 
#library(dplyr) 
library(ggplot2)
library(hrbrthemes)
hrbrthemes::import_roboto_condensed()
# join the two data frames, use inner_join as intersect 
# between two df with different dimensions
#result <- inner_join(alpha, filtered, by = c("X"))
# turn X (sample ID) into a categorical variable 
#result$X <- factor(result$X) 
# treat X as categorical variable
# ggplot() +
#   geom_boxplot(data = result, aes(x = X, y = shannon, fill = X)) +
#   geom_jitter(data = result, width = 0.2, aes(x = X, y = shannon,
#                                               color = X))
# this did not work and produced a very odd boxplot 

# Boxplot for Shannon diversity subsetted by gender and smoking status
# ggplot is the function name, aes controls the aesthetics. Using fill as the smoking staus 
# allowed us to include another variable but not sure if this is quite correct since 
# we would expect to see some differences between the sexes and also between smokers.
# labs() controls the labels, and jitter should show each individual point but I couldn't get
# that to work right. 
ggplot(meta3, aes(x = SEX, y = shannon, fill = SMOKER)) +
  geom_boxplot() +
  labs(title = "Shannon Diversity by Gender and Smoking Status",
       x = "Sex",
       y = "Shannon Diversity",
       fill = "Smoking Status") +
   geom_jitter() +
    theme_ipsum() + # Arial Narrow
  scale_fill_ipsum() 


  



