
# -*- coding: utf-8 -*-

# %%
rm(list = ls())

suppressPackageStartupMessages({
	library(dplyr)
	library(tidyr)
	library(stringr)
})

# %%
dim(starwars)

# %%
starwars |> dplyr::glimpse()

# %%
dplyr::near(sqrt(3)^2, 3)

# %%
starwars |>
	dplyr::filter(
		skin_color == "light" &
		eye_color == "brown"
	)

# %%
starwars |>
	dplyr::filter(
		skin_color == "light" |
		eye_color == "brown"
	)

# %%
starwars |> dplyr::filter(row_number() == 1)

# %%
starwars |> dplyr::filter(row_number() > 1)

# %%
starwars |> dplyr::filter(row_number() == dplyr::n())

# %%
starwars |> dplyr::arrange(height, mass)

# %%
starwars |>
	dplyr::filter(!is.na(height)) |>
	dplyr::arrange(desc(height))

# %%
starwars |> dplyr::select(name, height)

# %%
starwars |> dplyr::select(!(hair_color:eye_color))

# %%
starwars |> dplyr::select(matches("color$"))

# %%
starwars |> dplyr::select(matches("^h"))

# %%
starwars |> dplyr::select(matches("_"))

# %%
target_any <- c("height", "mass", "kkk")
starwars |> dplyr::select(any_of(target_any))

# %%
starwars |> dplyr::distinct(eye_color)

target_col <- "eye_color"
starwars |> dplyr::distinct(.data[[target_col]])

# %%
starwars |> dplyr::pull(2)
starwars |> dplyr::pull(height)
starwars |> dplyr::pull("height")


# %%
starwars |> dplyr::relocate(sex:homeworld, .before = height)

# %%
starwars |> dplyr::relocate(sex, gender)

# %%
starwars |> dplyr::relocate(sex, gender, .after = last_col())

# %%
starwars |> dplyr::rename(home_world = homeworld)

# %%
starwars |>
    dplyr::mutate(
        height_m = height / 100,
        BMI = mass / (height_m^2),
        .keep = "none"
    )

# %%
starwars |>
    dplyr::summarise(
        height = mean(height, na.rm = TRUE),
        mass = mean(mass, na.rm = TRUE),
        number_of_rows = dplyr::n()
    )

# %%
starwars |>
    dplyr::filter(!is.na(height)) |>
    dplyr::group_by(sex, height_binned = cut(height, 3)) |>
    dplyr::summarise(mean_of_height = mean(height, na.rm = TRUE))


# %%
starwars |>
    dplyr::mutate(sex = factor(sex, levels = c(unique(sex), "kkkk"))) |>
    dplyr::count(sex, .drop = FALSE)

# %%
starwars |>
    dplyr::mutate(sex = factor(sex, levels = c(unique(sex), "kkkk"))) |>
    dplyr::group_by(sex, .drop = FALSE) |>
    dplyr::tally()

# %%
new_var <- "height_cm"
starwars %>%
    dplyr::mutate("{new_var}" := height * 1) %>%
    dplyr::select(name, height, any_of(new_var))

# %%
var <- "mass"
starwars %>%
    dplyr::filter(.data[[var]] > 100) %>%
    dplyr::select(name, any_of(var))

# %%
starwars |>
    dplyr::mutate(
        size = dplyr::case_when(
            height < 100 ~ "small",
            height < 180 ~ "medium",
            height >= 180 ~ "large",
            .default = "unknown"
        )
    ) |>
    dplyr::count(size, .drop = FALSE)

# %%
starwars |>
    dplyr::mutate(
        eye = dplyr::recode_values(
            eye_color,
            "blue" ~ "B",
            "brown" ~ "Br",
            c("yellow", "orange") ~ "warm",
            default = "other"
        )
    ) |>
    dplyr::count(eye)

# %%
starwars |>
    dplyr::mutate(hair_color = dplyr::replace_values(hair_color, "none" ~ NA, "brown, grey" ~ "brown")) |>
    dplyr::count(hair_color)

# %%
band_members |> dplyr::left_join(band_instruments, by = dplyr::join_by(name))

# %%
billboard

billboard_long <-
    billboard |>
    tidyr::pivot_longer(
        cols = starts_with("wk"),
        names_to = "week",
        names_prefix = "wk",
        names_transform = list(week = as.integer),
        values_to = "rank",
        values_drop_na = TRUE
    )
billboard_long

billboard_long |>
    dplyr::filter(week <= 3) |>
    tidyr::pivot_wider(
        id_cols = c(artist, track),
        names_from = week,
        names_prefix = "week_",
        values_from = rank
    )
