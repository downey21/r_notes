
# -*- coding: utf-8 -*-

# dplyr 1.2.1

rm(list = ls())

suppressPackageStartupMessages({
    library(dplyr)
    library(tidyr) # for billboard dataset
    library(stringr) # for stringr::str_replace
})

utils::packageVersion("dplyr")

dim(starwars) # starwars is in dplyr
starwars

# dplyr::glimpse
starwars %>% dplyr::glimpse()

# dplyr::near
sqrt(3)^2 == 3
dplyr::near(sqrt(3)^2, 3)

# dplyr::filter
starwars %>%
    dplyr::filter(skin_color == "light", eye_color == "brown")

starwars %>%
    dplyr::filter(skin_color == "light" & eye_color == "brown") # same

starwars[starwars$skin_color == "light" & starwars$eye_color == "brown", ] # same

base::subset(starwars, skin_color == "light" & eye_color == "brown") # same

starwars[which(starwars$skin_color == "light" & starwars$eye_color == "brown"), , drop = FALSE] # same

starwars %>%
    dplyr::filter(row_number() == 1)

starwars %>%
    dplyr::filter(row_number() == n())

starwars %>%
    dplyr::filter(between(row_number(), 2, 5))

# dplyr::arrange
starwars %>%
    dplyr::arrange(height, mass) # first is priority

starwars %>%
    dplyr::arrange(mass, height) # different

starwars[order(starwars$mass, starwars$height), ] # same

starwars %>%
    dplyr::arrange(desc(height)) # desc(): descending order

starwars[order(starwars$height, decreasing = TRUE), ] # same
starwars[order(-starwars$height), ] # same

# dplyr::slice
starwars %>%
    dplyr::slice(5:10)

starwars %>%
    dplyr::slice_head(n = 3)

starwars %>%
    dplyr::slice_head() # default is n = 1

starwars %>%
    dplyr::slice(-(2:n())) # same

starwars %>%
    dplyr::slice_tail()

starwars %>%
    dplyr::slice(n()) # same

starwars %>%
    dplyr::slice_sample(n = 5)

starwars %>%
    dplyr::slice_sample(prop = 0.1)

starwars %>%
    dplyr::filter(!is.na(height)) %>%
    dplyr::slice_max(height, n = 3)

starwars %>%
    dplyr::filter(!is.na(height)) %>%
    dplyr::slice_min(height, n = 3)

# dplyr::select
starwars %>% dplyr::select(name, height)
starwars[c("name", "height")] # same
base::subset(starwars, select = c(name, height)) # same

# Select all columns between hair_color and eye_color
starwars %>%
    dplyr::select(hair_color:eye_color)

# Select all columns except those from hair_color to eye_color
starwars %>%
    dplyr::select(!(hair_color:eye_color))

# Select all columns ending with color
starwars %>%
    dplyr::select(ends_with("color"))

# Select all columns starting with h
starwars %>%
    dplyr::select(starts_with("h"))

starwars[stringr::str_subset(names(starwars), "^h")] # same

# Both
starwars %>%
    dplyr::select(starts_with("h") | ends_with("color"))

starwars %>%
    dplyr::select(!starts_with("h") & ends_with("color"))

# Select all columns containing _
starwars %>%
    dplyr::select(contains("_"))

# Select all columns using regular expression
starwars %>%
    dplyr::select(matches("^(hair)"))

starwars %>%
    dplyr::select(starts_with("hair")) # same

# Select with num_range()
billboard %>% select(starts_with("wk"))
billboard %>% select(num_range("wk", seq(1, 5, by = 2)))

# Select columns with variable (any_of is useful)
target_any <- c("height", "mass", "kkk")

# starwars %>%
#     dplyr::select(target_any) # warning

starwars %>%
    dplyr::select(any_of(target_any)) # no warning

# Select with where
starwars %>%
    dplyr::select(where(is.numeric))

base::Filter(is.numeric, starwars) # same

starwars %>%
    dplyr::select(where(~ is.numeric(.x))) # same

