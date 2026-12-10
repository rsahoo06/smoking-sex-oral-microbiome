#testing whether there is a normal distribution
females <- subset(charlson_map, SEX == 'female')
female_smokers <- subset(females, SMOKER == 'y')
# Extract row indices from female_smokers
female_smokers_indices <- which(rownames(alpha) %in% rownames(female_smokers))
# Subset alpha using the row indices
female_smokers.ix <- alpha[female_smokers_indices, , drop = FALSE]
# Plot histogram
hist(female_smokers.ix$shannon, xlab='Alpha Diversity', main='Female Smokers')
#this one worked! repeat for the rest of them

#female nonsmokers
females <- subset(charlson_map, SEX == 'female')
female_nonsmokers <- subset(females, SMOKER == 'n')
female_nonsmokers_indices <- which(rownames(alpha) %in% rownames(female_nonsmokers))
female_nonsmokers.ix <- alpha[female_nonsmokers_indices, , drop = FALSE]
hist(female_nonsmokers.ix$shannon, xlab='Alpha Diversity', main='Female Non-Smokers')

#male smokers
males <- subset(charlson_map, SEX == 'male')
male_smokers <- subset(males, SMOKER == 'y')
male_smokers_indices <- which(rownames(alpha) %in% rownames(male_smokers))
male_smokers.ix <- alpha[male_smokers_indices, , drop = FALSE]
hist(male_smokers.ix$shannon, xlab='Alpha Diversity', main='Male Smokers')

#male nonsmokers
males <- subset(charlson_map, SEX == 'male')
male_nonsmokers <- subset(males, SMOKER == 'n')
male_nonsmokers_indices <- which(rownames(alpha) %in% rownames(male_nonsmokers))
male_nonsmokers.ix <- alpha[male_nonsmokers_indices, , drop = FALSE]
hist(male_nonsmokers.ix$shannon, xlab='Alpha Diversity', main='Male Non-Smokers')
