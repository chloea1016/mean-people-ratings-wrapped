# Mean People's Ratings Wrapped 2026

A year-in-review report of the food ratings that Mike and Chloe logged, mostly around Philadelphia. One R Markdown file reads the ratings from Excel and produces a PDF.

## What the report covers

- Number of venues rated, and places visited more than once
- Monthly activity and rating distributions
- Average ratings by rater, venue category, and standard (Food vs. Vibe), with venue-clustered standard errors
- Neighborhood maps
- Top-five rankings, together and solo
- Word counts, note length, and sentiment (Bing lexicon)
- Biggest disagreements and ratings by food type

## Data structure

The original ratings are private and are not included. You can run the report with the mock data in `mock_ratings.xlsx`, which has the same structure. Everything in it is invented, so the results mean nothing. `make_mock_data.R` regenerates it.

Each workbook has three sheets: `Restaurants`, `Bars`, and `Bakeries`.

Each row is one rating entry by one rater. The report uses these columns:

| Column | Description |
|---|---|
| `Name` | Venue name |
| `Date` | Visit date (`MM/DD/YYYY`) |
| `Neighborhood` | Neighborhood, town, or city |
| `Rater` | `Mike` or `Chloe` |
| `What_You_Had` | Food score (renamed to `Food` in the code) |
| `Vibe` | Atmosphere score |
| `Rater_Score` | Combined Food and Vibe score (renamed to `Overall`) |
| `Note` | Free-text comment |

Scores are on a 1 to 5 scale.

## How to run

1. Put these files in the same folder:
   - `mean_people_ratings_wrapped_2026.Rmd`
   - `mock_ratings.xlsx`

2. Install the packages:

```r
install.packages(c("tidyverse", "readxl", "ggtext", "tidytext", "stopwords", "ragg",
                   "patchwork", "rosm", "raster", "prettymapr", "sf", "maps",
                   "png", "knitr", "rmarkdown"))
```

3. Knit to PDF:

```r
rmarkdown::render("mean_people_ratings_wrapped_2026.Rmd")
```

## Requirements

- A LaTeX installation with XeLaTeX (for example, `tinytex::install_tinytex()`)
- The Helvetica font (or change `mainfont`, `sansfont`, and `font` in the file)
- An internet connection for the street map tiles; without it, the maps fall back to county outlines

## Notes

- Some corrections are hard-coded for this dataset (venue names, neighborhoods, food-type false matches). Edit them before using your own data.
- A new neighborhood needs coordinates in the `coords` table, or knitting stops with an error.
- If `mean_people_ratings_shiny.xlsx` is in the folder, it is used instead of the mock data.
- The app screenshot section appears only if `app_screenshot.png` is in the folder.
- Street map data: © OpenStreetMap contributors.
