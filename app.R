# app.R — Rwanda Export Growth Dashboard (Track 1)
# Uses World Bank indicator NE.EXP.GNFS.ZS: Exports of goods and services (% of GDP)
# -------------------------------------------------------------------------------------------

# ---- Packages ----
library(shiny)
library(tidyverse)
library(plotly)
library(DT)
library(forecast)   # for auto.arima

# ---- Config ----
APP_TITLE <- "Rwanda Export Growth: Data Explorer & Forecasts"
DATA_PATH <- "exports_pct_gdp_tidy.csv" # place the cleaned file in the same folder as this app

# ---- Helpers ----
percent_fmt <- function(x, digits = 1) sprintf(paste0("%0.", digits, "f%%"), x)

calc_cagr <- function(x, yrs){
  # CAGR based on endpoints; returns NA if not enough data
  if(length(x) < 2 || yrs <= 0) return(NA_real_)
  start <- x[1]; end <- x[length(x)]
  if(is.na(start) || is.na(end) || start <= 0) return(NA_real_)
  ((end/start)^(1/yrs) - 1) * 100
}

country_palette <- function(n) {
  # simple distinct palette
  hues <- seq(15, 375, length = n + 1)
  hcl(h = hues, l = 65, c = 100)[1:n]
}

# ---- Load Data ----
stopifnot(file.exists(DATA_PATH))
raw <- read_csv(DATA_PATH, show_col_types = FALSE)

# Keep only necessary columns and clean
exports <- raw |> 
  rename(country = `Country Name`, code = `Country Code`, year = Year, exports_pct_gdp = Exports_Pct_GDP) |>
  mutate(year = as.integer(year)) |>
  filter(!is.na(exports_pct_gdp))

countries <- exports |> distinct(country, code) |> arrange(country)
latest_year <- max(exports$year, na.rm = TRUE)

