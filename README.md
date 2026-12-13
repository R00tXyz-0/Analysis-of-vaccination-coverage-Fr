# Vaccination Coverage Analysis (France, infants, 2018–2025)

Identifies the French départements with persistently low infant vaccination
coverage and maps the regional averages for 2025.

## Data

`Data/projet_couverture_vaccinale_SYNTHETIQUE.csv` — one row per département,
year, vaccine and age of measurement (8, 21 or 33 months).

- **Coverage rates (`taux_couverture`)**: real values from Santé publique France
  (SNDS-DCIR, dataset *Couvertures vaccinales du nourrisson*, département level,
  published on Odissé).
- **Columns starting with `syn_`**: synthetic socio-economic and healthcare-access
  variables, generated for the project. They are **not** real data and are not
  used by the scripts below.
- `Data/gadm/gadm41_FRA_2_pk.rds`: GADM département boundaries (map background).

## Project structure

```
Data/                  CSV data + GADM boundaries
visualisations/        generated figures (PNG)
graphiques_couverture_vaccinale.R   minimal script: the 3 figures only
analyse_couverture_vaccinale.R      full pipeline (optional): exploration, tables, figures
```

## Output

| File | Content |
|---|---|
| `visualisations/01_persistance_departements.png` | 17 départements most often among the 10 lowest-coverage ones, as a share of years |
| `visualisations/02_couverture_par_vaccin.png` | 15 lowest average coverages for each vaccine |
| `visualisations/13_carte_regionale_avec_pourcentages.png` | Map of average coverage by region, 2025 |

## Limitations

- Vaccines given free in PMI centres are not recorded in the SNDS, so some
  coverage rates (hexavalent, pneumococcal 3 doses, MMR 2 doses) are probably
  underestimated.
- Some départements are excluded or missing for certain vaccines (e.g. Seine-Saint-Denis,
  Guyane, Mayotte).
- The map shows the 13 metropolitan regions only; the overseas regions have no
  geometry in the map background.
- Guyane has only 2 of the 6 vaccines in 2025, so its regional average is not
  comparable with the others.
- Vaccines are not all measured every year, so averaging them across years
  mixes different sets of vaccines; the scripts compare departments within the
  same year, age, vaccine and dose schedule.
