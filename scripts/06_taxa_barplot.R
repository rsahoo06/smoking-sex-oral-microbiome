# Run from the repository root (e.g. Rscript scripts/<name>.R)
###LOADING IN METADATA AND SUBSETTING ####################################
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
female_smokers$Group<-"Female smoker"
male_smokers$Group<-"Male smoker"
female_nonsmokers$Group<-"Female nonsmoker"
male_nonsmokers$Group<-"Male nonsmoker"
# this the clean metadata dataframes combined into 1 data frame 
meta<-rbind(female_smokers,male_smokers,female_nonsmokers,male_nonsmokers)

#####OTU TABLE########################################
#Read in OTU table

otu <- read.table("results/tables/feature-table.tsv", comment="", header=TRUE,
                  sep="\t", skip=1, as.is=TRUE, check.names=F, row=1)

#####FORMATTING DATA (pg 79)##############################
#samples1 <- colnames(otu)[1:(ncol(otu)-1)]#we already removed taxa in this file 
samples1 <- colnames(otu)#use this instead to get a value with 290 samples called samples1
IDs_Keep <- intersect(samples1, rownames(meta))

meta2 <- meta[IDs_Keep,]#got rid of the single sample we were missing when working on this before!

#Add a column with the row names (OUT_IDs)
otu$OTU_ID <- row.names(otu)


#Read in taxa table
Taxa_info <- read.table("data/reference/97_otu_taxonomy.txt", sep="\t") #  Note that this is using 97_otu_taxonomy.txt not 97_otus.qza
colnames(Taxa_info) <- c("OTU_ID", "Taxa")
#rownames(Taxa_info) <- rownames(otu_with_taxa)

#shared<-intersect(otu,Taxa_info)

#merge the two and keep only entries that are in the OTU table
otu_with_taxa <- merge(otu, Taxa_info)
rownames(otu_with_taxa)<- otu_with_taxa$OTU_ID

#remove the OTU_ID column(which is now at the front of the data frame), but leave the OTU_IDs as rownames

Rows<-dim(otu_with_taxa)[2]
drop_OTU_IDs <- c( 2:(Rows-1), Rows )
otu_with_taxa2 <- otu_with_taxa[ , drop_OTU_IDs]


#Output  OTU table with taxa information
write.table(otu_with_taxa2, "results/tables/Charlson_OTU_with_taxa.tsv", sep="\t", row.names=F)
View(otu_with_taxa2)
####################################################################
#Note: The new table will have a slightly different first two lines. 
#Students can either edit the new table to match the old otu format, or
#modify their R code to account for the slight format change. 

# Importing in the subsetted data 
# charlson <- read.table("data/metadata/Charlson_mapping_file.txt",
# comment = "",
# header = T,
# sep = "\t",
# #skip = 1,
# as.is=T,
# check.names = F,
# row = 1)



# meta2 <-rbind(meta, otu_with_taxa2$Taxa)
#Taxa <- rep(NA, length = 290)
#meta2 <- cbind(meta2, Taxa)
#names <- c(rownames(meta), "Taxa")
#rownames(meta2) <- names
# intersect the otu file with the subsetted metadata
#otu_filt <- intersect(colnames(otu_with_taxa),rownames(meta2))
# otu_filt2 <- cbind(otu_with_taxa2$Taxa, otu_filt)

setdiff(rownames(meta2), colnames(otu)) #all samples are the same!



level = 2
names_split <- array(dim=c(length(otu_with_taxa2$Taxa), level))

otu_names <- as.character(otu_with_taxa2$Taxa)

for (i in 1:length(otu_names)){
  names_split[i,] <- head(strsplit(otu_names[i], "; ", fixed=T)[[1]], n=level)
}

otu_names <- apply(names_split, 1, function(x) paste(x[1:level], sep = "", collapse = ";"))

otu_w_taxa3 <- otu_with_taxa2
otu_w_taxa3$Taxa <- otu_names

sample_no <- ncol(otu_w_taxa3)-1

otu_w_taxa3 <- aggregate(otu_w_taxa3[,1:sample_no], by=list(otu_w_taxa3$Taxa), FUN =sum)
names(otu_w_taxa3)[1] <- "taxonomy"

nrow(otu_w_taxa3)

rownames(otu_w_taxa3) <- otu_w_taxa3$taxonomy
otu_w_taxa3 <- otu_w_taxa3[,!names(otu_w_taxa3) == "taxonomy"]


