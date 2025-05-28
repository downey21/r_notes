
# -*- coding: utf-8 -*-

rm(list = ls())

suppressPackageStartupMessages({
    library(mclust)
    library(dplyr)
})

data(diabetes, package = "mclust")

y <- diabetes %>% dplyr::pull(class)
table(y)

x <- diabetes %>% dplyr::select(-class)
head(x)

mclust::clPairs(x, y)

mclust::mclustBIC(x)

plot(mclust::mclustBIC(x))
summary(mclust::mclustBIC(x))

result_BIC <- mclust::mclustBIC(x)
result1 <- mclust::Mclust(x, x = result_BIC)
summary(result1)
summary(result1, parameters = TRUE)

plot(result1, what = "BIC")

plot(result1, what = "classification")
result1$classification
