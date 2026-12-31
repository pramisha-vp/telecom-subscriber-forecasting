
# ============================================================
# TELECOM SUBSCRIBER FORECASTING
# India and Kerala | ARIMA vs Holt vs ETS
# ============================================================


# 1. INSTALL AND LOAD PACKAGES
packages <- c("forecast", "ggplot2", "dplyr", "scales", "readxl")

new_packages <- packages[
  !packages %in% installed.packages()[, "Package"]
]

if (length(new_packages) > 0) {
  install.packages(new_packages)
}

library(forecast)
library(ggplot2)
library(dplyr)
library(scales)
library(readxl)

options(scipen = 999)
packages <- c("forecast", "ggplot2", "dplyr", "scales")

new_packages <- packages[
  !packages %in% installed.packages()[, "Package"]
]

if (length(new_packages) > 0) {
  install.packages(new_packages)
}

library(forecast)
library(ggplot2)
library(dplyr)
library(scales)

options(scipen = 999)


# 2. CHECK AND PREPARE DATASETS
data2 <- read_excel("C:/Users/prami/Downloads/telecom project analysis.xlsx",
                    sheet = "kerala wireless")
data1 <- read_excel("C:/Users/prami/Downloads/telecom project analysis.xlsx",
                   sheet = "monthly wireless")

# data1 = India
# data2 = Kerala

if (!exists("data1") || !exists("data2")) {
  stop("Please load the India dataset as data1 and Kerala dataset as data2.")
}

datasets <- list(
  India = as.data.frame(data1),
  Kerala = as.data.frame(data2)
)

carriers <- c("airtel", "bsnl", "jio", "vi")


prepare_data <- function(df, region) {
  
  required_columns <- c("year", "month", carriers)
  
  missing_columns <- setdiff(required_columns, names(df))
  
  if (length(missing_columns) > 0) {
    stop(
      paste(
        "Missing columns in", region, ":",
        paste(missing_columns, collapse = ", ")
      )
    )
  }
  
  df$year <- as.integer(df$year)
  
  df$month_num <- match(
    tolower(substr(as.character(df$month), 1, 3)),
    tolower(month.abb)
  )
  
  if (any(is.na(df$year)) || any(is.na(df$month_num))) {
    stop(paste("Invalid year or month values in", region))
  }
  
  df <- df %>%
    arrange(year, month_num)
  
  df
}


datasets <- lapply(
  names(datasets),
  function(region) {
    prepare_data(datasets[[region]], region)
  }
)

names(datasets) <- c("India", "Kerala")


# 3. CREATE MONTHLY TIME SERIES

create_series <- function(df, carrier, region) {
  
  values <- as.numeric(df[[carrier]])
  
  first_valid <- which(!is.na(values) & values > 0)[1]
  
  if (is.na(first_valid)) {
    return(NULL)
  }
  
  values <- values[first_valid:length(values)]
  
  years <- df$year[first_valid:nrow(df)]
  months <- df$month_num[first_valid:nrow(df)]
  
  if (anyNA(values)) {
    stop(
      paste(
        "Missing subscriber values after the first observation:",
        region, carrier
      )
    )
  }
  
  dates <- as.Date(
    sprintf("%04d-%02d-01", years, months)
  )
  
  if (anyDuplicated(dates)) {
    stop(paste("Duplicate monthly dates:", region, carrier))
  }
  
  if (length(values) < 25) {
    cat("Not enough observations:", region, carrier, "\n")
    return(NULL)
  }
  
  ts_data <- ts(
    values,
    start = c(years[1], months[1]),
    frequency = 12
  )
  
  list(
    ts_data = ts_data,
    dates = dates,
    values = values
  )
}


# 4. MODEL FITTING FUNCTION

fit_model <- function(model_name, series) {
  
  tryCatch({
    
    switch(
      model_name,
      
      ARIMA = auto.arima(series),
      
      Holt = holt(series, h = 12),
      
      ETS = ets(series)
      
    )
    
  }, error = function(e) {
    cat("Model fitting error:", model_name, "-", e$message, "\n")
    NULL
  })
}


# 5. GENERATE FORECASTS

get_forecast <- function(fit, model_name, horizon = 12) {
  
  tryCatch({
    
    if (model_name == "Holt") {
      fit
    } else {
      forecast(fit, h = horizon)
    }
    
  }, error = function(e) {
    NULL
  })
}


# 6. RESIDUAL DIAGNOSTICS

