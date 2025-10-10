# Rwanda Export Growth Dashboard

![Shiny](https://img.shields.io/badge/Shiny-R%20Package-blue?logo=r)
![R](https://img.shields.io/badge/R-Statistical%20Computing-blue?logo=r)
![Forecasting](https://img.shields.io/badge/Forecasting-Time%20Series-green)
![World Bank Data](https://img.shields.io/badge/Data-World%20Bank-orange)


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

**Rwanda_Export_Dashboard/**

-├── app.R # Main Shiny application
-├── exports_pct_gdp_tidy.csv # World Bank dataset
-├── README.md # Project documentation
-└── Documentation.pdf # Comprehensive guide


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

# Performance Metrics

## 📊 Model Evaluation Metrics

### RMSE (Root Mean Square Error)
- **Purpose**: Primary metric for model selection and accuracy assessment
- **Interpretation**: Lower values indicate better model performance
- **Usage**: Compares prediction errors across different forecasting models

### CAGR (Compound Annual Growth Rate)
- **Purpose**: Measures smoothed annual growth rate over specified periods
- **Calculation**: `((End Value/Start Value)^(1/Number of Years) - 1) * 100`
- **Application**: 5-year and 10-year growth trend analysis

### AIC (Akaike Information Criterion)
- **Purpose**: Evaluates model quality balancing fit and complexity
- **Interpretation**: Lower values indicate better model parsimony
- **Usage**: Supplementary metric for model comparison

---

# 📈 Key Insights

## Rwanda's Export Performance

### Strong Growth Trajectory
- Consistent upward trend since 1995
- Positive momentum across all economic sectors
- Reflects successful economic reforms and trade policies

### Model Consensus
- All forecasting models (ARIMA, Linear, Quadratic) predict continued expansion
- Close alignment between models indicates reliable projections
- Robust growth outlook for next 5-10 years

### Regional Leadership
- Competitive position within East African Community
- Outperforming several regional peers in export growth
- Strategic location for regional trade expansion

---

# Strategic Recommendations

## High-Potential Sectors

### Digital Services & ICT
- **Software development outsourcing**
- **Business process outsourcing (BPO)**
- **E-commerce and digital payments**
- **IT consulting and digital solutions**

### Specialty Agriculture
- **Organic coffee and tea value addition**
- **Horticulture and processed foods**
- **Specialty spices and herbs**
- **Aquaculture and apiculture products**

### Light Manufacturing
- **Textiles and apparel**
- **Pharmaceuticals and electronics**
- **Automotive components**
- **Agro-processing and packaging**

## Policy Priorities

### Export Diversification
- Establish export diversification fund
- Support emerging export sectors
- Provide seed funding for export-ready SMEs

### Trade Facilitation
- Implement digital single window system
- Streamline customs procedures
- Reduce trade documentation requirements

### Youth & SME Engagement
- Launch export startup incubators
- Provide micro-export grants
- Develop market intelligence portals
- Promote export consortiums

### Digital Transformation
- Develop comprehensive digital export platform
- Implement real-time opportunity alerts
- Automate export documentation processes
- Enhance digital payment integration

---

# 🔧 Installation & Local Development

## Prerequisites

### Required Software
- **R** (version 4.0 or higher)
- **RStudio** (recommended for development)
- **Git** (for version control)

### Required R Packages

```r
install.packages(c(
  "shiny",        # Web application framework
  "tidyverse",    # Data manipulation and visualization
  "plotly",       # Interactive charts
  "DT",           # Interactive tables
  "forecast"      # Time series forecasting
))

# 🌐 Deployment

## Shinyapps.io

```r
# Install rsconnect package
install.packages('rsconnect')

# Configure deployment
rsconnect::setAccountInfo(
  name='your-account-name',
  token='your-token',
  secret='your-secret'
)

# Deploy application
rsconnect::deployApp('path/to/app')

# 📊 Model Methodology

## Forecasting Approach

### Data Preparation
- Time series formatting and cleaning
- Handling missing values and outliers
- Data normalization and transformation

### Model Fitting
- Three distinct statistical approaches
- Automated parameter optimization
- Cross-validation techniques

### Validation
- RMSE-based performance evaluation
- Out-of-sample testing
- Model diagnostics and residual analysis

### Selection
- Best model recommendation based on error metrics
- AIC and BIC criteria for model comparison
- Ensemble approaches for improved accuracy

## Technical Details

### ARIMA Model
- Automated parameter selection with stepwise = FALSE
- Comprehensive model search space
- Seasonal and non-seasonal components
- Automated differencing for stationarity

### Confidence Intervals
- 80% and 95% prediction intervals
- Bootstrap methods for uncertainty quantification
- Probabilistic forecasting approaches

### Stationarity
- Automated differencing for time series stability
- Augmented Dickey-Fuller tests
- Kwiatkowski-Phillips-Schmidt-Shin (KPSS) tests

### Model Specifications

```r
# ARIMA Model
auto.arima(ts_data, stepwise = FALSE, approximation = FALSE)

# Linear Trend Model
tslm(ts_data ~ trend)

# Quadratic Trend Model  
tslm(ts_data ~ trend + I(trend^2))

# 👨‍💻 Developer

**MUSENGIMANA Jean D'amour**

- 📧 Email: jeandamourmusenge1@gmail.com
- 📞 Tel: +250791533538
- 🔗 LinkedIn: [Musengimana Jean D'amour](https://www.linkedin.com/in/musengimana-jean-d-amour-4382b62b7/)
- 🐙 GitHub: [Rwanda Export Dashboard](https://github.com/Damour123/Rwanda-export-dashboard.git)

# 🙏 Acknowledgments

## World Bank
- For providing comprehensive trade data
- Open access to global development indicators
- Continuous updates and data quality assurance

## RStudio
- For the Shiny framework and hosting platform
- Comprehensive documentation and community support
- Innovative tools for data science and visualization

## R Community
- For continuous package development and support
- Active forums and knowledge sharing
- Open-source contributions and collaborations

## NISR
- Promoting data-driven decision making in Rwanda
- Supporting youth innovation and entrepreneurship

