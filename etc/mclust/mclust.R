
# -*- coding: utf-8 -*-

# mclust 6.1.4

# %% setup
rm(list = ls())

suppressPackageStartupMessages({
    library(mclust)
    library(dplyr)
})

# %% data
data(diabetes, package = "mclust")

y <- diabetes %>% dplyr::pull(class)
table(y)

x <- diabetes %>% dplyr::select(-class)
head(x)

mclust::clPairs(x, y)

# %% BIC for each model (covariance structure) and number of clusters
# compute once and reuse
result_BIC <- mclust::mclustBIC(x)
result_BIC

plot(result_BIC)
summary(result_BIC)

# %% Mclust
result1 <- mclust::Mclust(x, x = result_BIC)
summary(result1)
summary(result1, parameters = TRUE)

plot(result1, what = "BIC")

plot(result1, what = "classification")
result1$classification

# %% compare with the true labels
table(cluster = result1$classification, class = y)
mclust::adjustedRandIndex(result1$classification, y)

# %% Mclust() can also choose the model by itself (G: candidate numbers of clusters)
result2 <- mclust::Mclust(x, G = 1:5)
summary(result2)