starwars %>%
    dplyr::select(where(function(x) is.numeric(x))) # same

starwars %>%
    dplyr::select(where(~ is.numeric(.x) && mean(.x, na.rm = TRUE) > 100))

# Select columns with changed name
starwars %>%
    dplyr::select(homeworld)

starwars %>%
    dplyr::select(home_world = homeworld)

# Select all columns
starwars %>%
    dplyr::select(everything())

# Select last columns
starwars %>%
    dplyr::select(last_col())

starwars %>%
    dplyr::select(last_col(1))

height <- 5
starwars %>%
    dplyr::select(height)

starwars %>%
    dplyr::select(identity(height))

# dplyr::distinct
starwars %>% dplyr::distinct(eye_color)
base::unique(starwars["eye_color"]) # same

# dplyr::pull
starwars %>% dplyr::pull(2)
starwars %>% dplyr::pull(height)
starwars %>% dplyr::pull("height")

starwars[[1]] # numeric
starwars$height # numeric
starwars["height"] # tibble

# dplyr::relocate
starwars %>%
    dplyr::relocate(sex:homeworld, .before = height)

# to front
starwars %>% dplyr::relocate(sex, gender)
starwars[base::union(c("sex", "gender"), names(starwars))] # same

# to back
starwars %>% dplyr::relocate(sex, gender, .after = last_col())
to_back <- c("sex", "gender")
starwars[c(base::setdiff(names(starwars), to_back), to_back)] # same

# dplyr::rename, rename_with
starwars %>%
    dplyr::rename(home_world = homeworld)

starwars2 <- starwars
colnames(starwars2)
names(starwars2)[1] <- "aaaaaaaa"
colnames(starwars2)

names(starwars2)[names(starwars2) == "height"] <- "bbbbbbbb"
colnames(starwars2)

starwars2 %>% dplyr::rename_with(toupper) %>% colnames()
stats::setNames(starwars2, toupper(names(starwars2))) %>% colnames()

colnames(starwars2)
starwars2 %>%
    dplyr::rename_with(~ stringr::str_replace(.x, "_", "____")) %>%
    colnames()

# dplyr::mutate, transmute
starwars %>%
    dplyr::mutate(height_m = height / 100)

starwars %>%
    dplyr::mutate(height_m = height / 100) %>%
    dplyr::select(height_m, height, everything())

starwars %>%
    dplyr::mutate(
        height_m = height / 100,
        BMI = mass / (height_m^2)
    ) %>%
    dplyr::select(BMI, everything())

# transmute() is superseded (dplyr 1.1.0): use mutate(.keep = "none") instead
starwars %>%
    dplyr::transmute(
        height_m = height / 100,
        BMI = mass / (height_m^2)
    )

starwars %>%
    dplyr::mutate(
        height_m = height / 100,
        BMI = mass / (height_m^2),
        .keep = "none"
    ) # same

# recreate starwars2 so that this part runs on its own
starwars2 <- starwars %>% dplyr::rename(aaaaaaaa = name, bbbbbbbb = height)
starwars2$BMI <- starwars2$mass / (starwars2$bbbbbbbb / 100)^2
starwars2["BMI"]

base::transform(starwars2, ccccccc = bbbbbbbb  / 100)

# dplyr::summarise
starwars %>%
    dplyr::summarise(
        height = mean(height, na.rm = TRUE),
        mass = mean(mass, na.rm = TRUE),
        number_of_rows = n()
    )

# dplyr::group_by
# grouping doesn't change how the data looks
dplyr::group_by(starwars, sex)
dplyr::group_by(starwars, sex = as.factor(sex))
dplyr::group_by(starwars, height_binned = cut(height, 3))

starwars %>%
    dplyr::filter(!is.na(height)) %>%
    dplyr::group_by(height_binned = cut(height, 3)) %>%
    dplyr::summarise(mean_of_height = mean(height, na.rm = TRUE))

