
# -*- coding: utf-8 -*-

# %%
rm(list = ls())

suppressPackageStartupMessages({
	library(dplyr)
	library(ggplot2)
})

# %%
df <- data.frame(
	gp = factor(rep(letters[1:3], each = 10)),
	y = rnorm(30)
)

dt <-
    df |>
    dplyr::group_by(gp) |>
    dplyr::summarise(mean = mean(y), sd = sd(y))

ggplot2::ggplot() +
    ggplot2::geom_point(data = df, ggplot2::aes(x = gp, y = y)) +
    ggplot2::geom_point(data = dt, ggplot2::aes(x = gp, y = mean), color = "blue", size = 3) +
    ggplot2::geom_errorbar(
        data = dt,
        ggplot2::aes(gp, mean, ymin = mean - sd, ymax = mean + sd),
        color = "red",
        width = 0.4
    )

# %%
ggplot2::ggplot(mpg, ggplot2::aes(x = displ, y = hwy)) +
	ggplot2::geom_point() +
	ggplot2::geom_smooth(method = "loess", se = TRUE, span = 0.3) +
	ggplot2::coord_cartesian(xlim = c(1, 10), ylim = c(10, 60), expand = TRUE) +
	ggplot2::geom_vline(xintercept = 5) +
	ggplot2::geom_hline(yintercept = 20) +
	ggplot2::geom_abline(intercept = 0, slope = 1)

# %%
ggplot2::ggplot(mpg, ggplot2::aes(x = class, y = hwy)) +
    ggplot2::geom_boxplot(outlier.shape = NA, fill = "grey", color = "red") +
    ggplot2::geom_jitter(width = 0.2, height = 0.2, color = "black")

# %%
ggplot2::ggplot(mpg, ggplot2::aes(x = class, y = hwy)) +
    ggplot2::geom_boxplot(ggplot2::aes(color = drv))

# %%
ggplot2::ggplot(mpg, ggplot2::aes(x = hwy)) +
    ggplot2::geom_density(adjust = 1)

# %%
ggplot2::ggplot(mpg, ggplot2::aes(x = hwy)) +
    ggplot2::geom_histogram(binwidth = 2)

# %%
ggplot2::ggplot(mpg, ggplot2::aes(x = hwy)) +
    ggplot2::geom_histogram(ggplot2::aes(y = ggplot2::after_stat(density)), binwidth = 2) +
    ggplot2::geom_density(adjust = 1)

# %%
ggplot2::ggplot(mpg, ggplot2::aes(x = displ, y = cty)) +
    ggplot2::geom_point() +
    ggplot2::facet_grid(rows = vars(drv), cols = vars(cyl), scales = "free_y")

# %%
ggplot2::ggplot(mpg, ggplot2::aes(x = displ, y = cty)) +
    ggplot2::geom_point() +
    ggplot2::facet_wrap(vars(drv), ncol = 2)

# %%
mpg |>
    ggplot2::ggplot(ggplot2::aes(x = displ, y = hwy, color = class)) +
    ggplot2::geom_point() +
    ggplot2::labs(
        x = "Displacement (L)",
        y = "Highway MPG",
        color = "Class",
        title = "Fuel economy",
        subtitle = "mpg dataset",
        caption = "Source: ggplot2::mpg"
    )