# ---- UI ----
ui <- fluidPage(
  
  # ---- Custom CSS for background + fonts ----
  tags$head(
    tags$title(APP_TITLE),
    tags$style(HTML("
      body, .content-wrapper, .right-side {
        background-color: #02577A !important;   /* Deep blue background */
        color: white;
        font-family: 'Times New Roman', Times, serif;
      }
      .nav-tabs > li > a {
        color: yellow !important;
        font-weight: bold;
      }
      .nav-tabs > li[class=active] > a {
        background-color: #01394C !important;
        color: #fff !important;
      }
      .well {
        background-color: #01394C !important;
        color: #fff;
        border: none;
      }
      h2, h3, h4, h5 {
        color: #FFD700;  /* Golden headings */
        font-family: 'Times New Roman', Times, serif;
      }
      .dataTables_wrapper, .dt-header {
        color: black !important; /* Tables stay readable */
      }
      .model-explanation {
        background-color: #01394C;
        padding: 15px;
        border-radius: 5px;
        margin-bottom: 15px;
        border-left: 4px solid #FFD700;
      }
      .home-description {
        background-color: #01394C;
        padding: 20px;
        border-radius: 8px;
        margin-top: 20px;
        border: 1px solid #FFD700;
      }
    "))
  ),
  
  titlePanel(APP_TITLE),
  
  sidebarLayout(
    sidebarPanel(
      width = 3,
      selectInput("country", "Country", choices = setNames(countries$code, countries$country), selected = "RWA"),
      uiOutput("year_range_ui"),
      hr(),
      checkboxGroupInput("compare_codes", "Compare with (optional)", choices = setNames(countries$code, countries$country)),
      helpText("Tip: add peers to compare Rwanda against EAC/Africa/world."),
      hr(),
      sliderInput("forecast_h", "Forecast horizon (years)", min = 1, max = 10, value = 5),
      numericInput("alert_threshold", "Alert if forecast CAGR exceeds (%)", value = 5, min = -50, max = 200)
    ),
    
    mainPanel(
      width = 9,
      tabsetPanel(id = "tabs", type = "tabs",
                  
                  # ---- UPDATED HOME TAB ----
                  tabPanel("Home",
                           br(),
                           h2("Welcome to Rwanda Export Growth Dashboard"),
                           p("This dashboard was developed as part of the Hackathon challenge: 
                              Identify Rwanda's Next Big Export Opportunity."),
                           p("Objectives:"),
                           tags$ul(
                             tags$li("Analyze global trade and export data"),
                             tags$li("Predict demand using multiple forecasting models"),
                             tags$li("Visualize insights via interactive dashboards"),
                             tags$li("Propose data-driven policy recommendations"),
                             tags$li("Promote youth and SME engagement in export sectors")
                           ),
                           br(),
                           
                           # Forecast Comparison Graph on Home Tab
                           h3("Export Forecast Comparison"),
                           plotlyOutput("home_fc_plot", height = "500px"),
                           br(),
                           
                           # Description under the graph
                           div(class = "home-description",
                               h4("Forecast Methodology Explanation"),
                               p("This dashboard employs three advanced forecasting models to predict Rwanda's export performance:"),
                               tags$ul(
                                 tags$li(strong("ARIMA Model: "), 
                                         "AutoRegressive Integrated Moving Average - captures complex time series patterns, seasonality, and autocorrelation. Best for data with irregular patterns."),
                                 tags$li(strong("Linear Trend Model: "), 
                                         "Assumes constant growth rate - simple and interpretable. Ideal for stable, consistent trends."),
                                 tags$li(strong("Quadratic Trend Model: "), 
                                         "Captures accelerating/decelerating growth - flexible for changing economic conditions.")
                               ),
                               p("The models are evaluated using Root Mean Square Error (RMSE) to determine which provides the best fit to historical data."),
                               p(strong("How to use: "), 
                                 "Select a country from the sidebar to view its export performance. The forecast horizon can be adjusted from 1 to 10 years. 
                                 Compare Rwanda with other countries to identify relative performance and opportunities.")
                           ),
                           hr(),
                           tags$em("Developed by MUSENGIMANA Jean D'amour – Hackathon Track 1: Data for Export Growth")
                  ),
                  
                  # ---- Existing Tabs ----
                  tabPanel("Overview",
                           br(),
                           fluidRow(
                             column(3, wellPanel(h4("Latest (", textOutput("latest_year_val", inline = TRUE), ")"),
                                                 h2(textOutput("latest_val")))),
                             column(3, wellPanel(h4("5y CAGR"), h2(textOutput("cagr5")))),
                             column(3, wellPanel(h4("10y CAGR"), h2(textOutput("cagr10")))),
                             column(3, wellPanel(h4("Since 2000 change"), h2(textOutput("chg2000"))))
                           ),
                           plotlyOutput("ts_plot", height = "430px"),
                           br(),
                           DTOutput("table_country")
                  ),
                  
                  # ---- NEW FORECAST TABS ----
                  tabPanel("Forecast Comparison",
                           br(),
                           plotlyOutput("fc_comparison_plot", height = "400px"),
                           br(),
                           verbatimTextOutput("model_stats"),
                           br(),
                           uiOutput("best_model_recommendation")
                  ),
                  
                  tabPanel("ARIMA Forecast",
                           br(),
                           plotlyOutput("arima_plot", height = "400px"),
                           br(),
                           div(class = "model-explanation",
                               h4("ARIMA Model Explanation"),
                               p("ARIMA (AutoRegressive Integrated Moving Average) models capture:"),
                               tags$ul(
                                 tags$li("AutoRegressive (AR) component: Relationship between current and past values"),
                                 tags$li("Integrated (I) component: Differencing to make data stationary"),
                                 tags$li("Moving Average (MA) component: Relationship between current value and past forecast errors")
                               ),
                               p("Best for: Time series with complex patterns, seasonality, and when you want automated model selection.")
                           )
                  ),
                  
                  tabPanel("Linear Trend Forecast",
                           br(),
                           plotlyOutput("linear_plot", height = "400px"),
                           br(),
                           div(class = "model-explanation",
                               h4("Linear Trend Model Explanation"),
                               p("Linear trend models assume a constant rate of change over time:"),
                               tags$ul(
                                 tags$li("Simple straight-line projection of historical trend"),
                                 tags$li("Easy to interpret and explain to stakeholders"),
                                 tags$li("Works well when data shows consistent directional movement")
                               ),
                               p("Best for: Data with clear, consistent trends and when you want simple, understandable forecasts.")
                           )
                  ),
                  
                  tabPanel("Quadratic Trend Forecast",
                           br(),
                           plotlyOutput("quadratic_plot", height = "400px"),
                           br(),
                           div(class = "model-explanation",
                               h4("Quadratic Trend Model Explanation"),
                               p("Quadratic trend models capture accelerating or decelerating trends:"),
                               tags$ul(
                                 tags$li("Can model curves and changing growth rates"),
                                 tags$li("More flexible than linear models for complex patterns"),
                                 tags$li("Useful when growth is speeding up or slowing down")
                               ),
                               p("Best for: Data showing non-linear patterns, inflection points, or changing growth momentum.")
                           )
                  ),
                  
                  tabPanel("Best Model Forecast",
                           br(),
                           plotlyOutput("best_model_plot", height = "400px"),
                           br(),
                           uiOutput("best_model_explanation")
                  ),
                  
                  tabPanel("Global Compare",
                           br(),
                           fluidRow(
                             column(6, plotlyOutput("bar_top", height = "420px")),
                             column(6, plotlyOutput("map_stub", height = "420px"))
                           ),
                           br(),
                           DTOutput("table_latest")
                  ),
                  
                  tabPanel("Alerts & Policy",
                           br(),
                           uiOutput("alert_banner"),
                           h4("Data-driven Policy Ideas"),
                           htmlOutput("policy_html"),
                           hr(),
                           h4("Youth & SME Engagement"),
                           htmlOutput("sme_html")
                  )
      )
    )
  )
)

# ---- Server ----
server <- function(input, output, session){
  
  # dynamic year range based on selected country
  output$year_range_ui <- renderUI({
    yrs <- exports |> filter(code == input$country) |> summarise(min = min(year), max = max(year))
    sliderInput("year_range", "Year range", min = yrs$min, max = yrs$max, value = c(max(yrs$min, latest_year-25), yrs$max), sep = "")
  })
  
  # filtered data for main country
  country_df <- reactive({
    exports |> filter(code == input$country, dplyr::between(year, input$year_range[1], input$year_range[2])) |> arrange(year)
  })
  
  # comparison data
  compare_df <- reactive({
    codes <- unique(c(input$country, input$compare_codes))
    exports |> filter(code %in% codes, dplyr::between(year, input$year_range[1], input$year_range[2]))
  })
  
  # Model fitting reactive
  model_fits <- reactive({
    d <- exports |> filter(code == input$country) |> arrange(year)
    tsx <- ts(d$exports_pct_gdp, start = min(d$year), frequency = 1)
    
    list(
      arima = auto.arima(tsx, stepwise = FALSE, approximation = FALSE),
      linear = tslm(tsx ~ trend),
      quadratic = tslm(tsx ~ trend + I(trend^2)),
      ts_data = tsx,
      years = d$year
    )
  })
  
  # NEW: Forecast plot for Home tab
  output$home_fc_plot <- renderPlotly({
    fits <- model_fits()
    d <- exports |> filter(code == input$country) |> arrange(year)
    
    # Forecast with all models
    fc_arima <- forecast(fits$arima, h = input$forecast_h)
    fc_linear <- forecast(fits$linear, h = input$forecast_h)
    fc_quadratic <- forecast(fits$quadratic, h = input$forecast_h)
    
    # Create comparison dataframe
    years <- c(d$year, seq(max(d$year)+1, by=1, length.out = input$forecast_h))
    
    plot_df <- tibble(
      year = years,
      Actual = c(d$exports_pct_gdp, rep(NA, input$forecast_h)),
      ARIMA = c(fitted(fits$arima), as.numeric(fc_arima$mean)),
      Linear = c(fitted(fits$linear), as.numeric(fc_linear$mean)),
      Quadratic = c(fitted(fits$quadratic), as.numeric(fc_quadratic$mean))
    ) |>
      pivot_longer(cols = -year, names_to = "Model", values_to = "Value")
    
    # Calculate RMSE to determine best model
    rmse_arima <- sqrt(mean(residuals(fits$arima)^2, na.rm = TRUE))
    rmse_linear <- sqrt(mean(residuals(fits$linear)^2, na.rm = TRUE))
    rmse_quadratic <- sqrt(mean(residuals(fits$quadratic)^2, na.rm = TRUE))
    
    best_rmse <- min(rmse_arima, rmse_linear, rmse_quadratic)
    best_model <- which.min(c(rmse_arima, rmse_linear, rmse_quadratic))
    model_names <- c("ARIMA", "Linear", "Quadratic")
    
    p <- ggplot(plot_df, aes(year, Value, color = Model, linetype = Model)) +
      geom_line(linewidth = 1.2) +
      geom_point(data = filter(plot_df, Model == "Actual"), size = 3, alpha = 0.8) +
      labs(x = NULL, y = "% of GDP", color = NULL, linetype = NULL, 
           title = paste0("Export Forecast Comparison for ", input$country, " (", input$forecast_h, " years)"),
           subtitle = paste0("Best model: ", model_names[best_model], " (RMSE: ", round(best_rmse, 3), ")")) +
      theme_minimal(base_size = 14) +
      scale_linetype_manual(values = c("Actual" = "solid", "ARIMA" = "dashed", 
                                       "Linear" = "dotted", "Quadratic" = "dotdash")) +
      theme(plot.title = element_text(size = 16, face = "bold"),
            plot.subtitle = element_text(size = 12, color = "#FFD700"))
    
    ggplotly(p, tooltip = c("x","y","color")) |>
      layout(legend = list(orientation = "h", x = 0.5, y = -0.2, xanchor = "center"))
  })
  
  # KPIs
  output$latest_year_val <- renderText({ latest_year })
  output$latest_val <- renderText({
    x <- exports |> filter(code == input$country, year == latest_year) |> pull(exports_pct_gdp)
    if(length(x) == 0 || is.na(x)) return("NA")
    percent_fmt(x, 1)
  })
  output$cagr5 <- renderText({
    d <- exports |> filter(code == input$country, year %in% (latest_year-5):latest_year) |> arrange(year)
    percent_fmt(calc_cagr(d$exports_pct_gdp, yrs = (max(d$year) - min(d$year))), 1)
  })
  output$cagr10 <- renderText({
    d <- exports |> filter(code == input$country, year %in% (latest_year-10):latest_year) |> arrange(year)
    percent_fmt(calc_cagr(d$exports_pct_gdp, yrs = (max(d$year) - min(d$year))), 1)
  })
  output$chg2000 <- renderText({
    d <- exports |> filter(code == input$country, year %in% c(2000, latest_year)) |> arrange(year)
    if(nrow(d) < 2) return("NA")
    delta <- d$exports_pct_gdp[2] - d$exports_pct_gdp[1]
    percent_fmt(delta, 1)
  })
  
  # Time-series plot
  output$ts_plot <- renderPlotly({
    df <- compare_df()
    title_txt <- paste0("Exports of goods & services (% of GDP), ", input$year_range[1], "-", input$year_range[2])
    p <- ggplot(df, aes(year, exports_pct_gdp, color = code)) +
      geom_line(linewidth = 1) +
      geom_point(size = 1.5) +
      labs(x = NULL, y = "% of GDP", color = "Country", title = title_txt) +
      theme_minimal(base_size = 13)
    ggplotly(p, tooltip = c("x","y","color"))
  })
  
  # Country table
  output$table_country <- renderDT({
    datatable(country_df() |> arrange(desc(year)), rownames = FALSE, options = list(pageLength = 8))
  })
  
  # ---- NEW FORECAST PLOTS ----
  
  # Model comparison plot
  output$fc_comparison_plot <- renderPlotly({
    fits <- model_fits()
    d <- exports |> filter(code == input$country) |> arrange(year)
    
    # Forecast with all models
    fc_arima <- forecast(fits$arima, h = input$forecast_h)
    fc_linear <- forecast(fits$linear, h = input$forecast_h)
    fc_quadratic <- forecast(fits$quadratic, h = input$forecast_h)
    
    # Create comparison dataframe
    years <- c(d$year, seq(max(d$year)+1, by=1, length.out = input$forecast_h))
    
    plot_df <- tibble(
      year = years,
      Actual = c(d$exports_pct_gdp, rep(NA, input$forecast_h)),
      ARIMA = c(fitted(fits$arima), as.numeric(fc_arima$mean)),
      Linear = c(fitted(fits$linear), as.numeric(fc_linear$mean)),
      Quadratic = c(fitted(fits$quadratic), as.numeric(fc_quadratic$mean))
    ) |>
      pivot_longer(cols = -year, names_to = "Model", values_to = "Value")
    
    p <- ggplot(plot_df, aes(year, Value, color = Model, linetype = Model)) +
      geom_line(linewidth = 1) +
      geom_point(data = filter(plot_df, Model == "Actual"), size = 2) +
      labs(x = NULL, y = "% of GDP", color = NULL, linetype = NULL, 
           title = paste0("Model Comparison Forecast: ", input$forecast_h, " years")) +
      theme_minimal(base_size = 13) +
      scale_linetype_manual(values = c("Actual" = "solid", "ARIMA" = "dashed", 
                                       "Linear" = "dotted", "Quadratic" = "dotdash"))
    
    ggplotly(p, tooltip = c("x","y","color"))
  })
  
  # Individual model plots
  output$arima_plot <- renderPlotly({
    fits <- model_fits()
    d <- exports |> filter(code == input$country) |> arrange(year)
    fc <- forecast(fits$arima, h = input$forecast_h)
    
    plot_df <- tibble(
      year = c(d$year, seq(max(d$year)+1, by=1, length.out = input$forecast_h)),
      value = c(d$exports_pct_gdp, as.numeric(fc$mean)),
      type = c(rep("Actual", nrow(d)), rep("Forecast", input$forecast_h))
    )
    
    p <- ggplot(plot_df, aes(year, value, color = type)) +
      geom_line(linewidth = 1) +
      geom_point(size = 2) +
      labs(x = NULL, y = "% of GDP", color = NULL, 
           title = paste0("ARIMA Forecast: ", input$forecast_h, " years")) +
      theme_minimal(base_size = 13)
    
    ggplotly(p, tooltip = c("x","y","color"))
  })
  
  output$linear_plot <- renderPlotly({
    fits <- model_fits()
    d <- exports |> filter(code == input$country) |> arrange(year)
    fc <- forecast(fits$linear, h = input$forecast_h)
    
    plot_df <- tibble(
      year = c(d$year, seq(max(d$year)+1, by=1, length.out = input$forecast_h)),
      value = c(d$exports_pct_gdp, as.numeric(fc$mean)),
      type = c(rep("Actual", nrow(d)), rep("Forecast", input$forecast_h))
    )
    
    p <- ggplot(plot_df, aes(year, value, color = type)) +
      geom_line(linewidth = 1) +
      geom_point(size = 2) +
      labs(x = NULL, y = "% of GDP", color = NULL, 
           title = paste0("Linear Trend Forecast: ", input$forecast_h, " years")) +
      theme_minimal(base_size = 13)
    
    ggplotly(p, tooltip = c("x","y","color"))
  })
  
  output$quadratic_plot <- renderPlotly({
    fits <- model_fits()
    d <- exports |> filter(code == input$country) |> arrange(year)
    fc <- forecast(fits$quadratic, h = input$forecast_h)
    
    plot_df <- tibble(
      year = c(d$year, seq(max(d$year)+1, by=1, length.out = input$forecast_h)),
      value = c(d$exports_pct_gdp, as.numeric(fc$mean)),
      type = c(rep("Actual", nrow(d)), rep("Forecast", input$forecast_h))
    )
    
    p <- ggplot(plot_df, aes(year, value, color = type)) +
      geom_line(linewidth = 1) +
      geom_point(size = 2) +
      labs(x = NULL, y = "% of GDP", color = NULL, 
           title = paste0("Quadratic Trend Forecast: ", input$forecast_h, " years")) +
      theme_minimal(base_size = 13)
    
    ggplotly(p, tooltip = c("x","y","color"))
  })
  
  # Best model selection and plot
  output$best_model_plot <- renderPlotly({
    fits <- model_fits()
    
    # Calculate RMSE for each model
    rmse_arima <- sqrt(mean(residuals(fits$arima)^2, na.rm = TRUE))
    rmse_linear <- sqrt(mean(residuals(fits$linear)^2, na.rm = TRUE))
    rmse_quadratic <- sqrt(mean(residuals(fits$quadratic)^2, na.rm = TRUE))
    
    # Select best model
    rmse_values <- c(ARIMA = rmse_arima, Linear = rmse_linear, Quadratic = rmse_quadratic)
    best_model_name <- names(rmse_values)[which.min(rmse_values)]
    
    # Get forecast for best model
    if(best_model_name == "ARIMA") {
      fc <- forecast(fits$arima, h = input$forecast_h)
      model_title <- "ARIMA"
    } else if(best_model_name == "Linear") {
      fc <- forecast(fits$linear, h = input$forecast_h)
      model_title <- "Linear Trend"
    } else {
      fc <- forecast(fits$quadratic, h = input$forecast_h)
      model_title <- "Quadratic Trend"
    }
    
    d <- exports |> filter(code == input$country) |> arrange(year)
    
    plot_df <- tibble(
      year = c(d$year, seq(max(d$year)+1, by=1, length.out = input$forecast_h)),
      value = c(d$exports_pct_gdp, as.numeric(fc$mean)),
      type = c(rep("Actual", nrow(d)), rep("Forecast", input$forecast_h))
    )
    
    p <- ggplot(plot_df, aes(year, value, color = type)) +
      geom_line(linewidth = 1) +
      geom_point(size = 2) +
      labs(x = NULL, y = "% of GDP", color = NULL, 
           title = paste0("Best Model (", model_title, ") Forecast: ", input$forecast_h, " years"),
           subtitle = paste0("Selected based on lowest RMSE: ", round(min(rmse_values), 3))) +
      theme_minimal(base_size = 13)
    
    ggplotly(p, tooltip = c("x","y","color"))
  })
  
  # Model statistics output
  output$model_stats <- renderPrint({
    fits <- model_fits()
    
    rmse_arima <- sqrt(mean(residuals(fits$arima)^2, na.rm = TRUE))
    rmse_linear <- sqrt(mean(residuals(fits$linear)^2, na.rm = TRUE))
    rmse_quadratic <- sqrt(mean(residuals(fits$quadratic)^2, na.rm = TRUE))
    
    aicc_arima <- fits$arima$aicc
    aicc_linear <- AIC(fits$linear)
    aicc_quadratic <- AIC(fits$quadratic)
    
    cat("MODEL COMPARISON METRICS:\n")
    cat("=========================\n\n")
    cat("Root Mean Square Error (RMSE) - Lower is better:\n")
    cat(paste("ARIMA:     ", round(rmse_arima, 4), "\n"))
    cat(paste("Linear:    ", round(rmse_linear, 4), "\n"))
    cat(paste("Quadratic: ", round(rmse_quadratic, 4), "\n\n"))
    
    cat("Information Criteria (AIC/AICc) - Lower is better:\n")
    cat(paste("ARIMA:     ", round(aicc_arima, 2), "\n"))
    cat(paste("Linear:    ", round(aicc_linear, 2), "\n"))
    cat(paste("Quadratic: ", round(aicc_quadratic, 2), "\n\n"))
    
    best_rmse <- which.min(c(rmse_arima, rmse_linear, rmse_quadratic))
    best_aic <- which.min(c(aicc_arima, aicc_linear, aicc_quadratic))
    
    models <- c("ARIMA", "Linear", "Quadratic")
    
    cat("RECOMMENDATION:\n")
    cat("===============\n")
    cat(paste("Based on RMSE: ", models[best_rmse], "\n"))
    cat(paste("Based on AIC:  ", models[best_aic], "\n"))
  })
  
  output$best_model_recommendation <- renderUI({
    fits <- model_fits()
    
    rmse_arima <- sqrt(mean(residuals(fits$arima)^2, na.rm = TRUE))
    rmse_linear <- sqrt(mean(residuals(fits$linear)^2, na.rm = TRUE))
    rmse_quadratic <- sqrt(mean(residuals(fits$quadratic)^2, na.rm = TRUE))
    
    best_model <- which.min(c(rmse_arima, rmse_linear, rmse_quadratic))
    model_names <- c("ARIMA", "Linear Trend", "Quadratic Trend")
    
    div(class = "model-explanation",
        h4("Recommended Model: ", model_names[best_model]),
        p("This model was selected because it has the lowest Root Mean Square Error (RMSE), 
          meaning it provides the best fit to your historical data."),
        p("RMSE values:"),
        tags$ul(
          tags$li(paste("ARIMA:", round(rmse_arima, 4))),
          tags$li(paste("Linear:", round(rmse_linear, 4))),
          tags$li(paste("Quadratic:", round(rmse_quadratic, 4)))
        )
    )
  })
  
  output$best_model_explanation <- renderUI({
    fits <- model_fits()
    
    rmse_arima <- sqrt(mean(residuals(fits$arima)^2, na.rm = TRUE))
    rmse_linear <- sqrt(mean(residuals(fits$linear)^2, na.rm = TRUE))
    rmse_quadratic <- sqrt(mean(residuals(fits$quadratic)^2, na.rm = TRUE))
    
    best_model <- which.min(c(rmse_arima, rmse_linear, rmse_quadratic))
    model_names <- c("ARIMA", "Linear Trend", "Quadratic Trend")
    
    explanations <- c(
      "ARIMA models are excellent for capturing complex time series patterns, including seasonality and autocorrelation. They automatically handle differencing to make data stationary and can model both short-term and long-term patterns in your export data.",
      "Linear trend models assume a constant rate of change. This model is recommended when your export data shows a clear, consistent directional movement over time. It's simple to interpret and works well for stable economic environments.",
      "Quadratic trend models capture accelerating or decelerating growth patterns. This model is ideal when your export data shows changing growth momentum, such as rapid expansion followed by stabilization, or vice versa."
    )
    
    div(class = "model-explanation",
        h4("Why ", model_names[best_model], " is the Best Fit"),
        p(explanations[best_model]),
        p("This model achieved the best fit to your historical data with an RMSE of ", 
          round(min(c(rmse_arima, rmse_linear, rmse_quadratic)), 4), 
          ", indicating the most accurate representation of your export patterns.")
    )
  })
  
  # Global compare – latest top/bottom tables and bar plot
  latest_df <- reactive({
    exports |> group_by(country, code) |> filter(year == max(year)) |> ungroup()
  })
  
  output$bar_top <- renderPlotly({
    df <- latest_df() |> arrange(desc(exports_pct_gdp)) |> slice_head(n = 15)
    p <- ggplot(df, aes(reorder(code, exports_pct_gdp), exports_pct_gdp)) +
      geom_col() + coord_flip() +
      labs(x = NULL, y = "% of GDP", title = paste0("Top 15 countries by exports % of GDP (", latest_year, ")")) +
      theme_minimal(base_size = 13)
    ggplotly(p, tooltip = c("x","y"))
  })
  
  output$table_latest <- renderDT({
    latest_df() |> arrange(desc(exports_pct_gdp)) |> mutate(`% of GDP` = round(exports_pct_gdp, 2)) |>
      select(Country = country, Code = code, Year = year, `% of GDP`) |>
      datatable(rownames = FALSE, options = list(pageLength = 12))
  })
  
  # Placeholder map (kept simple): show Rwanda vs EAC peers text chart
  output$map_stub <- renderPlotly({
    eac <- c("RWA","UGA","TZA","KEN","BDI","COD","SSD","SOM","ETH")
    df <- latest_df() |> mutate(region = ifelse(code %in% eac, "EAC/Neighbors", "Other"))
    df2 <- df |> mutate(is_rwanda = ifelse(code == "RWA", "Rwanda", "Peer")) |> filter(code %in% c("RWA","UGA","TZA","KEN","BDI"))
    p <- ggplot(df2, aes(reorder(code, exports_pct_gdp), exports_pct_gdp, fill = is_rwanda)) +
      geom_col() + coord_flip() +
      labs(x = NULL, y = "% of GDP", title = paste0("EAC Snapshot (", latest_year, ")"), fill = NULL) +
      theme_minimal(base_size = 13)
    ggplotly(p, tooltip = c("x","y","fill"))
  })
  
  # Alerts & policy text
  output$alert_banner <- renderUI({
    # compute forecast CAGR vs threshold
    d <- exports |> filter(code == input$country) |> arrange(year)
    tsx <- ts(d$exports_pct_gdp, start = min(d$year), frequency = 1)
    fit <- auto.arima(tsx)
    h <- input$forecast_h
    fc <- forecast::forecast(fit, h = h)
    hist_last <- tail(d$exports_pct_gdp, 1)
    fut_last <- as.numeric(tail(fc$mean, 1))
    yrs <- h
    cagr <- if(!is.na(hist_last) && hist_last > 0) (((fut_last/hist_last)^(1/yrs))-1)*100 else NA
    
    if(!is.na(cagr) && cagr >= input$alert_threshold){
      div(class = "alert alert-success", style = "font-weight:600;",
          paste0("Alert: Forecast CAGR ", sprintf("%.1f", cagr), "% ≥ threshold (", input$alert_threshold, "%). Potential export acceleration!"))
    } else if(!is.na(cagr)){
      div(class = "alert alert-warning", style = "font-weight:600;",
          paste0("Heads-up: Forecast CAGR ", sprintf("%.1f", cagr), "%. Consider targeted interventions."))
    } else {
      div(class = "alert alert-info", "Insufficient data for alert computation.")
    }
  })
  
  output$policy_html <- renderUI({
    # simple rule-based recommendations from relative position vs peers
    df <- latest_df()
    rw <- df |> filter(code == input$country) |> pull(exports_pct_gdp)
    med <- median(df$exports_pct_gdp, na.rm = TRUE)
    above <- !is.na(rw) && rw >= med
    HTML(paste0(
      "<ul>",
      if(above) {
        paste0(
          "<li><b>Scale competitive niches:</b> Double-down on high-value services (ICT, tourism, logistics) and specialty agrifoods (tea, coffee, horticulture).</li>",
          "<li><b>Deepen trade facilitation:</b> Fast-track single-window customs, paperless cross-border processes and bonded logistics hubs.</li>",
          "<li><b>Finance for exporters:</b> Expand export credit guarantees and FX risk cover for SMEs.</li>")
      } else {
        paste0(
          "<li><b>Diversify:</b> Reduce dependence on a few commodities by supporting light manufacturing (textiles, agro-processing) and digital services.</li>",
          "<li><b>Lower costs:</b> Invest in cold-chain, dry ports, and smart corridors to cut time-to-export.</li>",
          "<li><b>Market entry:</b> Use targeted trade missions and e-commerce platforms for niche product discovery.</li>")
      },
      "<li><b>Skills-to-export:</b> Align TVET and youth bootcamps with exporter needs (quality standards, packaging, cross-border e-commerce).</li>",
      "<li><b>Standards & certification:</b> Subsidize ISO/HACCP/GlobalG.A.P. and fast-track labs/testing.</li>",
      "</ul>"))
  })
  
  output$sme_html <- renderUI({
    HTML("<ul>
      <li><b>Youth Export Sprints:</b> 8-week cohorts that help startups launch on regional marketplaces, with micro-grants for first shipments.</li>
      <li><b>SME Export Clinics:</b> Monthly clinics on contracts, quality, and trade finance with banks and logistics partners.</li>
      <li><b>Digital Market Scouts:</b> Student teams that scrape demand signals and match Rwandan suppliers to buyers.</li>
      <li><b>Supplier Development:</b> Link cooperatives to anchor exporters via long-term offtake and shared quality labs.</li>
    </ul>")
  })
}

shinyApp(ui, server)