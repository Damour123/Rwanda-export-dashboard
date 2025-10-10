# NISR Hackathon Competition 

**📊Overview**

An interactive R Shiny Dashboard for analyzing and forecasting Rwanda's export performance. This application provides data-driven insights to identify export opportunities, predict growth trends, and support policy decisions for economic development.

Live App: Rwanda Export Growth Dashboard


**🎯Objectives**


Analyze historical export trends and performance metrics

Forecast future growth using multiple statistical models

Compare Rwanda's performance with regional and global peers

Identify high-potential export sectors and markets

Support youth and SME engagement in export initiatives

Inform data-driven policy recommendations


**🚀Features**


📈 **Interactive Analytics**


Time Series Visualization: Explore export trends from 1960 to present

Multi-Country Comparison: Benchmark against EAC partners and global economies

Key Performance Indicators: Real-time metrics including CAGR and growth rates


🔮 **Forecasting Models**


ARIMA: AutoRegressive Integrated Moving Average for complex time series patterns

Linear Trend: Constant growth rate projections

Quadratic Trend: Accelerating/decelerating growth patterns

Model Comparison: RMSE-based performance evaluation

**🌍 Global Insights**


Top Exporters Analysis: Compare with world's leading export economies

Regional Benchmarking: East African Community performance metrics

Interactive Maps: Visualize global export patterns

**💡 Policy Intelligence**


Automated Alerts: Growth threshold notifications

Sector Recommendations: High-potential export opportunities

Youth & SME Strategies: Inclusive growth initiatives

**🛠️ Technology Stack**


Component	Technology
Framework	R Shiny
Programming	R
Data Manipulation	tidyverse, dplyr
Visualization	plotly, ggplot2
Forecasting	forecast package
Interactive Tables	DT
Hosting	shinyapps.io

**📁 Project Structure**


Rwanda_Export_Dashboard/


├── app.R                 # Main Shiny application
├── exports_pct_gdp_tidy.csv# World Bank dataset
├── README.md             # Project documentation
└── Documentation.pdf     # Comprehensive guide

**📊 Data Source**


World Bank Indicator: https://data.worldbank.org/indicator/NE.EXP.GNFS.ZS?end=2024&locations=RW&start=1960&view=chart
Metric: Exports of goods and services (% of GDP)
Coverage: 1960-Present, Global Country Data
Update Frequency: Annual

**Tab Overview**


**Tab	Description**

Home:	Introduction and forecast comparison
Overview:	Key metrics and time series analysis
Forecast: Comparison	Multi-model performance evaluation
ARIMA: Forecast	AutoRegressive Integrated Moving Average predictions
Linear: Trend Forecast	Straight-line projection model
Quadratic: Trend Forecast	Curved trend projections
Best Model: Forecast	Automated model selection results
Global Compare:	International benchmarking
Alerts & Policy	Data-driven recommendations
Key Features Usage
Forecasting

# Models implemented:

- ARIMA: auto.arima() with comprehensive search
- Linear: tslm(tsx ~ trend)
- Quadratic: tslm(tsx ~ trend + I(trend^2))

**Performance Metrics**


RMSE: Root Mean Square Error for model selection

CAGR: Compound Annual Growth Rate calculations

AIC: Akaike Information Criterion for model fit


**📈 Key Insights**


Rwanda's Export Performance

**Strong Growth Trajectory**: Consistent upward trend since 1995

**Model Consensus**: All forecasting models predict continued expansion

**Regional Leadership**: Competitive position within East African Community


**Strategic Recommendations**


High-Potential Sectors
Digital Services & ICT

Software development outsourcing

Business process outsourcing (BPO)

E-commerce and digital payments

Specialty Agriculture

Organic coffee and tea value addition

Horticulture and processed foods

Specialty spices and herbs

Light Manufacturing

Textiles and apparel

Pharmaceuticals and electronics

Automotive components

Policy Priorities
Export diversification funding

Trade facilitation and customs modernization

Youth and SME export initiatives

Digital export platform development

**🔧 Installation & Local Development
Prerequisites**

R (version 4.0+)

RStudio (recommended)

Required R Packages

install.packages(c(
  "shiny", "tidyverse", "plotly", "DT", "forecast"
))

**Run Locally**

# Method 1: Using RStudio
# Open app.R9 and click 'Run App'

# Method 2: Command line
shiny::runApp("path/to/Rwanda_Export_Growth")

**🌐 Deployment**

Shinyapps.io (https://www.shinyapps.io/)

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

**📊 Model Methodology**

**Forecasting Approach**

Data Preparation: Time series formatting and cleaning

Model Fitting: Three distinct statistical approaches

Validation: RMSE-based performance evaluation

Selection: Best model recommendation based on error metrics

**Technical Details**

ARIMA: Automated parameter selection with stepwise = FALSE

Confidence Intervals: 80% and 95% prediction intervals

Stationarity: Automated differencing for time series stability


**👨‍💻 Developer**

MUSENGIMANA Jean D'amour

📧 Email: jeandamourmusenge1@gmail.com

📞 Tel: +250791533538

🔗 LinkedIn: https://www.linkedin.com/in/musengimana-jean-d-amour-4382b62b7/?lipi=urn%3Ali%3Apage%3Ad_flagship3_feed%3BdNaz0qhsSR%2BEXhWTH7ovLA%3D%3D

🐙 GitHub:(https://github.com/Damour123/Rwanda-export-dashboard.git

🙏 Acknowledgments

World Bank for providing comprehensive trade data

RStudio for the Shiny framework and hosting platform

R Community for continuous package development and support
