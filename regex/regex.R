
# -*- coding: utf-8 -*-

# Regular expressions in R: base R and stringr 1.6.0

rm(list = ls())

suppressPackageStartupMessages({
    library(dplyr)
    library(tidyr) # for tidyr::separate_wider_regex
    library(stringr)
})

utils::packageVersion("stringr")

x <- c("apple123", "banana", "cherry7", NA)

# ---- Engines ----

# base R: TRE (extended regex) by default, PCRE with perl = TRUE
# stringr: ICU
# fixed = TRUE / stringr::fixed(): no regex, literal matching

# ---- Escaping ----

# a backslash must be escaped in an R string: regex \d is written "\\d"
"\\d"
writeLines("\\d") # what the regex engine sees

# raw string (R >= 4.0): no double escaping
r"(\d+\.\d+)" == "\\d+\\.\\d+"

# special characters: . \ | ( ) [ ] { } ^ $ * + ?
files <- c("a.csv", "b.csv.gz", "csv_note.txt", "dcsv")
grepl(".csv", files) # . is any character, so "dcsv" also matches
grepl("\\.csv", files)
grepl("[.]csv", files) # same
grepl(".csv", files, fixed = TRUE) # same
stringr::str_detect(files, stringr::fixed(".csv")) # same

# escape a string which comes from a variable
stringr::str_escape("IL-2 (human)")

# ---- Detect ----

grepl("\\d", x) # NA -> FALSE
stringr::str_detect(x, "\\d") # NA -> NA

grep("\\d", x) # index
stringr::str_which(x, "\\d") # same

grep("\\d", x, value = TRUE) # value
stringr::str_subset(x, "\\d") # same

stringr::str_count(x, "a")

startsWith("banana", "ba") # no regex
endsWith("banana", "na")

# ---- Character classes ----

s <- "Tel: 010-1234-5678, Name_1\tEnd"

stringr::str_extract_all(s, "\\d+")[[1]] # digit, \\D: not digit
stringr::str_extract_all(s, "\\w+")[[1]] # letter, digit, _ , \\W: opposite
stringr::str_split(s, "\\s+")[[1]] # white space, \\S: opposite
stringr::str_extract_all(s, "[A-Z]")[[1]] # one of
stringr::str_extract_all(s, "[^A-Za-z0-9]")[[1]] # none of

# POSIX classes are used inside []
gsub("[[:punct:]]", "", "a.b,c!d")
gsub("[[:space:]]+", " ", "a   b \t c")
# others: [:alpha:] [:digit:] [:alnum:] [:upper:] [:lower:]

# Korean
stringr::str_extract_all("R 정규 표현식 regex", "[가-힣]+")[[1]]

# ---- Anchors and boundaries ----

genes <- c("CD4", "CD40", "CD8A", "SCD4", "MT-CO1", "MTOR")

grepl("CD4", genes)
grepl("^CD4", genes) # start
grepl("^CD4$", genes) # exact match
grep("^MT-", genes, value = TRUE) # mitochondrial genes, not MTOR

gsub("\\bcat\\b", "dog", "cat concat cat") # \\b: word boundary

# ---- Quantifiers ----

y <- c("ac", "abc", "abbc", "abbbc")

grep("ab?c", y, value = TRUE) # 0 or 1
grep("ab*c", y, value = TRUE) # 0 or more
grep("ab+c", y, value = TRUE) # 1 or more
grep("ab{2}c", y, value = TRUE) # exactly 2
grep("ab{2,}c", y, value = TRUE) # 2 or more
grep("ab{1,2}c", y, value = TRUE) # 1 to 2

# greedy vs. lazy
html <- "<b>bold</b><i>italic</i>"
stringr::str_extract(html, "<.+>") # greedy: as long as possible
stringr::str_extract(html, "<.+?>") # lazy: as short as possible
stringr::str_extract(html, "<[^>]+>") # same

# ---- Alternation, groups and backreferences ----

grepl("^(CD4|CD8A)$", genes)
grepl("^CD4|CD8A$", genes) # different: (^CD4) or (CD8A$)

# \\1, \\2: captured groups
sub("(\\w+) (\\w+)", "\\2 \\1", "hello world")
stringr::str_replace("hello world", "(\\w+) (\\w+)", "\\2 \\1") # same

grep("(.)\\1", c("apple", "banana", "cherry"), value = TRUE) # repeated letter

# (?:...): group without capturing
stringr::str_match("sample_12", "(?:sample|ctrl)_(\\d+)")

# ---- Extract ----

z <- c("a1b22", "c333", "none")

stringr::str_extract(z, "\\d+") # first match, NA if there is no match
stringr::str_extract_all(z, "\\d+") # all matches, list

# base R
regmatches(z, regexpr("\\d+", z)) # caution: elements with no match are dropped
regmatches(z, gregexpr("\\d+", z)) # same as str_extract_all

