-- Movies · Step 1 — One row per film × raw genre
-- The raw `genres` column holds a comma-separated list; it is split into one row per genre.

WITH source AS (
    SELECT * FROM `project-da-le-wagon.dbt_lparadis.stg_Movies_transform__merge_movies_data`
)

SELECT
    * EXCEPT (genres),
    TRIM(genre_raw) AS genres
FROM source,
UNNEST(SPLIT(genres, ',')) AS genre_raw
WHERE TRIM(genre_raw) <> ''
