# Coastal Water Quality in La Parguera, Puerto Rico 
Final Project OCN 682 

Author: Carolina V. Meléndez Declet,
cvmd@hawaii.edu, 
*University of Hawaiʻi at Mānoa; University of Puerto Rico–Mayagüez*

## About the Project 
This project explores spatial and temporal variability in seawater chemistry across five coral reef monitoring sites in La Parguera, Puerto Rico. The goal is to compare water-quality conditions between sites and examine how these conditions change throughout 2025.

## Data Collection 
Monthly seawater water quality measurements were collected from coral reef sites in La Parguera, Puerto Rico, between January and December 2025. The data was assembled by Catherine Hernández (University of Puerto Rico at Mayagüez).

## Repository Contents 

This repository contains the data, R code, and Quarto document used for this project.

- **`Data/`** – Original and processed water-quality datasets
- **`Scripts/`** – R scripts and Quarto documents used for the analysis
- **`Outputs/`** – Final figures and summary tables

## Reproducing the Analysis 

This project was created using R, RStudio, and Quarto.

**Required R packages:** `tidyverse`, `here`, `lubridate`, `respR`, `seacarb`, `patchwork`, `gt`, `sf`, `terra`, `maptiles`, `tidyterra`, and `ggspatial`.

## Final Outputs

The following outputs were created:

- **Figure 1:** Satellite map of the five coral reef monitoring sites.
- **Figure 2:** Seawater chemistry time-series plots throughout 2025.
- **Table 1:** Full-year water-quality summary statistics.
- **Table 2:** Water-quality comparison before and during *Sargassum* presence at Collado.
- **Processed Dataset:** `Data/Processed/UlvaFieldData_Processed.csv`
- **Final Quarto Report:** [Link here](https://01a25589-cb1d-07df-1f25-0183517956bb.share.connect.posit.cloud).




