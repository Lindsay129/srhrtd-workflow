# SRHrTD Workflow

This repository contains MATLAB code for developing and validating SRHrTD, a 1 km surface air temperature dataset for glacierized high mountain regions of Central Asia covering 1980–2022.

## Requirements

- MATLAB
- Mapping Toolbox for GeoTIFF processing
- Statistics and Machine Learning Toolbox for random forest training

## Workflow

1. Use `downscale_era_pressure_level_temperature.m` to derive initial near-surface air temperatures from ERA5 pressure-level data and a reference DEM.
2. Use `prepare_station_cross_validation.m` to split the station input data into training and validation folds.
3. Use `train_random_forest.m` to fit the models and generate predictions for the selected folds.
4. Use `estimate_daily_monthly_residuals.m` to estimate residuals from daily and monthly station observations.
5. Use `validate_hourly_temperature.m` to evaluate hourly predictions with station-level residual corrections.

Input and output paths are passed as MATLAB function arguments. The repository also includes utilities for station-to-grid matching, predictor extraction, and ERA5 benchmark evaluation.

## Data availability

The monthly SRHrTD dataset and a January 1980 hourly example are available on [Zenodo](https://doi.org/10.5281/zenodo.21456052). The complete hourly dataset is available from the corresponding author upon reasonable request.
