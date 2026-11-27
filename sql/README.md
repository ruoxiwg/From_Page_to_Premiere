# SQL — BigQuery views

All analysis tables used by the dashboard are **BigQuery views**, built on top of cleaned and merged staging models. Files are numbered in execution order.

```
staging (cleaned & merged sources)
   │
   ├── movies/       01 explode genres → 02 movie table + profit → 03 map 300+ sub-genres to 15 genres
   │                 → 04 KPIs per genre → 05 genre indices → 06 director indices → 07 directors × genre
   │
   ├── adaptations/  same pipeline, restricted to films adapted from a book
   │
   └── books/        01 cleaning (page count, awards count, publish date, title alphabet, formats)
```

## How the indices are built

**Genres** (`05_genres_ranking.sql`) — each KPI is ranked in quartiles across genres with `NTILE(4)` (1 = top 25%). Each index sums three ranks and is inverted so that **higher = better** (range 3–9):

| Index | Inputs |
|---|---|
| Popularity | average rating · average vote count · number of films |
| Prestige | average Metascore · award success ratio · total award activity |
| Financial | average worldwide gross · average budget · average profit |

**Directors** (`06_directors_scores.sql`) — same three indices, computed per director on deciles with `NTILE(10)` (1 = top 10%). The raw index ranges from 3 (best) to 30 (worst) and is exposed as a **score out of 10** (higher = better):

```sql
ROUND((33 - indice_popu) / 3, 1) AS popularity_score   -- 10 = top 10% on all three inputs
```

Definitions: `profit = gross_worldwide − budget` (only when both are known) · `success_ratio = wins / (wins + nominations)`.

> Queries were refactored and documented after the project for readability; the logic is unchanged.
