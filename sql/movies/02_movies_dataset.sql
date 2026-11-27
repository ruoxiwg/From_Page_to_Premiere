-- Movies · Step 2 — Main movie table (one row per film, 2000–2025)
-- Adds profit, computed only when both gross and budget are known.

SELECT
    *,
    IF(gross_worldwide_usd IS NOT NULL AND budget_usd IS NOT NULL,
       gross_worldwide_usd - budget_usd, NULL) AS profit_usd,
    IF(gross_worldwide_usd IS NOT NULL AND budget_usd IS NOT NULL,
       gross_worldwide_usd, NULL)              AS gross_worldwide_if
FROM `project-da-le-wagon.dbt_lparadis.stg_Movies_transform__merge_movies_data`
