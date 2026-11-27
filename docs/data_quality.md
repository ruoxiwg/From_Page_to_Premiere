# Data Quality Audit

After the demo day, every KPI shown in the dashboard was recomputed in BigQuery and Python (pandas), directly from the project tables. This document lists what was checked, what was found, and how it was handled.

## 1. Movies overview

| KPI | Dashboard | Recomputed (`Movies_dataset`, BigQuery) | Status |
|---|---|---|---|
| Number of films | 15.6k | 15,601 | ✅ |
| Public rating (avg) | 6.3 | 6.33 | ✅ |
| Press rating (avg, /10) | 5.8 | 5.84 | ✅ |
| Budget (avg) | $30M | $30.2M | ✅ |

## 2. Adapted films vs. all films

Recomputed with a single query on `Movies_dataset`, flagging the films present in `Analyse_a_global`:

| KPI | Adapted (n = 1,910) | All (n = 15,601) | Not adapted (n = 13,691) | Adapted vs all |
|---|---|---|---|---|
| Profit (avg) | $73.6M | $52.3M | $47.3M | **+41%** |
| Nominations (avg) | 24.2 | 14.5 | 12.8 | **+67%** |
| Vote count (avg) | 110.7k | 48.4k | 39.7k | **+129%** |
| Public rating | 6.41 | 6.33 | 6.32 | **+1.3%** |
| Press rating (Metascore) | 57.5 | 58.4 | 58.6 | **−1.5%** |

**Finding 1, mislabelled comparison:** the dashboard showed *Public rating 6.4 · −1.5%*, while the overall average is 6.33, so a public-rating change of −1.5% was impossible. The −1.5% is in fact the change in **press rating** (57.5 vs 58.4). The comparison was wired to the wrong metric.

**Finding 2, unconverted currencies:** the adaptations table (`Analyse_a_global`) contained a few budgets in local currency labelled as USD (e.g. *Fateless*: 2.5bn; *The Master and Margarita*: 1.2bn rubles; *Half of a Yellow Sun*: 1.27bn naira). These were cleaned in `Movies_dataset` but not in the adaptations table, so the dashboard showed an average profit of $66.2M (+25%) instead of $73.6M (+41%).

**Fix:** both sides of every comparison now come from the same cleaned table (`Movies_dataset` + `is_adapted` flag).

**Narrative correction:** the demo-day story said that adapted films are rated lower by the public because fans are demanding. The data says public ratings are virtually identical; only **critics** are slightly harsher. The adaptation advantage lies in **audience size, award attention and profit**.

## 3. Books

| KPI | Dashboard | Recomputed | Status |
|---|---|---|---|
| Number of books | 24.1k | 24,088 | ✅ |
| Average rating | 4.0/5 | 3.97 | ✅ |
| English | 91.6% | 90.8% | ✅ (rounding / version) |
| Sagas | ~63% | 61.4% | ✅ |
| Saga vs non-saga final score | 43 vs 35 | 43 vs 35 | ✅ |
| Top-10 books already adapted | — | 9 / 10 | ✅ |
| Top-100 books already adapted | 62% | **52%** | ⚠️ to update |
| *Eragon* (book) scores /10 | pop 10 · prestige 8 · affective 8 · quality 7.6 · final 8.4 | pop 10 · prestige 8 · affective 9.2 · quality 2.8 · final 7.5 | ⚠️ hard-coded values to update |

## 4. Directors: reversed scale

The director indices (`Indice_popu`, `Indice_quali`, `Indice_renta`) are sums of three **decile ranks** where 1 = top 10%. Unlike the genre indices, they were not inverted: **for directors, lower = better** (3 = best, 30 = worst). Sanity check: Christopher Nolan scores 3 / 5 / 3, *The Room* director Tommy Wiseau 20 / 21 / 9.

**Finding:** the dashboard displays these indices as stacked bars, where a taller bar reads as "better", so the original director recommendations pointed at the wrong people.

**Fix:** the displayed index is converted to a score out of 10, `(33 − index) / 3`, so that higher = better, consistent with the genre and book scores. On Adventure adaptations, **Peter Jackson** scores 10 / 10 / 10, the only director in the top 10% on all three indices.

Also note that a director's indices are computed at director level (all genres combined); the genre filter only selects which directors are shown.

## 5. Known limitations
- Books are matched to films **by exact title**: *The Lightning Thief* is flagged "not adapted" although its film exists under a longer title, and TV adaptations (*Six of Crows*) are not covered. Both were excluded manually from the final recommendations.
- Profit = worldwide gross − production budget (no marketing costs, no streaming revenue).
- Goodreads *Best Books Ever* is biased toward popular English-language titles.
