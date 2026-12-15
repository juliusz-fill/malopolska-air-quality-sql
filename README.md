# Małopolska Air Quality & Smog Analysis (SQL & Looker Studio)

End-to-end relational database design, SQL data analysis, and Business Intelligence dashboard evaluating daily **PM10** particulate matter concentrations across the Lesser Poland (Małopolska) region over a 12-year period (**2014–2025**).

## Project Overview & Dataset
- **Scale:** **81,176** daily air quality records across **37 cities** and **54 monitoring stations** (`2014-01-01` to `2025-12-31`).
- **Tech Stack:** MariaDB / MySQL, Navicat, Google Looker Studio.
- **Repository Structure:**
  - `01_schema.sql` — Normalized relational database schema (6 tables: `pomiary_dobowe`, `stacje`, `miasta`, `pogoda_dobowa`, `stacje_meteo`, `kalendarz`) with primary/foreign keys and performance indexes.
  - `02_views_and_queries.sql` — Analytical view (`v_pomiary_dzienne`) and multi-table SQL queries covering city rankings, anti-smog policy impact, weather/calendar correlations, and peak pollution episodes.
  - `sql_results.png` — Aggregated query output exported from MariaDB.
  - `dashboard.png` — Interactive Looker Studio BI dashboard.

## Key Analytical Findings
- **Regional Baseline & Extremes:** Across all 81,176 observations, the overall mean PM10 concentration is **30.68 µg/m³**, with a peak single-day reading of **444.44 µg/m³** recorded in Brzeszcze (`ul. Kościelna`) on February 15, 2017.
- **Most Polluted Municipalities (by Mean PM10):**
  1. **Brzeszcze:** 64.33 µg/m³ (38.5% of days exceeding the 50 µg/m³ EU daily threshold)
  2. **Proszowice:** 48.66 µg/m³ (36.3% of days > 50 µg/m³)
  3. **Kalwaria Zebrzydowska:** 43.18 µg/m³ (25.0% of days > 50 µg/m³)
  4. **Miechów:** 38.02 µg/m³ (15.7% of days > 50 µg/m³)
  5. **Nowy Targ:** 37.13 µg/m³ (20.7% of days > 50 µg/m³)
- **Policy & Weather Drivers:** Multi-table joins combining air quality, meteorological data (`pogoda_dobowa`), and calendar flags (`kalendarz`) confirm strong winter heating seasonality, sharp concentration spikes during sub-zero temperatures (`< 0°C`), and a measurable structural drop following municipal solid-fuel heating bans (`data_zakazu`).

## SQL Analytical Output
![SQL Query Results](sql_results.png)

## Interactive BI Dashboard (Looker Studio)
![Looker Studio Dashboard](dashboard.png)
