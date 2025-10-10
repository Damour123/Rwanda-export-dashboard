# Load necessary libraries
library(tidyverse)

# Read the raw data
raw_data <- read_csv("C:/Users/USER/Documents/Export_Data.csv", show_col_types = FALSE)

# Clean and transform the data
cleaned_data <- raw_data %>%
  # Select only necessary columns
  select(`Country Name`, `Country Code`, `1960`:`2024`) %>%
  # Pivot from wide to long format
  pivot_longer(
    cols = `1960`:`2024`,
    names_to = "Year",
    values_to = "Exports_Pct_GDP"
  ) %>%
  # Rename columns to match app requirements
  rename(
    `Country Name` = `Country Name`,
    `Country Code` = `Country Code`,
    Year = Year,
    Exports_Pct_GDP = Exports_Pct_GDP
  ) %>%
  # Convert Year to numeric and remove any rows with missing values
  mutate(Year = as.numeric(Year)) %>%
  filter(!is.na(Exports_Pct_GDP))

# Save the cleaned data
write_csv(cleaned_data, "exports_pct_gdp_tidy.csv")

# Print summary
cat("Data cleaning complete!\n")
cat("Original rows:", nrow(raw_data), "\n")
cat("Cleaned rows:", nrow(cleaned_data), "\n")
cat("Countries:", n_distinct(cleaned_data$`Country Name`), "\n")
cat("Years range:", range(cleaned_data$Year, na.rm = TRUE), "\n")