check_residuals <- function(fit) {
  
  model_object <- fit
  
  # Extract the underlying model from forecast objects
  if (
    inherits(fit, "forecast") &&
    !is.null(fit$model)
  ) {
    model_object <- fit$model
  }
  
  residual_values <- na.omit(
    as.numeric(residuals(fit))
  )
  
  if (length(residual_values) < 10) {
    return(NA_real_)
  }
  
  # Estimate model degrees of freedom
  if (inherits(model_object, "Arima")) {
    
    model_df <- length(model_object$coef)
    
  } else if (inherits(model_object, "ets")) {
    
    model_df <- length(model_object$par)
    
  } else {
    
    model_df <- 0
    
  }
  
  # Select Ljung-Box test lag
  lag_value <- min(
    24,
    floor(length(residual_values) / 5)
  )
  
  if (lag_value <= model_df) {
    return(NA_real_)
  }
  
  diagnostic <- tryCatch({
    
    Box.test(
      residual_values,
      lag = lag_value,
      fitdf = model_df,
      type = "Ljung-Box"
    )
    
  }, error = function(e) {
    NULL
  })
  
  if (is.null(diagnostic)) {
    return(NA_real_)
  }
  
  as.numeric(diagnostic$p.value)
}


# 7. MODEL EVALUATION

evaluation_list <- list()

evaluation_index <- 1

for (region in names(datasets)) {
  
  df <- datasets[[region]]
  
  for (carrier in carriers) {
    
    cat("\n====================================\n")
    cat(region, "-", toupper(carrier), "\n")
    cat("====================================\n")
    
    series_info <- create_series(
      df,
      carrier,
      region
    )
    
    if (is.null(series_info)) {
      next
    }
    
    ts_data <- series_info$ts_data
    
    # Last 12 months for validation
    train <- head(ts_data, length(ts_data) - 12)
    test <- tail(ts_data, 12)
    
    model_names <- c("ARIMA", "Holt", "ETS")
    
    for (model_name in model_names) {
      
      fit <- fit_model(model_name, train)
      
      if (is.null(fit)) {
        next
      }
      
      predicted <- get_forecast(fit, model_name)
      
      if (is.null(predicted)) {
        next
      }
      
      predicted_values <- as.numeric(predicted$mean)
      actual_values <- as.numeric(test)
      
      if (length(predicted_values) != 12) {
        next
      }
      
      errors <- actual_values - predicted_values
      
      rmse <- sqrt(mean(errors^2))
      mae <- mean(abs(errors))
      
      nonzero <- actual_values != 0
      
      mape <- if (any(nonzero)) {
        mean(
          abs(
            errors[nonzero] / actual_values[nonzero]
          )
        ) * 100
      } else {
        NA_real_
      }
      
      # Residual diagnostic
      p_value <- check_residuals(fit)
      
      diagnostic_status <- if (is.na(p_value)) {
        "Not available"
      } else if (p_value > 0.05) {
        "Pass"
      } else {
        "Fail"
      }
      
      evaluation_list[[evaluation_index]] <- data.frame(
        Region = region,
        Carrier = carrier,
        Model = model_name,
        RMSE = rmse,
        MAE = mae,
        MAPE = mape,
        Ljung_Box_P_Value = p_value,
        Diagnostic = diagnostic_status
      )
      
      evaluation_index <- evaluation_index + 1
      
      cat(
        model_name,
        "| RMSE:", round(rmse, 2),
        "| MAE:", round(mae, 2),
        "| MAPE:", round(mape, 3),
        "| Diagnostic:", diagnostic_status,
        "\n"
      )
    }
  }
}


# Combine model evaluation results

if (length(evaluation_list) == 0) {
  stop("No model evaluation results were generated.")
}

model_evaluation <- bind_rows(evaluation_list)


# 8. FINAL MODEL SELECTION AND FORECASTING

selection_list <- list()
forecast_list <- list()

selection_index <- 1
forecast_index <- 1

dir.create(
  "Final_Forecast_Plots",
  showWarnings = FALSE
)

dir.create(
  "Final_Forecast_Plots/India",
  showWarnings = FALSE
)

dir.create(
  "Final_Forecast_Plots/Kerala",
  showWarnings = FALSE
)


