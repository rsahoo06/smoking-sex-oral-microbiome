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

#add a column to denote the different Groups 
female_smokers$Group<-"Female smoker"
male_smokers$Group<-"Male smoker"
female_nonsmokers$Group<-"Female nonsmoker"
male_nonsmokers$Group<-"Male nonsmoker"

# this the clean metadata dataframes combined into 1 data frame 
metadata<-rbind(female_smokers,male_smokers,female_nonsmokers,male_nonsmokers)


# load beta diversity table
beta <- as.matrix(read.table("results/qiime/core-metrics/weighted_unifrac_distance_matrix/distance-matrix.tsv", 
                             sep = "\t",
                             header=T,
                             row = 1, 
                             as.is = T, 
                             check.names = F))

# load packages 
library(ape)
library(vegan)
library(ggplot2)
library(ggpubr)

# PCOA 
 
PCOA <- data.frame(pcoa(beta)$vectors)

new_names <- rep("", ncol(PCOA))

for(i in 1:ncol(PCOA)){ 
  new_names[i] <- paste ("PC",i,sep="")
  }

names (PCOA) <- new_names

PCOA$SampleID <- rownames(PCOA)

metadata$SampleID <- rownames(metadata)

PCOA <- merge(PCOA, metadata, by = "SampleID")

### PCOA PLOTS 

# plot with different smoking group scale shapes and fully subsetted ellipses  

ggplot(PCOA) + 
  geom_point(size = 2, aes(x = PC1, y = PC2, shape = SMOKER, color = Group)) + 
  stat_ellipse(alpha = 0.3, geom="polygon", linetype="blank", aes(x= PC1, y= PC2, fill = Group)) + 
  theme_classic() + 
  theme(text=element_text(size=16,  family="Times New Roman")) + 
  theme(legend.position = "bottom") +
  scale_fill_manual(values=c("#FF80C7", "#9E1763", "#239CFF","#0D4777")) + 
  scale_shape_manual(values = c(20, 8)) + 
  scale_color_manual(values=c("#FF80C7", "#9E1763", "#239CFF","#0D4777"))

ggsave("results/figures/weighted_unifrac_pcoa.png")


# plot with only smoking subsetted 

ggplot(PCOA) + 
  geom_point(size = 2, aes(x = PC1, y = PC2, shape = SMOKER, color = SMOKER)) + 
  stat_ellipse(alpha = 0.3, geom="polygon", linetype="blank", aes(x= PC1, y= PC2, fill = SMOKER)) + 
  theme_classic() + 
  theme(text=element_text(size=16,  family="Times New Roman")) + 
  theme(legend.position = "bottom") +
  scale_fill_manual(values=c("#FF80C7","#0D4777")) + 
  scale_shape_manual(values = c(20, 8)) + 
  scale_color_manual(values=c("#FF80C7","#0D4777"))

ggsave("results/figures/weighted_unifrac_pcoa.png")

# plot with gendered scales and elipses

ggplot(PCOA) + 
  geom_point(size = 2, aes(x = PC1, y = PC2, shape = SEX, color = Group)) + 
  stat_ellipse(alpha = 0.3, geom="polygon", linetype="blank", aes(x= PC1, y= PC2, fill = SEX)) + 
  theme_classic() + 
  theme(text=element_text(size=16,  family="Times New Roman")) + 
  theme(legend.position = "bottom") +
  scale_fill_manual(values=c("#FF80C7","#0D4777")) + 
  scale_shape_manual(values = c(20, 8)) + 
  scale_color_manual(values=c("#FF80C7", "#9E1763", "#239CFF","#0D4777"))

ggsave("results/figures/weighted_unifrac_pcoa.png")


citation(ggplot2)
