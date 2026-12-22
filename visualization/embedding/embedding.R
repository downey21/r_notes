
# -*- coding: utf-8 -*-

# Dimensionality reduction / embedding: PCA, t-SNE, UMAP
# stats (prcomp), Rtsne, umap, uwot

rm(list = ls())

suppressPackageStartupMessages({
    library(dplyr)
    library(ggplot2)
    library(Rtsne)
    library(umap)
    library(uwot)
})

# ggplot2 >= 3.5.2: set_theme() / update_theme() (old names theme_set() / theme_update() still work)
ggplot2::set_theme(theme_classic())
ggplot2::update_theme(
    axis.title = element_text(size = 18),
    plot.title = element_text(size = 19, hjust = 0.5),
    legend.text = element_text(size = 17),
    legend.title = element_text(size = 18),
    axis.line.y = element_blank(),
    axis.line.x = element_blank(),
    panel.background = element_rect(color = "black", linewidth = 1),
    legend.key = element_blank(), # since ggplot2 3.5.0 legend.key inherits panel.background (border)
    axis.text.x = element_text(size = 12),
    axis.text.y = element_text(size = 12)
)

iris_numeric <-
    iris %>%
    dplyr::select(!Species)

iris_label <-
    iris %>%
    dplyr::pull(Species)

# Scale features first (mean 0, sd 1) so that no variable dominates because of its unit
iris_scaled <- scale(iris_numeric)

# Helper: 2-column matrix -> data.frame for ggplot
to_df <- function(m, label = iris_label) {
    m %>%
        as.data.frame() %>%
        stats::setNames(c("V1", "V2")) %>%
        dplyr::mutate(Label = label)
}

# =============================================================================
# PCA (stats::prcomp)
# =============================================================================
# Linear, deterministic. Axes are interpretable (linear combination of variables).
# Global distances are preserved -> good first look, and good pre-processing for t-SNE/UMAP.

result_pca <- stats::prcomp(iris_numeric, center = TRUE, scale. = TRUE) # same as prcomp(iris_scaled)
result_pca
summary(result_pca) # proportion of variance explained

result_pca$x |> head()        # scores (samples in PC space)
result_pca$rotation           # loadings (variables -> PCs)
result_pca$sdev^2             # eigenvalues

# Scree plot: variance explained by each PC
var_explained <-
    tibble::tibble(
        PC = factor(paste0("PC", seq_along(result_pca$sdev)), levels = paste0("PC", seq_along(result_pca$sdev))),
        prop = result_pca$sdev^2 / sum(result_pca$sdev^2)
    ) |>
    dplyr::mutate(cumulative = cumsum(prop))
var_explained

ggplot2::ggplot(var_explained, ggplot2::aes(x = PC, y = prop)) +
    ggplot2::geom_col() +
    ggplot2::geom_line(ggplot2::aes(y = cumulative, group = 1), colour = "red") +
    ggplot2::geom_point(ggplot2::aes(y = cumulative), colour = "red") +
    ggplot2::scale_y_continuous(labels = scales::label_percent()) +
    ggplot2::labs(x = NULL, y = "Variance explained", title = "Scree plot")

# PC1 vs PC2 (put variance explained in the axis labels)
pc_lab <- sprintf("PC%d (%.1f%%)", 1:2, 100 * var_explained$prop[1:2])

result_pca$x[, 1:2] %>%
    to_df() %>%
    ggplot2::ggplot(ggplot2::aes(x = V1, y = V2)) +
    ggplot2::geom_point(ggplot2::aes(color = Label)) +
    ggplot2::labs(x = pc_lab[1], y = pc_lab[2], title = "PCA")

# Biplot: scores + loading arrows
loadings <-
    result_pca$rotation[, 1:2] |>
    as.data.frame() |>
    tibble::rownames_to_column("variable")

arrow_scale <- 3 # arrows are on a different scale from the scores; stretch for readability

result_pca$x[, 1:2] %>%
    to_df() %>%
    ggplot2::ggplot(ggplot2::aes(x = V1, y = V2)) +
    ggplot2::geom_point(ggplot2::aes(color = Label), alpha = 0.6) +
    ggplot2::geom_segment(
        data = loadings,
        ggplot2::aes(x = 0, y = 0, xend = PC1 * arrow_scale, yend = PC2 * arrow_scale),
        arrow = grid::arrow(length = grid::unit(0.2, "cm"))
    ) +
    ggplot2::geom_text(
        data = loadings,
        ggplot2::aes(x = PC1 * arrow_scale * 1.15, y = PC2 * arrow_scale * 1.15, label = variable),
        size = 4
    ) +
    ggplot2::labs(x = pc_lab[1], y = pc_lab[2], title = "PCA biplot")

# base R alternative
# stats::biplot(result_pca)

# Project new data onto the same PCs
predict(result_pca, newdata = iris_numeric[1:5, ])

# =============================================================================
# t-SNE (Rtsne)
# =============================================================================
# Non-linear, stochastic -> set.seed() for reproducibility.
# Preserves local neighbourhoods only: distances between clusters and cluster sizes
# are NOT meaningful. perplexity ~ effective number of neighbours (must be < (n - 1) / 3).
# By default Rtsne() runs PCA first (pca = TRUE, initial_dims = 50).
# iris has a duplicated row -> Rtsne errors unless check_duplicates = FALSE (or remove duplicates).

set.seed(123)
result_tsne <-
    Rtsne::Rtsne(
        iris_scaled,
        dims = 2,
        perplexity = 30,
        check_duplicates = FALSE,
        pca = FALSE # only 4 variables, PCA step is unnecessary
    )

