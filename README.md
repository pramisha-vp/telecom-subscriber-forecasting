# Telecom Subscriber Analysis and Forecasting Using Time Series Models

## 1. Project Overview

This project presents a comparative time series analysis of monthly telecom subscriber trends across India and Kerala.

The study focuses on four major telecom operators — Airtel, BSNL, Jio, and Vodafone Idea (VI). Historical subscriber data is analysed using statistical forecasting techniques to understand operator-wise trends and generate future subscriber estimates.

Three time series forecasting models are compared:

- ARIMA (AutoRegressive Integrated Moving Average)
- Holt's Linear Trend Method
- ETS (Error, Trend and Seasonality)

The analysis is implemented using R.

## 2. Project Objectives

- Examine monthly subscriber trends across India and Kerala.
- Compare the forecasting performance of ARIMA, Holt, and ETS models.
- Evaluate models using RMSE, MAE, and MAPE.
- Perform residual diagnostics using the Ljung-Box test.
- Identify suitable forecasting models for each operator and region.
- Generate monthly subscriber forecasts for 2025.

## 3. Dataset Description

The study uses monthly telecom subscriber datasets covering:

| Geographic Region | Telecom Operators |
|---|---|
| India | Airtel, BSNL, Jio, VI |
| Kerala | Airtel, BSNL, Jio, VI |

**Dataset variables include:**
- Year
- Month
- Operator-wise subscriber counts

The original datasets are not included in this repository.

## 4. Tools and Technologies

| Category | Tools |
|---|---|
| Programming Language | R |
| Time Series Models | ARIMA, Holt, ETS |
| Data Analysis | R |
| Accuracy Evaluation | RMSE, MAE, MAPE |
| Residual Diagnostics | Ljung-Box Test |
| Visualisation | Time Series and Forecast Plots |

## 5. Methodology

The analysis follows these stages:

1. Data preparation and organisation.
2. Construction of monthly time series.
3. Training and testing data separation.
4. Model fitting using ARIMA, Holt, and ETS.
5. Forecast accuracy comparison.
6. Residual diagnostic evaluation.
7. Selection of forecasting models.
8. Generation of 12-month forecasts for 2025.

The final 12 months of historical observations were used as the validation period.

## 6. Model Performance Comparison

The following table presents the selected models and their validation accuracy.

| Region | Operator | Selected Model | RMSE | MAE | MAPE (%) |
|---|---|---|---:|---:|---:|
| India | Airtel | Holt | 6,657,435.71 | 4,667,438.42 | 1.21 |
| India | BSNL | ETS | 3,271,169.04 | 2,803,281.12 | 3.11 |
| India | Jio | ETS | 19,114,835.57 | 13,683,321.99 | 2.94 |
| India | VI | ETS | 3,384,149.19 | 2,595,023.78 | 1.23 |
| Kerala | Airtel | ARIMA | 161,352.97 | 108,519.44 | 1.24 |
| Kerala | BSNL | Holt | 218,718.48 | 176,314.70 | 2.02 |
| Kerala | Jio | ETS | 188,298.86 | 169,263.11 | 1.56 |
| Kerala | VI | Holt | 314,185.42 | 291,158.31 | 2.19 |

## 7. Selected Forecasting Models

| Region | Airtel | BSNL | Jio | VI |
|---|---|---|---|---|
| India | Holt | ETS | ETS | ETS |
| Kerala | ARIMA | Holt | ETS | Holt |

## 8. Forecast Results – 2025

The selected models were used to generate monthly subscriber forecasts from January to December 2025.

### India – Forecast Summary

| Operator | January 2025 | December 2025 |
|---|---:|---:|
| Airtel | 386,306,058 | 397,296,062 |
| BSNL | 91,632,438 | 91,045,717 |
| Jio | 465,886,019 | 471,698,851 |
| VI | 206,559,689 | 199,383,070 |

### Kerala – Forecast Summary

| Operator | January 2025 | December 2025 |
|---|---:|---:|
| Airtel | 8,919,501 | 9,232,524 |
| BSNL | 8,695,300 | 8,313,190 |
| Jio | 10,725,566 | 10,813,577 |
| VI | 12,947,736 | 12,084,284 |

*Note: These values represent model-generated forecasts, not actual observed subscriber counts.*

## 9. Key Observations

- Different forecasting techniques were selected for different operators and regions.
- ETS was selected for several operator-region combinations.
- Airtel showed an increasing forecast trend in both India and Kerala.
- BSNL showed a gradual declining forecast trend in both regions.
- Jio showed a gradual increase in forecast subscriber counts.
- VI showed a declining forecast trend in both regions.

## 10. Project Outcomes

This study demonstrates how statistical time series models can be applied to real-world telecommunications data.

The comparison of multiple forecasting methods provides insights into operator-wise subscriber trends and highlights the importance of model evaluation in time series forecasting.

## 11. Future Scope

- Compare forecast values with actual subscriber data for 2025.
- Explore additional statistical and machine learning forecasting methods.
- Extend the analysis to more regions and telecom operators.
- Investigate long-term subscriber trends and structural changes.

---

**Project Domain:** Statistics | Time Series Analysis | Forecasting

**Programming Language:** R

**Models:** ARIMA | Holt | ETS



