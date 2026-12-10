#Adding the taxonomy to the OTU table.
# Run from the repository root (e.g. Rscript scripts/<name>.R)

#Read in OTU table
otu <- read.table("results/tables/feature-table.tsv", comment="", header=TRUE,
                  sep="\t", skip=1, as.is=TRUE, check.names=F, row=1)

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
#Note: The new table will have a slightly different first two lines. 
#Students can either edit the new table to match the old otu format, or
#modify their R code to account for the slight format change. 