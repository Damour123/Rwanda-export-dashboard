# Rwanda Export Growth Dashboard

![Shiny](https://img.shields.io/badge/Shiny-R%20Package-blue?logo=r)
![R](https://img.shields.io/badge/R-Statistical%20Computing-blue?logo=r)
![Forecasting](https://img.shields.io/badge/Forecasting-Time%20Series-green)
![World Bank Data](https://img.shields.io/badge/Data-World%20Bank-orange)
![License](https://img.shields.io/badge/License-MIT-yellow)

## 📊 Overview

An interactive R Shiny Dashboard for analyzing and forecasting Rwanda's export performance. This application provides data-driven insights to identify export opportunities, predict growth trends, and support policy decisions for economic development.

**Live App**: [Rwanda Export Growth Dashboard](https://voqatx-musengimana-j0damour.shinyapps.io/Rwanda_Export_Growth/)

## 🎯 Objectives

- Analyze historical export trends and performance metrics
- Forecast future growth using multiple statistical models
- Compare Rwanda's performance with regional and global peers
- Identify high-potential export sectors and markets
- Support youth and SME engagement in export initiatives
- Inform data-driven policy recommendations

## 🚀 Features

### 📈 Interactive Analytics
- **Time Series Visualization**: Explore export trends from 1960 to present
- **Multi-Country Comparison**: Benchmark against EAC partners and global economies
- **Key Performance Indicators**: Real-time metrics including CAGR and growth rates

### 🔮 Forecasting Models
- **ARIMA**: AutoRegressive Integrated Moving Average for complex time series patterns
- **Linear Trend**: Constant growth rate projections
- **Quadratic Trend**: Accelerating/decelerating growth patterns
- **Model Comparison**: RMSE-based performance evaluation

### 🌍 Global Insights
- **Top Exporters Analysis**: Compare with world's leading export economies
- **Regional Benchmarking**: East African Community performance metrics
- **Interactive Maps**: Visualize global export patterns

### 💡 Policy Intelligence
- **Automated Alerts**: Growth threshold notifications
- **Sector Recommendations**: High-potential export opportunities
- **Youth & SME Strategies**: Inclusive growth initiatives

## 🛠️ Technology Stack

| Component | Technology |
|-----------|------------|
| **Framework** | R Shiny |
| **Programming** | R |
| **Data Manipulation** | tidyverse, dplyr |
| **Visualization** | plotly, ggplot2 |
| **Forecasting** | forecast package |
| **Interactive Tables** | DT |
| **Hosting** | shinyapps.io |

## 📁 Project Structure

Rwanda_Export_Dashboard/
|├── app.R # Main Shiny application|
|├── exports_pct_gdp_tidy.csv # World Bank dataset|
|├── README.md # Project documentation
|└── Documentation.pdf # Comprehensive guide|


## 📊 Data Source

**World Bank Indicator**: [NE.EXP.GNFS.ZS](https://data.worldbank.org/indicator/NE.EXP.GNFS.ZS?end=2024&locations=RW&start=1960&view=chart)  
**Metric**: Exports of goods and services (% of GDP)  
**Coverage**: 1960-Present, Global Country Data  
**Update Frequency**: Annual

## 🎮 Tab Overview

| Tab | Description |
|-----|-------------|
| **Home** | Introduction and forecast comparison |
| **Overview** | Key metrics and time series analysis |
| **Forecast Comparison** | Multi-model performance evaluation |
| **ARIMA Forecast** | AutoRegressive Integrated Moving Average predictions |
| **Linear Trend Forecast** | Straight-line projection model |
| **Quadratic Trend Forecast** | Curved trend projections |
| **Best Model Forecast** | Automated model selection results |
| **Global Compare** | International benchmarking |
| **Alerts & Policy** | Data-driven recommendations |

## 🔧 Key Features Usage

### Forecasting
```r
# Models implemented:
- ARIMA: auto.arima() with comprehensive search
- Linear: tslm(tsx ~ trend)
- Quadratic: tslm(tsx ~ trend + I(trend^2))


