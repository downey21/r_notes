# R Notes

A curated collection of essential R code snippets and examples.  
This repository is designed as a quick reference and learning resource for data wrangling, visualization, and analysis in R.

## Overview

This repository includes practical examples and tips for:

- Data manipulation: [`dplyr`](https://dplyr.tidyverse.org/) (incl. modern 1.1+/1.2 usage: `.by`, `join_by()`, `filter_out()`, `case_when()` family) and [`tidyr`](https://tidyr.tidyverse.org/) pivoting
- Regular expressions (`regex`): base R (`grepl()`, `gsub()`, `regmatches()`) and [`stringr`](https://stringr.tidyverse.org/)
- Data visualization:
    - [`ggplot2`](https://ggplot2.tidyverse.org/)
    - [`ggsignif`](https://cran.r-project.org/web/packages/ggsignif/index.html)
    - [`igraph`](https://igraph.org/)
    - Bubble plots and other custom plots
- Dimensionality reduction / embedding (`visualization/embedding`):
    - PCA: [`stats::prcomp`](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/prcomp.html)
    - t-SNE: [`Rtsne`](https://cran.r-project.org/web/packages/Rtsne/index.html)
    - UMAP: [`umap`](https://cran.r-project.org/web/packages/umap/index.html), [`uwot`](https://cran.r-project.org/web/packages/uwot/index.html)

Whether you're a beginner or need a handy reference, this repository is made to help you code efficiently in R.

## Other packages

- [`mclust`](https://cran.r-project.org/web/packages/mclust/index.html)

## Tested with

R 4.6.2, dplyr 1.2.1, tidyr 1.3.2, stringr 1.6.0, ggplot2 4.0.5, ggsignif 0.6.4, igraph 2.3.4, Rtsne 0.17, umap 0.2.10.0, uwot 0.2.5, mclust 6.1.4

```r
install.packages(c(
    "dplyr", "tidyr", "stringr", "forcats", "ggplot2", "ggsignif", "gapminder",
    "igraph", "Rtsne", "umap", "uwot", "mclust"
))
```