starwars %>%
    dplyr::filter(!is.na(height)) %>%
    dplyr::group_by(sex, height_binned = cut(height, 3)) %>%
    dplyr::summarise(mean_of_height = mean(height, na.rm = TRUE), .groups = "drop")
# .groups: "drop_last" (default, peels off the last group), "drop", "keep"

# dplyr::count
starwars %>% dplyr::count(sex)

# be careful with factor type
starwars %>%
    dplyr::mutate(sex = factor(sex, levels = c(unique(sex), "kkkk"))) %>%
    dplyr::count(sex)

starwars %>%
    dplyr::mutate(sex = factor(sex, levels = c(unique(sex), "kkkk"))) %>%
    dplyr::count(sex, .drop = FALSE)

starwars %>%
    dplyr::mutate(sex = factor(sex, levels = c(unique(sex), "kkkk"))) %>%
    dplyr::count(sex, .drop = TRUE)

starwars %>% dplyr::count(species, sort = TRUE)
starwars %>% dplyr::count(sex, gender, sort = TRUE)

# dplyr::tally
starwars %>% dplyr::tally()

# be careful with factor type
starwars %>%
    dplyr::mutate(sex = factor(sex, levels = c(unique(sex), "kkkk"))) %>%
    dplyr::group_by(sex) %>%
    dplyr::tally()

starwars %>%
    dplyr::mutate(sex = factor(sex, levels = c(unique(sex), "kkkk"))) %>%
    dplyr::group_by(sex, .drop = FALSE) %>%
    dplyr::tally()

starwars %>%
    dplyr::mutate(sex = factor(sex, levels = c(unique(sex), "kkkk"))) %>%
    dplyr::group_by(sex, .drop = FALSE) %>%
    dplyr::tally(sort = TRUE)

# across
# same function on multiple columns
# or multiple functions on multiple columns
starwars %>%
    dplyr::select(height, mass) %>%
    dplyr::mutate(across(c(height, mass), function(x) x * 100))

starwars %>%
    dplyr::select(height, mass) %>%
    dplyr::mutate(across(c(height, mass), ~ .x * 100))

starwars %>%
    dplyr::summarise(across(where(is.numeric), \(x) mean(x, na.rm = TRUE)))

# quasiquotation syntax (legacy, still works)
# Modern alternatives are shown right after each example:
#   !!sym(var)     -> .data[[var]]
#   !!!syms(vars)  -> all_of(vars)
#   !!name :=      -> "{name}" :=
old_name <- "mass"
new_name <- "weight"

starwars %>%
    dplyr::rename(!!new_name := !!sym(old_name)) %>%
    select(name, !!sym(new_name))

starwars %>%
    dplyr::rename("{new_name}" := all_of(old_name)) %>%
    dplyr::select(name, all_of(new_name)) # same (modern)

target_any <- c("height", "mass", "kkk")

starwars %>%
    dplyr::select(any_of(target_any)) # no warning

# starwars %>%
#     dplyr::select(!!!syms(target_any)) # error

target_cols <- c("height", "mass")

starwars %>%
    dplyr::select(!!!syms(target_cols))

starwars %>%
    dplyr::select(all_of(target_cols)) # same (modern); errors if any column is missing, any_of() doesn't

new_var <- "height_cm"

starwars %>%
    dplyr::mutate(!!new_var := height * 1) %>%
    dplyr::select(name, height, !!sym(new_var))

starwars %>%
    dplyr::mutate("{new_var}" := height * 1) %>%
    dplyr::select(name, height, all_of(new_var)) # same (modern)

var <- "mass"

starwars %>%
    dplyr::filter(!!sym(var) > 100) %>%
    dplyr::select(name, !!sym(var))

starwars %>%
    dplyr::filter(.data[[var]] > 100) %>%
    dplyr::select(name, all_of(var)) # same (modern)

target_col <- "eye_color"

starwars %>%
    dplyr::distinct(!!sym(target_col))

starwars %>%
    dplyr::distinct(.data[[target_col]]) # same (modern)

