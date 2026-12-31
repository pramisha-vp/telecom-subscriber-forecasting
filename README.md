# Telecom Subscriber Forecasting – India and Kerala

## Project Overview

This project focuses on comparative time series analysis and forecasting of monthly telecom subscribers across India and Kerala.

Three forecasting approaches — **ARIMA, Holt's Linear Trend, and Exponential Smoothing (ETS)** — were evaluated to identify suitable models for different telecom operators.

The analysis examines subscriber trends for Airtel, BSNL, Jio, and Vodafone Idea (VI), generating monthly forecasts for 2025.

## Objectives

- Analyse monthly telecom subscriber trends across India and Kerala.
- Compare ARIMA, Holt, and ETS forecasting models.
- Evaluate model performance using statistical accuracy measures.
- Examine residuals using the Ljung-Box test.
- Identify suitable forecasting models for each operator and region.
- Generate 12-month subscriber forecasts for 2025.

## Dataset Description

The analysis uses monthly telecom subscriber data for four operators:

- Airtel
- BSNL
- Jio
- Vodafone Idea (VI)

The datasets cover two geographical levels:

- India
- Kerala

The data includes year, month, and operator-wise subscriber counts.

*Note: The original datasets are not included in this repository.*

## Tools and Technologies

- **Programming Language:** R
- **Time Series Modelling:** ARIMA, Holt, ETS
- **Data Analysis:** Data preparation and exploratory analysis
- **Model Evaluation:** RMSE, MAE, MAPE
- **Residual Diagnostics:** Ljung-Box Test
- **Visualisation:** Time series and forecast plots

## Methodology

The project follows these major steps:

1. Data preparation and monthly time series construction.
2. Handling initial zero observations in operator series.
3. Splitting the data into training and testing sets, using the final 12 months for validation.
4. Fitting ARIMA, Holt, and ETS models.
5. Evaluating forecast accuracy using RMSE, MAE, and MAPE.
6. Performing residual diagnostics using the Ljung-Box test.
7. Selecting models based on forecast accuracy and residual diagnostic results.
8. Refitting selected models using the available observations and generating 12-month forecasts for 2025.

## Model Evaluation and Results

The following models were selected based on the evaluation results:

| Region | Operator | Selected Model | RMSE | MAPE (%) |
|---|---|---|---:|---:|
| India | Airtel | Holt | 6,
