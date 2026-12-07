# Clustering Countries by Health and Development Profile: K-Means
# Author: Nicholas Moore
#
# Goal: group countries into health and development profiles using economic,
# health, and education indicators, then compare life expectancy across groups.
# Life expectancy is NOT used to build the clusters; it is held back as a check.
#
# Data: Life Expectancy (WHO), Kaggle
#   https://www.kaggle.com/datasets/kumarajarshi/life-expectancy-who
#   Download "Life Expectancy Data.csv" and save it in data/

library(factoextra)
library(cluster)
library(dplyr)
library(tidyr)

# ---- Load data ----
life_data <- read.csv("data/Life Expectancy Data.csv")
dim(life_data)   # 2,938 rows (193 countries x 2000-2015), 22 columns
summary(life_data)

# ---- Cleaning ----
# Zeros in Schooling and Income composition are not real values; treat as missing
life_data$Schooling[life_data$Schooling == 0] <- NA
life_data$Income.composition.of.resources[life_data$Income.composition.of.resources == 0] <- NA

cluster_vars <- c("Adult.Mortality", "Alcohol", "BMI", "Polio", "Total.expenditure",
                  "HIV.AIDS", "GDP", "thinness.5.9.years",
                  "Income.composition.of.resources", "Schooling")

# One row per country (median across years)
country_data <- life_data %>%
  group_by(Country, Status) %>%
  summarise(across(c(Life.expectancy, all_of(cluster_vars)), ~ median(.x, na.rm = TRUE)),
            .groups = "drop") %>%
  as.data.frame()
country_data <- na.omit(country_data)
rownames(country_data) <- country_data$Country
nrow(country_data)   # 155 countries

df <- country_data[, cluster_vars]
df$GDP      <- log(df$GDP)        # log-transform skewed variables
df$HIV.AIDS <- log(df$HIV.AIDS)
df <- scale(df)

# ---- EDA ----
hist(country_data$Life.expectancy, main = "Life Expectancy by Country",
     xlab = "Life Expectancy (years)", col = "blue", breaks = 20)
round(cor(country_data[, c("Life.expectancy", cluster_vars)])[, "Life.expectancy"], 2)

# ---- Choose k ----
fviz_nbclust(df, kmeans, method = "wss") +
  geom_vline(xintercept = 3, linetype = 5, col = "red")

set.seed(1)
gap_stat <- clusGap(df, FUN = kmeans, nstart = 25, K.max = 10, B = 50)
fviz_gap_stat(gap_stat)

# ---- K-means with k = 3 ----
set.seed(1)
km <- kmeans(df, centers = 3, nstart = 25)
km

fviz_cluster(km, data = df, ellipse.type = "convex", geom = "point",
             main = "K-Means Clustering of Countries", ggtheme = theme_minimal())

# ---- Profile clusters, including the held-back life expectancy ----
aggregate(country_data[, c("Life.expectancy", cluster_vars)],
          by = list(cluster = km$cluster), mean)

final_data <- cbind(country_data, cluster = km$cluster)
head(final_data)