# str_match: matrix, column 1 is the whole match and the others are groups
dates <- c("2026-12-22", "2025-01-03", "unknown")
stringr::str_match(dates, "(\\d{4})-(\\d{2})-(\\d{2})")
stringr::str_match(dates, "(?<year>\\d{4})-(?<month>\\d{2})")[, "year"] # named group

stringr::str_extract(dates, "(\\d{4})-(\\d{2})", group = 2) # one group only

# position
stringr::str_locate(z, "\\d+")

# ---- Replace, remove and split ----

sub("a", "A", "banana") # first match
stringr::str_replace("banana", "a", "A") # same

gsub("a", "A", "banana") # all matches
stringr::str_replace_all("banana", "a", "A") # same

gsub("\\d", "", "a1b22")
stringr::str_remove_all("a1b22", "\\d") # same

# multiple replacements, applied in order
stringr::str_replace_all("one two", c("one" = "1", "two" = "2"))

# replacement by function
stringr::str_replace_all("a1b22", "\\d+", function(m) as.character(as.numeric(m) * 10))

# change case, perl = TRUE is required for \\U, \\L, \\E
gsub("\\b([a-z])", "\\U\\1", "hello world", perl = TRUE)

gsub("^\\s+|\\s+$", "", "  a  b  ")
trimws("  a  b  ") # same
stringr::str_trim("  a  b  ") # same
stringr::str_squish("  a  b  ") # also reduces inner spaces

strsplit("a, b;c", "[,;]\\s*")[[1]]
stringr::str_split_1("a, b;c", "[,;]\\s*") # same

strsplit("a.b.c", ".")[[1]] # caution: . is any character
strsplit("a.b.c", ".", fixed = TRUE)[[1]]

# ---- Lookaround ----

# match a position without including it in the result
# base R requires perl = TRUE
price <- "apple $30, pear 40kg"

stringr::str_extract(price, "(?<=\\$)\\d+") # lookbehind: after $
stringr::str_extract(price, "\\d+(?=kg)") # lookahead: before kg
regmatches(price, regexpr("\\d+(?=kg)", price, perl = TRUE)) # same

grep("^MT(?!-)", genes, value = TRUE, perl = TRUE) # negative lookahead: MT not followed by -
stringr::str_subset(genes, "(?<!S)CD4") # negative lookbehind: CD4 not after S

# ---- Flags ----

grepl("cd4", genes, ignore.case = TRUE)
stringr::str_detect(genes, stringr::regex("cd4", ignore_case = TRUE)) # same
stringr::str_detect(genes, "(?i)cd4") # same

# multiline: ^ and $ match each line
stringr::str_extract_all("a1\nb2", stringr::regex("^\\w", multiline = TRUE))[[1]]

# dotall: . also matches \n
stringr::str_detect("a\nb", "a.b")
stringr::str_detect("a\nb", stringr::regex("a.b", dotall = TRUE))

# comments: white space and # are ignored in the pattern
phone <- stringr::regex("
    (\\d{3})  # first
    -
    (\\d{4})  # middle
    -
    (\\d{4})  # last
", comments = TRUE)
stringr::str_match("010-1234-5678", phone)

# ---- With data frames ----

df <- tibble::tibble(
    sample = c("P01_CD4_day0", "P01_CD8_day7", "P02_CD4_day14"),
    IL2_mean = 1:3,
    IL2_sd = 4:6
)

df %>%
    dplyr::filter(stringr::str_detect(sample, "CD4"))

df %>%
    dplyr::mutate(day = as.integer(stringr::str_extract(sample, "(?<=day)\\d+")))

df %>%
    dplyr::select(dplyr::matches("_(mean|sd)$"))

df %>%
    dplyr::rename_with(~ stringr::str_remove(.x, "^IL2_"), dplyr::starts_with("IL2_"))

# split a column by regex: named patterns become columns, unnamed ones are dropped
df %>%
    tidyr::separate_wider_regex(
        sample,
        patterns = c(patient = "P\\d+", "_", cell = "[^_]+", "_day", day = "\\d+")
    )

# files by regex (not glob)
list.files(pattern = "\\.R$", recursive = TRUE)
utils::glob2rx("*.csv") # glob to regex

# ---- Common patterns ----

# simple versions, not strict validation
grepl("^[\\w.+-]+@[\\w-]+(\\.[\\w-]+)+$", c("user@example.com", "user@com"), perl = TRUE) # email
grepl("^[+-]?\\d+(\\.\\d+)?$", c("10", "-3.14", "1.", "abc")) # number
grepl("^\\d{4}-(0[1-9]|1[0-2])-(0[1-9]|[12]\\d|3[01])$", c("2026-12-22", "2026-13-01")) # date
sub("\\.[^.]+$", "", "data.v1.csv") # remove the last extension
sub("\\.\\d+$", "", "ENSG00000141510.18") # remove Ensembl version

# View matches in the viewer (interactive)
# stringr::str_view(x, "\\d+")
