# NYC Yellow Taxi Analysis

**Zeyuan Li · Data Science, University of Wisconsin–Madison · STAT 240 team project**

How did average trip distance and metered fare change between January and February 2026? We analyzed **6.81 million eligible trip records** from the NYC Taxi and Limousine Commission (TLC). In the filtered records, February's average metered fare was **$0.72 higher** (about **3.5%**), and average trip distance was **0.055 miles shorter**.

## Results

| Metric | January mean | February mean | Change in all eligible records | Sample 95% CI for change | Sample p-value |
|---|---:|---:|---:|---:|---:|
| Trip distance | 3.474 mi | 3.419 mi | −0.055 mi | −0.160 to +0.002 mi | 0.0546 |
| Metered fare | $20.99 | $21.72 | +$0.72 | +$0.47 to +$1.13 | 1.76 × 10⁻⁶ |

Changes are February minus January. Monthly means and differences are rounded independently. The sample supported a difference in mean metered fare. The sampled distance estimate was small, and its confidence interval included zero.

![Boxplots comparing January and February trip distance and metered fare. The distance medians are nearly identical, and the February fare median is slightly higher.](monthly-boxplots.svg)

## Data and methods

- **Source.** NYC TLC Yellow Taxi Trip Records for [January 2026](https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2026-01.parquet) and [February 2026](https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2026-02.parquet). One row represents one recorded trip. See the [TLC dataset page](https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page) and [field definitions](https://www.nyc.gov/assets/tlc/downloads/pdf/data_dictionary_trip_records_yellow.pdf).
- **Cleaning.** Used `trip_distance` and `fare_amount`. Kept trips with distances greater than 0 and below 50 miles and metered fares greater than $0 and below $500. After filtering, 3,560,269 January and 3,249,463 February records remained.
- **Analysis.** Calculated monthly means across all eligible trips. Drew 20,000 trips per month without replacement using seed 240, then ran two-sided pooled two-sample t-tests and constructed 95% confidence intervals. The boxplots use the sampled trips and omit individual outlier points for readability.
- **Scope.** Two winter months offer limited evidence about seasonality. The comparisons are unadjusted for trip duration, pickup location, and time of day. The fare metric measures the metered charge. A change in trip mix could contribute to the observed difference.

## Reproduce the analysis

1. Download both Parquet files linked above into a local `data/` directory.
2. In R, install the dependencies with `install.packages(c("arrow", "dplyr", "ggplot2"))`. Use R 4.1 or later and ggplot2 3.5 or later.
3. From the repository root, run `Rscript analysis.R data output`. The [R script](analysis.R) prints the monthly summaries, mean differences, confidence intervals and p-values, and writes the two boxplots to `output/`.