# Embracing {{ }}: pass column names (unquoted) into your own function
mean_by <- function(data, group_var, value_var) {
    data %>%
        dplyr::group_by({{ group_var }}) %>%
        dplyr::summarise(mean = mean({{ value_var }}, na.rm = TRUE), .groups = "drop")
}
mean_by(starwars, sex, height)

# Use a column name for the output, too
mean_by2 <- function(data, group_var, value_var) {
    data %>%
        dplyr::summarise(
            "mean_{{ value_var }}" := mean({{ value_var }}, na.rm = TRUE),
            .by = {{ group_var }}
        )
}
mean_by2(starwars, sex, mass)

# =============================================================================
# Modern dplyr (1.1+ / 1.2)
# =============================================================================

# Native pipe |> (R >= 4.1) vs magrittr %>%
# - |> is built into R: no package needed, slightly faster
# - placeholder: %>% uses `.` (anywhere), |> uses `_` (R >= 4.2, named argument only)
starwars %>% stats::lm(mass ~ height, data = .)
starwars |> stats::lm(mass ~ height, data = _) # same

# .by: per-operation grouping (no group_by() / ungroup() needed, result is never grouped)
starwars %>%
    dplyr::group_by(sex) %>%
    dplyr::summarise(mean_height = mean(height, na.rm = TRUE))

starwars |>
    dplyr::summarise(mean_height = mean(height, na.rm = TRUE), .by = sex) # same (keeps original order of groups)

starwars |>
    dplyr::summarise(n = dplyr::n(), .by = c(sex, gender))

starwars |>
    dplyr::mutate(height_rank = dplyr::min_rank(dplyr::desc(height)), .by = species) |>
    dplyr::select(name, species, height, height_rank)

starwars |>
    dplyr::slice_max(height, n = 1, by = sex) |>
    dplyr::select(name, sex, height)

# filter_out() (1.2.0): specify rows to DROP
# filter() drops NA rows silently, filter_out() keeps them
starwars |> dplyr::filter(mass < 1000) |> nrow() # NA mass rows are dropped too
starwars |> dplyr::filter_out(mass >= 1000) |> nrow() # NA mass rows are kept
starwars |> dplyr::filter(mass < 1000 | is.na(mass)) |> nrow() # same as filter_out()

# when_any() / when_all() (1.2.0): comma-separated conditions combined with | / &
starwars |>
    dplyr::filter(dplyr::when_any(
        species == "Droid",
        height > 220,
        mass > 130
    )) |>
    dplyr::select(name, species, height, mass)

starwars |>
    dplyr::filter((species == "Droid") | (height > 220) | (mass > 130)) |>
    dplyr::select(name, species, height, mass) # same

starwars |>
    dplyr::filter_out(dplyr::when_all(sex == "male", height > 180)) |>
    nrow()

# case_when(): new vector from logical conditions
starwars |>
    dplyr::mutate(
        size = dplyr::case_when(
            height < 100 ~ "small",
            height < 180 ~ "medium",
            height >= 180 ~ "large",
            .default = "unknown" # instead of TRUE ~ "unknown"
        )
    ) |>
    dplyr::count(size)

# .unmatched = "error": error if a row matches no condition (safer than .default)
try(
    starwars |>
        dplyr::mutate(size = dplyr::case_when(height < 100 ~ "small", height >= 100 ~ "large", .unmatched = "error"))
) # error: NA height doesn't match

# replace_when() (1.2.0): update SOME values of an existing vector by condition
starwars |>
    dplyr::mutate(height = dplyr::replace_when(height, name == "Yoda" ~ 70, is.na(height) ~ 0)) |>
    dplyr::select(name, height)

# recode_values() (1.2.0): map ALL old values to new values (replaces case_match() / recode())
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

# with a lookup table
lookup <- tibble::tribble(
    ~from,       ~to,
    "masculine", "M",
    "feminine",  "F"
)
starwars |>
    dplyr::mutate(gender2 = dplyr::recode_values(gender, from = lookup$from, to = lookup$to)) |>
    dplyr::count(gender, gender2)

