# Run from the repository root (e.g. Rscript scripts/<name>.R)
# charlson <- read.table("data/metadata/Charlson_mapping_file.txt",
#                        header = T,
#                        as.is = T)
charlson_map <- read.delim("data/metadata/Charlson_mapping_file.txt")
# subsetting into male and female
females <- subset(charlson_map, SEX == 'female')
males <- subset(charlson_map, SEX == 'male')

# subset into smokers and nonsmokers 
female_smokers <- subset(females, SMOKER == 'y')

male_smokers <- subset(males, SMOKER == 'y')
female_nonsmokers <- subset(females, SMOKER == 'n')
male_nonsmokers <- subset(males, SMOKER == 'n')

table(charlson_map$SMOKER,charlson_map$SEX)
