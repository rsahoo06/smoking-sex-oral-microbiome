# Sex, Smoking, and the Upper Respiratory Microbiome

Course project for BIOL 3004, University of Minnesota (Spring 2024).

This project asks whether sex and smoking status together shape the microbiome of the oropharynx and nasopharynx. The hypothesis was that female smokers would show distinct diversity and more disease-associated taxa.

**Paper:** [docs/paper.pdf](docs/paper.pdf) · **Poster:** [docs/poster.pdf](docs/poster.pdf)

## Data

The 16S rRNA amplicon data and metadata come from Charlson et al. (2010), *Disordered Microbial Communities in the Upper Respiratory Tract of Cigarette Smokers*. The study has 291 samples from 62 healthy adults. Samples were grouped by sex and smoking status: female smokers, female nonsmokers, male smokers and male nonsmokers.

## Results

| Analysis | Finding |
|---|---|
| Alpha diversity (Shannon) | No significant differences across the sex × smoking groups |
| Beta diversity (weighted UniFrac PCoA) | Smokers cluster apart from nonsmokers |
| Taxonomic composition | Actinobacteria are higher in female smokers. Smokers overall show more Bacteroidetes and fewer Firmicutes. |

The sex-specific hypothesis was not supported. The effect of smoking was clear.

<p align="center">
  <img src="results/figures/shannon_diversity_boxplot.png" width="48%">
  <img src="results/figures/taxa_barplot_phylum.png" width="48%">
</p>

## Repository structure

```
├── data/
│   ├── metadata/      Charlson_mapping_file.txt — sample metadata (SEX, SMOKER, AIRWAYSITE, …)
│   ├── raw/           Charlson.qza — QIIME 2 feature table
│   └── reference/     Greengenes 97% OTU tree (97_otus.qza) and taxonomy (97_otu_taxonomy.txt)
├── scripts/           R analysis scripts, run in numbered order
├── results/
│   ├── qiime/         core-metrics output and alpha rarefaction (.qzv; view at https://view.qiime2.org)
│   ├── figures/       final figures
│   └── tables/        exported tables (created by the steps below)
└── docs/              paper and poster
```

## Reproducing the analysis

### 1. QIIME 2 (2018.11)

Alpha rarefaction was run at a sampling depth of 3,000. `core-metrics-phylogenetic` was run on `data/raw/Charlson.qza` with the `data/reference/97_otus.qza` tree. Its outputs are in `results/qiime/`.

Export the tables the R scripts read:

```bash
qiime tools export --input-path data/raw/Charlson.qza --output-path results/tables
biom convert -i results/tables/feature-table.biom -o results/tables/feature-table.tsv --to-tsv
qiime tools export --input-path results/qiime/core-metrics/weighted_unifrac_distance_matrix.qza \
  --output-path results/qiime/core-metrics/weighted_unifrac_distance_matrix
```

### 2. R

Run the scripts from the repository root. They need `ggplot2`, `dplyr`, `plyr`, `reshape2`, `ggpubr`, `hrbrthemes`, `vegan` and `ape`.

| Script | Purpose |
|---|---|
| `01_subset_metadata.R` | Split the metadata by sex and smoking status |
| `02_alpha_normality_histograms.R` | Check the distribution of Shannon diversity in each group |
| `03_shannon_boxplot.R` | Shannon diversity boxplot and group comparisons |
| `04_weighted_unifrac_pcoa.R` | Weighted UniFrac PCoA |
| `05_add_taxonomy_to_otu.R` | Join the OTU table to the Greengenes taxonomy |
| `06_taxa_barplot.R` | Relative-abundance bar plots by group |

## Authors

Rishika Sahoo, Madison Cocker, Allison Hanka, Ruthvika M., Aastha Shrestha

## Reference

Charlson ES, Chen J, Custers-Allen R, et al. (2010). Disordered microbial communities in the upper respiratory tract of cigarette smokers. *PLoS ONE* 5(12): e15216.