# replace_values() (1.2.0): map SOME values, keep the rest as they are
starwars |>
    dplyr::mutate(hair_color = dplyr::replace_values(hair_color, "none" ~ NA, "brown, grey" ~ "brown")) |>
    dplyr::count(hair_color)

# if_any() / if_all(): across() for filter()
starwars |>
    dplyr::filter(dplyr::if_any(c(height, mass), is.na)) |>
    dplyr::select(name, height, mass)

starwars |>
    dplyr::filter(dplyr::if_all(where(is.numeric), \(x) !is.na(x))) |>
    nrow()

# across(.names =): control output column names
starwars |>
    dplyr::summarise(
        dplyr::across(c(height, mass), list(mean = \(x) mean(x, na.rm = TRUE), sd = \(x) sd(x, na.rm = TRUE)), .names = "{.col}_{.fn}"),
        .by = sex
    )

# pick(): select columns inside a data-masking verb (returns a tibble)
starwars |>
    dplyr::mutate(n_missing = rowSums(is.na(dplyr::pick(height, mass, birth_year)))) |>
    dplyr::select(name, height, mass, birth_year, n_missing)

# reframe(): like summarise(), but can return any number of rows per group
starwars |>
    dplyr::reframe(
        prob = c(0.25, 0.5, 0.75),
        height = stats::quantile(height, prob, na.rm = TRUE),
        .by = sex
    )

# mutate(.before / .after / .keep)
starwars |>
    dplyr::mutate(height_m = height / 100, .after = height)

starwars |>
    dplyr::mutate(height_m = height / 100, .keep = "used") # only columns used + new ones

starwars |>
    dplyr::mutate(height_m = height / 100, .keep = "unused") # drop height

# consecutive_id(): id that increments every time the value changes (run-length groups)
tibble::tibble(x = c("a", "a", "b", "b", "a", "c")) |>
    dplyr::mutate(run = dplyr::consecutive_id(x))

# =============================================================================
# Joins with join_by()
# =============================================================================
band_members
band_instruments

band_members |> dplyr::left_join(band_instruments, by = dplyr::join_by(name))
band_members |> dplyr::inner_join(band_instruments, by = dplyr::join_by(name))
band_members |> dplyr::full_join(band_instruments, by = dplyr::join_by(name))
band_members |> dplyr::anti_join(band_instruments, by = dplyr::join_by(name)) # in x but not in y
band_members |> dplyr::semi_join(band_instruments, by = dplyr::join_by(name)) # in x and in y (x columns only)

# different key names
band_instruments2
band_members |> dplyr::left_join(band_instruments2, by = dplyr::join_by(name == artist))
band_members |> dplyr::left_join(band_instruments2, by = c("name" = "artist")) # same (old style)

# safety checks
band_members |>
    dplyr::left_join(band_instruments, by = dplyr::join_by(name), relationship = "one-to-one")

try(
    band_members |>
        dplyr::inner_join(band_instruments, by = dplyr::join_by(name), unmatched = "error")
) # error: some rows of x have no match

# inequality / rolling joins
sales <- tibble::tibble(
    id = c(1, 1, 2),
    sale_date = as.Date(c("2024-01-05", "2024-03-10", "2024-02-01"))
)
promos <- tibble::tibble(
    id = c(1, 1, 2),
    promo_date = as.Date(c("2024-01-01", "2024-03-01", "2024-01-20")),
    promo = c("NewYear", "Spring", "Winter")
)

# all promos that started before the sale
sales |>
    dplyr::left_join(promos, by = dplyr::join_by(id, sale_date >= promo_date))

# only the most recent promo before the sale
sales |>
    dplyr::left_join(promos, by = dplyr::join_by(id, closest(sale_date >= promo_date)))

# =============================================================================
# tidyr: pivot_longer() / pivot_wider()
# =============================================================================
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