for (region in names(datasets)) {
  
  df <- datasets[[region]]
  
  for (carrier in carriers) {
    
    cat("\n------------------------------------\n")
    cat("FINAL MODEL:", region, "-", toupper(carrier), "\n")
    
    series_info <- create_series(
      df,
      carrier,
      region
    )
    
    if (is.null(series_info)) {
      next
    }
    
    ts_data <- series_info$ts_data
    
    # Results for the current operator and region
    current <- model_evaluation %>%
      filter(
        Region == region,
        Carrier == carrier
      )
    
    if (nrow(current) == 0) {
      next
    }
    
    # Select models passing residual diagnostics
    eligible <- current %>%
      filter(
        !is.na(Ljung_Box_P_Value),
        Ljung_Box_P_Value > 0.05
      )
    
    if (nrow(eligible) > 0) {
      
      selected <- eligible %>%
        slice_min(
          RMSE,
          n = 1,
          with_ties = FALSE
        )
      
      selection_status <- "Selected among diagnostic-pass models"
      
    } else {
      
      selected <- current %>%
        slice_min(
          RMSE,
          n = 1,
          with_ties = FALSE
        )
      
      selection_status <- "No model passed residual diagnostics"
      
    }
    
    best_model <- selected$Model[1]
    
    cat("Selected model:", best_model, "\n")
    cat("Selection status:", selection_status, "\n")
    
    # Refit selected model using complete data
    final_fit <- fit_model(
      best_model,
      ts_data
    )
    
    if (is.null(final_fit)) {
      next
    }
    
    final_fc <- get_forecast(
      final_fit,
      best_model,
      horizon = 12
    )
    
    if (is.null(final_fc)) {
      next
    }
    
    # Generate forecast dates
    last_date <- max(series_info$dates)
    
    forecast_dates <- seq.Date(
      from = last_date,
      by = "month",
      length.out = 13
    )[-1]
    
    forecast_values <- as.numeric(final_fc$mean)
    
    # Store forecast results
    forecast_list[[forecast_index]] <- data.frame(
      Region = region,
      Carrier = carrier,
      Month = forecast_dates,
      Forecast = forecast_values,
      Best_Model = best_model
    )
    
    forecast_index <- forecast_index + 1
    
    # Store final model selection
    selection_list[[selection_index]] <- data.frame(
      Region = region,
      Carrier = carrier,
      Selected_Model = best_model,
      RMSE = selected$RMSE[1],
      MAE = selected$MAE[1],
      MAPE = selected$MAPE[1],
      Diagnostic_P_Value = selected$Ljung_Box_P_Value[1],
      Selection_Status = selection_status
    )
    
    selection_index <- selection_index + 1
    
    
    # 9. FORECAST PLOTS
    
    p <- autoplot(final_fc) +
      
      labs(
        title = paste(
          region,
          "-",
          toupper(carrier),
          "Subscriber Forecast"
        ),
        subtitle = paste(
          "Selected Model:", best_model
        ),
        x = "Year",
        y = "Number of Subscribers"
      ) +
      
      scale_y_continuous(
        labels = scales::label_comma()
      ) +
      
      theme_minimal(base_size = 12) +
      
      theme(
        plot.title = element_text(
          face = "bold",
          size = 15
        ),
        plot.subtitle = element_text(
          size = 11
        ),
        axis.text = element_text(
          color = "black"
        )
      )
    
    plot_path <- paste0(
      "Final_Forecast_Plots/",
      region,
      "/",
      region,
      "_",
      toupper(carrier),
      "_Forecast.png"
    )
    
    ggsave(
      filename = plot_path,
      plot = p,
      width = 10,
      height = 6,
      dpi = 300
    )
    
    cat("Plot saved:", plot_path, "\n")
  }
}


# 10. COMBINE FINAL RESULTS

final_selection <- bind_rows(selection_list)

final_forecasts <- bind_rows(forecast_list)

if (nrow(final_selection) == 0 ||
    nrow(final_forecasts) == 0) {
  stop("Final selection or forecast results are empty.")
}


# 11. DISPLAY FINAL OUTPUTS

cat("\n\n====================================\n")
cat("MODEL EVALUATION\n")
cat("====================================\n")

print(model_evaluation)


cat("\n\n====================================\n")
cat("FINAL MODEL SELECTION\n")
cat("====================================\n")

print(final_selection)


cat("\n\n====================================\n")
cat("2025 FORECAST VALUES\n")
cat("====================================\n")

print(final_forecasts)


# 12. SAVE RESULT TABLES

write.csv(
  model_evaluation,
  "Model_Evaluation.csv",
  row.names = FALSE
)

write.csv(
  final_selection,
  "Final_Model_Selection.csv",
  row.names = FALSE
)

write.csv(
  final_forecasts,
  "2025_Subscriber_Forecasts.csv",
  row.names = FALSE
)


# 13. FINAL SUMMARY

cat("\n\n====================================\n")
cat("PROJECT COMPLETED\n")
cat("====================================\n")

cat("Models evaluated:", nrow(model_evaluation), "\n")
cat("Final models selected:", nrow(final_selection), "\n")
cat("Forecast values generated:", nrow(final_forecasts), "\n")
cat("Forecast plots generated:", nrow(final_selection), "\n")

cat("\nFiles saved:\n")
cat("- Model_Evaluation.csv\n")
cat("- Final_Model_Selection.csv\n")
cat("- 2025_Subscriber_Forecasts.csv\n")
cat("- Final_Forecast_Plots/ folder\n")

cat("\nForecasting analysis completed successfully.\n")
