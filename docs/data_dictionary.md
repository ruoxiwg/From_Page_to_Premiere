# Data Dictionary

## Movies

### `Movies_dataset` — 15,601 rows · 1 row per film (2000–2025)
| Column | Description |
|---|---|
| `title`, `release_year`, `release_date`, `duration`, `mpa_rating` | film identification |
| `rating` | IMDb public rating (/10) |
| `meta_score` | Metascore, press rating (/100) |
| `vote_count` | number of IMDb votes, used as popularity |
| `award_type`, `total_wins`, `total_nominations` | awards (Oscar, BAFTA, other) |
| `directors`, `writers`, `stars`, `production_company` | people & companies |
| `genres` | raw IMDb genres and sub-genres, comma-separated |
| `primary_language`, `countries_origin`, `primary_filming_location` | geography |
| `budget_usd`, `opening_weekend_gross_usd`, `gross_worldwide_usd`, `gross_us_canada_usd` | financials (USD) |
| `profit_usd` | `gross_worldwide_usd − budget_usd` |
| `movie_link` | IMDb URL, **unique key** |

### `Analyse_a_global` — 1,910 rows · 1 row per film adapted from a book
Same columns as `Movies_dataset`, restricted to films matched to a Goodreads book.

### `stg_Movies_transform_merged_standard_genres` — 14,148 rows · 1 row per film × genre
Staging table: `genres_brut` (raw IMDb sub-genre) is mapped to `genres` (one of **15 standard genres**: Action, Adventure, Animation, Biography, Comedy, Documentary, Drama, Family, Fantasy / Fantastique, Horror, Music, Romance, Science Fiction, Sport, Thriller / Mystery).

### `Analyse_genres_ranking` / `Analyse_a_genres_ranking` — 15 rows · 1 row per standard genre (all films / adapted films)
| Column | Description |
|---|---|
| `avg_rating`, `avg_meta_score`, `avg_vote_count`, `avg_gross_worldwide_usd`, `avg_budget_usd`, `avg_profit_usd` | averages per genre |
| `total_wins`, `total_nominations`, `nb_title_ID` | totals per genre |
| `rank_*` | quartile rank (1 = best) of each metric across genres |
| `indice_popu` | **Popularity index**, from the vote count, rating and number-of-titles ranks |
| `indice_quali` | **Prestige / quality index**, from the Metascore, awards and success-ratio ranks |
| `indice_renta` | **Financial index**, from the gross, budget and profit ranks |

### `analyse_direct_genres_rank_only` / `analyse_a_direct_rank_only` — 29,595 / 4,610 rows · 1 row per genre × director
| Column | Description |
|---|---|
| `genres`, `directors` | standard genre, director |
| `nb_films` | number of films by this director in this genre |
| `popularity_score`, `prestige_score`, `financial_score` | director-level scores out of 10 (10 = top 10% on all three inputs) |

## Books

### `bbooks_metrics_title_publisher` — 24,088 rows · 1 row per book (Goodreads *Best Books Ever*)
| Column | Description |
|---|---|
| `title`, `publisher`, `publish_date`, `language`, `nb_pages` | book identification |
| `genres` | up to 12 harmonised genres, comma-separated |
| `public_cible` | target audience (General, Young Adult, Adult, Teen/Kids) |
| `saga` | part of a series (True/False) |
| `avg_rating` | Goodreads average rating (/5) |
| `nb_people_rated` | number of ratings |
| `pct_5_stars` … `pct_1_star`, `liked_percent` | rating distribution |
| `bbevotes`, `bbescore` | *Best Books Ever* list votes and score |
| `nb_awards` | literary awards |
| `adapted` | Yes / No: the book has a film adaptation in the movie dataset |
| `populare`, `quality`, `affective`, `volume_rank`, `purity_rank` | intermediate metrics |
| `popularity_score_final` | **Is it read?** (/25) |
| `affective_score_final` | **Is it loved?** (/25) |
| `quality_score_final` | **Is it well written?** (/25) |
| `prestige_score_final` | **Is it recognised?** (/25) |
| `final_score` | sum of the 4 scores (/100) |
| `book_segment` | General Catalog · Mass Market Best-Seller · Cult & Fan Favorites · High-Quality Discoveries · Award-Winning Prestige · Global Blockbuster |

### `bbooks_genre_metrics` — 36,841 rows · 1 row per book × pillar genre
Same metrics, exploded on `genre_pilier` for genre-level analysis.
