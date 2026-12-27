# Creates mock_ratings.xlsx: fake data with the same structure as the private file.
# All venues, dates, scores and notes are invented.
library(tidyverse)
library(openxlsx)

set.seed(2026)

# neighborhoods (must exist in the `coords` table of the Rmd)
hoods <- c("CC", "Rittenhouse", "Old City", "Chinatown", "Fishtown", "Queen Village",
           "Fairmount", "Bella Vista", "West Philly", "Manayunk", "Ardmore", "Media",
           "Wayne", "Bethlehem", "NYC", "Chicago", "Cape May")

# food words the report looks for in the notes
foods <- list(
  Restaurants = c("pizza", "pasta", "ramen", "burger", "sandwich", "tacos", "sushi",
                  "dumplings", "brunch", "cocktail"),
  Bars        = c("coffee", "latte", "cocktail", "beer", "sandwich", "brunch", "croissant"),
  Bakeries    = c("croissant", "cake", "ice cream", "cinnamon bun", "coffee")
)

# number of fake venues per sheet and their name endings
n_venues <- c(Restaurants = 36, Bars = 18, Bakeries = 18)
kind     <- c(Restaurants = "Diner", Bars = "Cafe", Bakeries = "Bakery")

# one row per venue, with its neighborhood and favorite food
venues <- imap(n_venues, function(n, sheet_name) {
  tibble(sheet = sheet_name,
         Name = sprintf("Mock %s %02d", kind[[sheet_name]], seq_len(n)),
         Neighborhood = sample(rep_len(hoods, n)),
         food = rep_len(foods[[sheet_name]], n))
}) %>%
  bind_rows()

# one visit per venue, plus second visits to some venues
visits <- bind_rows(venues, slice_sample(venues, n = 14)) %>%
  mutate(Date = sample(seq(as.Date("2026-01-03"), as.Date("2026-12-20"), by = "day"), n()),
         visit = row_number())

# add one venue that appears on two sheets
extra <- visits %>%
  filter(Name == "Mock Cafe 01") %>%
  slice(1) %>%
  mutate(sheet = "Bakeries", food = "ice cream", Date = Date + 1, visit = 0L)

# two raters per visit; a few visits are rated by only one of us
entries <- bind_rows(visits, extra) %>%
  crossing(Rater = c("Mike", "Chloe")) %>%
  filter(!(visit %% 11 == 0 & visit > 0 & Rater == if_else(visit %% 2 == 0, "Mike", "Chloe")))

# round to quarter points and keep within 1 to 5
quarter <- function(x) pmin(5, pmax(1, round(x * 4) / 4))

# fake scores and notes
mock <- entries %>%
  mutate(What_You_Had = quarter(rnorm(n(), 3.5, 0.8)),
         Vibe = quarter(rnorm(n(), 3.3, 0.8)),
         Rater_Score = quarter((What_You_Had + Vibe) / 2),
         opinion = case_when(
           Rater_Score >= 3.75 ~ sample(c("great and friendly", "delicious, loved it",
                                          "amazing and cozy", "good, fresh and nice"), n(), TRUE),
           Rater_Score >= 2.75 ~ sample(c("good but a bit slow", "nice but not amazing",
                                          "fine, nothing special", "tasty but noisy"), n(), TRUE),
           TRUE ~ sample(c("bland and disappointing", "not good, too salty",
                           "bad and expensive", "cold and slow"), n(), TRUE)),
         other = if_else(Rater == "Mike", "Chloe", "Mike"),
         extra = sample(c("", "", "", " Would come back.", " {other} picked this place.",
                          " <3", " ❤", " 😋"), n(), TRUE),
         extra = str_replace(extra, fixed("{other}"), other),
         Note = paste0("The ", food, " was ", opinion, ".", extra),
         Date = format(Date, "%m/%d/%Y")) %>%
  arrange(sheet, visit, Rater)

# write one sheet per category
mock %>%
  select(sheet, Name, Date, Neighborhood, Rater, What_You_Had, Vibe, Rater_Score, Note) %>%
  split(.$sheet) %>%
  map(~ select(.x, -sheet)) %>%
  write.xlsx("mock_ratings.xlsx", overwrite = TRUE)
