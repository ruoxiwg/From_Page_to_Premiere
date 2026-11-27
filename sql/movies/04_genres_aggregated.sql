-- Movies · Step 4 — KPIs per genre
-- One row per standard genre with average KPIs and quartile ranks (1 = top 25%).

WITH base AS (
    SELECT
        *,
        IF(gross_worldwide_usd IS NOT NULL AND budget_usd IS NOT NULL,
           gross_worldwide_usd - budget_usd, NULL)          AS profit_usd,
        RANK() OVER (ORDER BY title)                         AS title_id
    FROM `project-da-le-wagon.dbt_lparadis.stg_Movies_transform_merged_standard_genres`
),

genres_aggregated AS (
    SELECT
        genres,
        ROUND(AVG(rating), 2)                                AS avg_rating,
        ROUND(AVG(meta_score), 2)                            AS avg_meta_score,
        ROUND(AVG(vote_count), 0)                            AS avg_vote_count,
        ROUND(AVG(gross_worldwide_usd), 0)                   AS avg_gross_worldwide_usd,
        ROUND(AVG(budget_usd), 0)                            AS avg_budget_usd,
        ROUND(AVG(profit_usd), 0)                            AS avg_profit_usd,
        STRING_AGG(DISTINCT award_type, ', ' ORDER BY award_type) AS award_types_list,
        ROUND(SUM(total_wins), 0)                            AS total_wins,
        ROUND(SUM(total_nominations), 0)                     AS total_nominations,
        COUNT(title_id)                                      AS nb_title_id
    FROM base
    GROUP BY genres
)

SELECT
    *,
    -- Popularity inputs
    NTILE(4) OVER (ORDER BY avg_rating DESC)                 AS rank_rating,
    NTILE(4) OVER (ORDER BY avg_vote_count DESC)             AS rank_vote_count,
    NTILE(4) OVER (ORDER BY nb_title_id DESC)                AS rank_nb_title_id,
    -- Prestige inputs
    NTILE(4) OVER (ORDER BY avg_meta_score DESC)             AS rank_meta_score,
    NTILE(4) OVER (ORDER BY COALESCE(SAFE_DIVIDE(total_wins, total_wins + total_nominations), 0) DESC) AS rank_success_ratio,
    NTILE(4) OVER (ORDER BY total_wins + total_nominations DESC) AS rank_total_awards_activity,
    -- Financial inputs
    NTILE(4) OVER (ORDER BY avg_gross_worldwide_usd DESC)    AS rank_gross,
    NTILE(4) OVER (ORDER BY avg_budget_usd DESC)             AS rank_budget,
    NTILE(4) OVER (ORDER BY avg_profit_usd DESC)             AS rank_profit,
    IF(COALESCE(award_types_list, '') <> '', 1, 0)           AS has_award_type
FROM genres_aggregated
ORDER BY avg_profit_usd DESC