#######Filtering OTUs and Samples (pg 106)#######################################
otu_w_taxa3[otu_w_taxa3 < sum(colSums(otu_w_taxa3))/1000000] <- 0

otu_w_taxa3[otu_w_taxa3 < 2] <- 0

otu_w_taxa3 <- otu_w_taxa3[rowSums(otu_w_taxa3 > 0) > (0.05*ncol(otu_w_taxa3)),]

####Calciulating relative abundances#############################################
for(i in 1:ncol(otu_w_taxa3)){
  otu_w_taxa3[,i] <- otu_w_taxa3[,i]/sum(otu_w_taxa3[,i])
}

otu_w_taxa3 <- data.frame(t(otu_w_taxa3))

otu_w_taxa3$SampleID <- rownames(otu_w_taxa3) 

otu_backup <- otu_w_taxa3

library(reshape2)
library(plyr)

otu_w_taxa3 <- melt(otu_w_taxa3, id.vars = "SampleID",
                    variable.name = "Taxa",
                    value.name = "RelativeAbundance")

library(ggplot2)

ggplot(otu_w_taxa3, aes(x = SampleID, y = RelativeAbundance, fill = Taxa)) +
  geom_bar(stat = "identity", position = "fill") + 
  scale_x_discrete(labels = NULL) 

# Adding metadata 
otu_filt3 <- otu_backup
otu_filt3 <- melt(otu_filt3,
                  id.vars = "SampleID",
                  variable.name = "Taxa",
                  value.name = "RelativeAbundance")
colnames(meta2)
# only want to keep SEX and SMOKER 
columns_keep <- c("Group", "SEX", "SMOKER")
meta3 <- meta2[,columns_keep]
# merge covariates to sample ids 
meta3$SampleID <- rownames(meta2)
otu_filt3 <- merge(otu_filt3, meta3, by="SampleID")

colors <- c("#ff80c8", "#e87bc8", "#d076c7", "#b871c3", "#a06dbe", 
            "#8768b6", "#6f63ac", "#585da1", "#415694", "#294f86", "#0d4877")

alt <- c("#ff80c8", "#f9758e", "#df785c", "#b87e38", "#898228", 
          "#588132", "#1c7b48", "#007160", "#00646e", "#005777", "#0d4877")

increased_contrast <-c("#ff80c8", "#de5fa5", "#bd3e83", "#9c1662","#9b46a4",
                       "#7c73dc", "#249cff", "#249cff", "#1a7fd0", "#1363a2", "#0d4877")

reversed <- rev(increased_contrast)

increased_contrast2 <- c("#ff80c8", "#e667ad", "#cd4f93", "#b4357a", 
                         "#9c1662", "#8b2673", "#76337e", "#5f3c85", "#464285", 
                         "#2b4680", "#0d4877")
reversed2 <- rev(increased_contrast2)

increased_contrast3 <- c("#ff80c8", "#e667ad", "#b4357a", 
                          "#9c1662", "#8b2673", "#76337e", "#5f3c85", "#464285", 
                          "#2b4680","#24477e", "#0d4877")

c("#9c1662", "#90226f", "#812d79", "#713580", "#5f3c85", 
  "#4c4185", "#394583", "#24477e", "#0d4877")

ggplot(otu_filt3, aes(x = Group, y = RelativeAbundance, fill = Taxa)) +
  geom_bar(stat = "identity", position = "fill") +
  scale_fill_manual(values = increased_contrast3) +  # Add custom colors
  theme_bw() +
  theme(legend.position = "right") +  # Set the legend position
  theme(legend.text = element_text(size = 15)) +
  theme(text = element_text(size = 15, family = "Calibri")) +
  theme(aspect.ratio = 1) +
  # Adjust distance between x-axis labels and plot
  guides(fill = guide_legend(title = "Taxa"))

ggsave("results/figures/taxa_barplot.png", height = 10, width = 6.5, units = "in", dpi = 300)
  
# Merge covariates to sample IDs
otu_filt3 <- merge(otu_filt3, meta3, by = "SampleID")

# Count unique levels of the 'Taxa' variable
taxa_names <- unique(unique(otu_filt3$Taxa))
print(taxa_names)

# Count unique levels of the 'Taxa' variable
taxa_number <- length(unique(otu_filt3$Taxa))
print(taxa_number)
  
#+ 
# legend.text=element_text(size=8)
# axis.text=element_text(size=20))
#