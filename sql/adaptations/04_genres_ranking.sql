-- Adaptations · Step 4 — Genre indices
-- Combines quartile ranks into 3 indices. Ranks are inverted (12 - sum) so that
-- higher = better. Range: 3 (bottom quartile on all inputs) to 9 (top quartile on all inputs).

SELECT
    *,
    12 - (rank_rating + rank_vote_count + rank_nb_title_id)                    AS indice_popu,
    12 - (rank_meta_score + rank_success_ratio + rank_total_awards_activity)   AS indice_quali,
    12 - (rank_gross + rank_budget + rank_profit)                              AS indice_renta
FROM `project-da-le-wagon.Analyse_adaptation.Analyse_a_genres`
ORDER BY indice_popu DESC
