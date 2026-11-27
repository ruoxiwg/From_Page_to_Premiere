-- Adaptations · Step 5 — Director indices
-- Director-level indices, joined back to every film × genre row.
-- Each input is ranked in deciles (1 = top 10%), so the raw indices range from
-- 3 (best) to 30 (worst). They are also exposed as scores out of 10 (higher = better).

WITH base_films AS (
    SELECT
        *,
        IF(gross_worldwide_usd IS NOT NULL AND budget_usd IS NOT NULL,
           gross_worldwide_usd - budget_usd, NULL)          AS profit_usd
    FROM `project-da-le-wagon.Analyse_adaptation.Analyse_a_directors_stand_genres`
),

-- 1. Aggregate KPIs per director (all genres combined)
directors_stats AS (
    SELECT
        directors,
        ROUND(AVG(rating), 2)                                AS avg_rating,
        ROUND(AVG(meta_score), 2)                            AS avg_meta_score,
        ROUND(AVG(vote_count), 0)                            AS avg_vote_count,
        ROUND(AVG(gross_worldwide_usd), 0)                   AS avg_gross_worldwide_usd,
        ROUND(AVG(budget_usd), 0)                            AS avg_budget_usd,
        ROUND(AVG(profit_usd), 0)                            AS avg_profit_usd,
        SUM(total_wins)                                      AS total_wins,
        SUM(total_nominations)                               AS total_nominations,
        COUNT(DISTINCT title)                                AS nb_films
    FROM base_films
    GROUP BY directors
),

-- 2. Decile ranks (1 = top 10%)
ranked AS (
    SELECT
        *,
        NTILE(10) OVER (ORDER BY avg_rating DESC)            AS rank_rating,
        NTILE(10) OVER (ORDER BY avg_vote_count DESC)        AS rank_vote_count,
        NTILE(10) OVER (ORDER BY nb_films DESC)              AS rank_nb_films,
        NTILE(10) OVER (ORDER BY avg_meta_score DESC)        AS rank_meta_score,
        NTILE(10) OVER (ORDER BY COALESCE(SAFE_DIVIDE(total_wins, total_wins + total_nominations), 0) DESC) AS rank_success_ratio,
        NTILE(10) OVER (ORDER BY total_wins + total_nominations DESC) AS rank_total_awards_activity,
        NTILE(10) OVER (ORDER BY avg_gross_worldwide_usd DESC) AS rank_gross,
        NTILE(10) OVER (ORDER BY avg_budget_usd DESC)        AS rank_budget,
        NTILE(10) OVER (ORDER BY avg_profit_usd DESC)        AS rank_profit
    FROM directors_stats
),

-- 3. Indices (3 = best, 30 = worst)
indices AS (
    SELECT
        *,
        rank_nb_films + rank_rating + rank_vote_count                          AS indice_popu,
        rank_meta_score + rank_success_ratio + rank_total_awards_activity      AS indice_quali,
        rank_gross + rank_budget + rank_profit                                 AS indice_renta
    FROM ranked
)

-- 4. Join back to films and expose scores out of 10 (10 = best)
SELECT
    bf.*,
    i.indice_popu,
    i.indice_quali,
    i.indice_renta,
    ROUND((33 - i.indice_popu)  / 3, 1)                      AS popularity_score,
    ROUND((33 - i.indice_quali) / 3, 1)                      AS prestige_score,
    ROUND((33 - i.indice_renta) / 3, 1)                      AS financial_score,
    i.nb_films
FROM base_films AS bf
LEFT JOIN indices AS i USING (directors)
ORDER BY i.indice_popu, bf.title