result_tsne$Y %>%
    to_df() %>%
    ggplot2::ggplot(ggplot2::aes(x = V1, y = V2)) +
    ggplot2::geom_point(ggplot2::aes(color = Label)) +
    ggplot2::labs(x = "tSNE1", y = "tSNE2", title = "t-SNE")

# Effect of perplexity
perplexities <- c(5, 15, 30, 45)

tsne_by_perplexity <-
    lapply(perplexities, function(p) {
        set.seed(123)
        Rtsne::Rtsne(iris_scaled, perplexity = p, check_duplicates = FALSE, pca = FALSE)$Y %>%
            to_df() %>%
            dplyr::mutate(perplexity = p)
    }) |>
    dplyr::bind_rows()

ggplot2::ggplot(tsne_by_perplexity, ggplot2::aes(x = V1, y = V2, color = Label)) +
    ggplot2::geom_point(size = 1) +
    ggplot2::facet_wrap(ggplot2::vars(perplexity), scales = "free", labeller = ggplot2::label_both) +
    ggplot2::labs(x = "tSNE1", y = "tSNE2")

# =============================================================================
# UMAP (umap package)
# =============================================================================
# Non-linear like t-SNE, but usually faster and keeps more global structure.
# Main parameters: n_neighbors (local vs global), min_dist (how tightly points are packed).

result_umap <-
    umap::umap(
        iris_numeric,
        random_state = 123
    )

result_umap$layout %>%
    as.data.frame() %>%
    stats::setNames(c("V1", "V2")) %>%
    dplyr::mutate(Label = iris_label) %>%
    ggplot2::ggplot(., aes(x = V1, y = V2)) +
    geom_point(aes(color = Label))

# Once we have a umap object describing a projection of a dataset into a low-dimensional layout,
# we can project other data onto the same manifold.
predict(result_umap, iris_numeric)

predict(result_umap, iris_numeric) %>%
    as.data.frame() %>%
    stats::setNames(c("V1", "V2")) %>%
    dplyr::mutate(Label = iris_label) %>%
    ggplot2::ggplot(., aes(x = V1, y = V2)) +
    geom_point(aes(color = Label))

# Custom configuration
custom_config <- umap::umap.defaults
custom_config$n_neighbors <- 30
custom_config$min_dist <- 0.5
custom_config$random_state <- 123
umap::umap(iris_numeric, config = custom_config)$layout %>%
    to_df() %>%
    ggplot2::ggplot(ggplot2::aes(x = V1, y = V2)) +
    ggplot2::geom_point(ggplot2::aes(color = Label))

# =============================================================================
# UMAP (uwot package) - faster, widely used (e.g. Seurat::RunUMAP uses uwot)
# =============================================================================

set.seed(123)
result_uwot <-
    uwot::umap(
        iris_scaled,
        n_neighbors = 15,
        min_dist = 0.1,
        metric = "euclidean",
        ret_model = TRUE # keep the model to project new data later
    )

result_uwot$embedding %>%
    to_df() %>%
    ggplot2::ggplot(ggplot2::aes(x = V1, y = V2)) +
    ggplot2::geom_point(ggplot2::aes(color = Label)) +
    ggplot2::labs(x = "UMAP1", y = "UMAP2", title = "UMAP (uwot)")

# Project new data onto the same embedding
# (new data must be scaled with the SAME center/scale as the training data)
new_data <-
    scale(
        iris_numeric[1:5, ],
        center = attr(iris_scaled, "scaled:center"),
        scale = attr(iris_scaled, "scaled:scale")
    )
uwot::umap_transform(new_data, result_uwot)

# Effect of n_neighbors / min_dist
uwot_grid <-
    tidyr::expand_grid(n_neighbors = c(5, 15, 50), min_dist = c(0.01, 0.5))

uwot_by_param <-
    lapply(seq_len(nrow(uwot_grid)), function(i) {
        set.seed(123)
        uwot::umap(
            iris_scaled,
            n_neighbors = uwot_grid$n_neighbors[i],
            min_dist = uwot_grid$min_dist[i]
        ) %>%
            to_df() %>%
            dplyr::mutate(n_neighbors = uwot_grid$n_neighbors[i], min_dist = uwot_grid$min_dist[i])
    }) |>
    dplyr::bind_rows()

ggplot2::ggplot(uwot_by_param, ggplot2::aes(x = V1, y = V2, color = Label)) +
    ggplot2::geom_point(size = 1) +
    ggplot2::facet_grid(
        rows = ggplot2::vars(min_dist),
        cols = ggplot2::vars(n_neighbors),
        scales = "free",
        labeller = ggplot2::label_both
    ) +
    ggplot2::labs(x = "UMAP1", y = "UMAP2")

# =============================================================================
# Compare PCA / t-SNE / UMAP side by side
# =============================================================================
# Typical high-dimensional workflow (e.g. scRNA-seq):
#   scale -> PCA -> keep top PCs (e.g. 10~50) -> t-SNE / UMAP on those PCs

embeddings <-
    dplyr::bind_rows(
        result_pca$x[, 1:2] |> to_df() |> dplyr::mutate(method = "PCA"),
        result_tsne$Y |> to_df() |> dplyr::mutate(method = "t-SNE"),
        result_uwot$embedding |> to_df() |> dplyr::mutate(method = "UMAP")
    ) |>
    dplyr::mutate(method = factor(method, levels = c("PCA", "t-SNE", "UMAP")))

ggplot2::ggplot(embeddings, ggplot2::aes(x = V1, y = V2, color = Label)) +
    ggplot2::geom_point(size = 1.2) +
    ggplot2::facet_wrap(ggplot2::vars(method), scales = "free") +
    ggplot2::labs(x = "Dim 1", y = "Dim 2") +
    ggplot2::theme(legend.position = "bottom")
