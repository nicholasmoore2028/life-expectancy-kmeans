# Country Health and Development Profiles (K-Means Clustering)

**Nicholas Moore** · MS Business Analytics, University of Houston (C.T. Bauer College of Business) · R

![K-means clustering of countries](images/country-clusters.png)

## 1. Problem Statement
Countries differ widely in how long people live. **Goal:** group countries into distinct health and development profiles using economic, health and education indicators, then test whether those groups also differ in life expectancy. Life expectancy is **held back** from the clustering, so it acts as an independent check on whether the profiles matter, and the results show where investment (health spending, vaccination, education) is most likely to close the gap.

## 2. Data
- **Source:** [Life Expectancy (WHO)](https://www.kaggle.com/datasets/kumarajarshi/life-expectancy-who) dataset on Kaggle, built from WHO and UN data
- **Description:** **2,938 rows** (193 countries × years 2000-2015) and 22 columns: life expectancy, adult mortality, alcohol, BMI, vaccination rates (polio, hepatitis B, diphtheria), health expenditure, HIV/AIDS, GDP, population, thinness, income composition of resources, and schooling.

## 3. Data Mining Operations
**Data wrangling**
- Treated zeros in `Schooling` and `Income.composition.of.resources` as missing (a value of 0 is not realistic).
- Selected **10 clustering variables**: adult mortality, alcohol, BMI, polio, total health expenditure, HIV/AIDS, GDP, thinness (ages 5-9), income composition, and schooling.
- Collapsed to **one row per country** using the median across years, which reduces year-to-year noise.
- Removed countries with missing values: **155 countries** remain.
- **Log-transformed** the heavily skewed GDP and HIV/AIDS, then **standardized** all variables.

**Modeling**
- **K-means clustering** (`kmeans`, `nstart = 25`).
- Chose **k = 3** using the **elbow method** (WSS) and the **gap statistic** (`clusGap`, 50 bootstraps).
- Profiled clusters in original units, including the held-back life expectancy.

**Why this algorithm:** there is no label for "development profile," so this is an unsupervised problem. K-means is efficient, works well on standardized continuous indicators, and produces a small number of easy-to-interpret groups.

**Libraries:** `factoextra`, `cluster`, `dplyr`, `tidyr`

## 4. Model Outputs
The clusters explain **57.9%** of the total variation (between-SS / total-SS).

| Cluster | Countries | Life expectancy | Profile |
|---|---|---|---|
| **High-Income** | 44 | **77.8 years** | Highest GDP (avg $18,293), schooling (15.7 yrs) and vaccination (95% polio) |
| **Middle-Income** | 62 | **72.4 years** | Moderate GDP ($5,039), strong vaccination (92%), low HIV/AIDS |
| **Low-Income** | 49 | **58.0 years** | Lowest GDP ($951) and schooling (8.9 yrs); highest HIV/AIDS and adult mortality |

![Life expectancy distribution](images/life-expectancy-distribution.png)

**Insights**
- The clusters, built **without** life expectancy, show a **20-year gap** in how long people live, so the profiles clearly capture something real.
- **Low- and middle-income clusters spend a similar share on health (about 5%), yet the middle-income cluster lives 14 years longer.** Vaccination, disease control and education matter more than spending alone.

**Recommendations**
- **Low-income countries:** prioritize HIV/AIDS treatment and vaccination coverage.
- **Middle-income countries:** invest in education to close the gap with high-income countries.

## 5. Limitations
- **Missing data:** 38 of 193 countries were dropped, many of them smaller or lower-income nations, which could bias the clusters.
- **Data quality issues** in the source (for example, unrealistic zeros and BMI values), which is a known issue with this dataset.
- **Medians across 2000-2015** hide changes over time within a country.
- **K-means assumes round, similar-sized clusters**, and boundary countries could fall into either neighboring group.
- **Clustering shows association, not causation:** the drivers of life expectancy suggested here would need further testing.

## 6. Was the Problem Solved?
**Yes.** K-means grouped 155 countries into three clear development profiles, and the held-back life expectancy differed by 20 years across them, confirming the profiles are meaningful. The analysis also produced an actionable finding: similar health spending can produce very different outcomes depending on vaccination, disease control and education.

## Files
| Path | Contents |
|---|---|
| [`code/life_expectancy_kmeans.R`](code/life_expectancy_kmeans.R) | Full analysis script |
| [`report/life-expectancy-kmeans-report.pdf`](report/life-expectancy-kmeans-report.pdf) | Knitted R Markdown report with all output |

**To run:** download `Life Expectancy Data.csv` from the Kaggle link above into a `data/` folder, then run the script in R.

---
[← Back to portfolio](https://nicholasmoore2028.github.io)
