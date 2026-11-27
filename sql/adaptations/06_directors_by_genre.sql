-- Adaptations · Step 6 — Directors by genre
-- One row per genre × director: number of films and director scores (out of 10).
-- Used by the "Which director?" page, filtered on one genre and sorted by film count.

SELECT
    TRIM(genres)                AS genres,
    directors,
    COUNT(DISTINCT title)       AS nb_films,
    popularity_score,
    prestige_score,
    financial_score
FROM `project-da-le-wagon.Analyse_adaptation.Analyse_a_movies_directors_genres_stand_rank`
GROUP BY 1, 2, 4, 5, 6
ORDER BY directors, nb_films DESC
