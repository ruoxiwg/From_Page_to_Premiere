-- Adaptations · Step 1 — Films adapted from a book (one row per film)
-- Built from the movie table, matched with the book → film adaptations list (Wikidata).

SELECT
    *,
    IF(gross_worldwide_usd IS NOT NULL AND budget_usd IS NOT NULL,
       gross_worldwide_usd - budget_usd, NULL) AS profit_usd
FROM `project-da-le-wagon.dbt_qmorelle.stg_Adapted_Movies_matches_films_adaptations`
