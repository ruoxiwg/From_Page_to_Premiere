# 📚🎬 From Page to Premiere — Finding the Next Book-to-Film Masterpiece

> **Le Wagon Data Analytics — Final Project** · Batch #2196 · Paris · March 2026
> A multi-criteria scoring model that helps film producers identify the books with the highest cinematic potential — and recommends a budget range and a director to adapt them.

![Banner](images/banner.png)

### 🔗 [**Explore the interactive dashboard (Data Studio)**](https://datastudio.google.com/reporting/9cf1a9ea-c90c-458d-b43d-79f6473e93c4)

---

## 📑 Table of Contents
1. [Business Problem](#-business-problem)
2. [Data](#-data)
3. [Methodology — The Scoring Model](#-methodology--the-scoring-model)
4. [Key Insights](#-key-insights)
5. [Final Recommendation](#-final-recommendation)
6. [Tech Stack](#-tech-stack)
7. [Repository Structure](#-repository-structure)
8. [Data Quality & Limitations](#-data-quality--limitations)
9. [Team](#-team)

---

## 🎯 Business Problem

Film production is a high-risk business: studios can no longer afford to bet on the unknown. Book adaptations are a natural hedge — they arrive with a proven story and an already-engaged fan base.

But a 5-star book can still become a poorly received movie (*Eragon*, we're looking at you).

**Question:** *Among 24,000 books, which ones should a producer adapt next — with what budget, and which director?*

**Deliverable:** an interactive decision-support dashboard that
1. analyses what makes a film successful,
2. measures the "adaptation advantage",
3. scores every book on 4 dimensions,
4. and recommends books to adapt, with a budget range and director profiles.

---

## 🗂 Data

**Main sources**
- Movies: [IMDb movies — Kaggle (mohammedalsubaie)](https://www.kaggle.com/datasets/mohammedalsubaie/movies) · [IMDb movies dataset — Kaggle (ashpalsingh1525)](https://www.kaggle.com/datasets/ashpalsingh1525/imdb-movies-dataset)
- Books: [Goodreads *Best Books Ever* dataset — Zenodo](https://doi.org/10.5281/zenodo.4265096) · [Best Books 10k multi-genre — Kaggle](https://www.kaggle.com/datasets/ishikajohari/best-books-10k-multi-genre-data)
- Book → film adaptations (2000–2025): [Wikidata](https://www.wikidata.org)

Sources were merged, deduplicated and enriched in Python and BigQuery.

| Table | Content | Grain | Rows |
|---|---|---|---|
| `Movies_dataset` | films with ratings, awards and financials | 1 row per film (2000–2025) | **15,601** |
| `Analyse_a_global` | movies matched to a book | 1 row per adapted film | **1,910** |
| `bbooks_metrics_title_publisher` | Goodreads *Best Books Ever* books + scores | 1 row per book | **24,088** |
| `bbooks_genre_metrics` | same, exploded by genre | 1 row per book × genre | 36,841 |
| `Analyse_genres_ranking` / `Analyse_a_genres_ranking` | aggregated from movies | 1 row per standard genre (15) | 15 |
| `analyse_direct_genres_rank_only` / `analyse_a_direct_rank_only` | aggregated from movies | 1 row per genre × director | 29,595 / 4,610 |

➡️ Full column descriptions: [`docs/data_dictionary.md`](docs/data_dictionary.md)

**Main preparation steps:**
- 300+ raw IMDb sub-genres mapped to **15 standard genres** (e.g. *Psychological Thriller* → *Thriller / Mystery*).
- Profit computed as `gross_worldwide − budget`; budgets kept in USD only.
- Book genres harmonised into 12 "pillar" genres; target audience and saga flags extracted.
- **Romance excluded from book genre analyses:** it is attached to a large share of books on top of their main genre, which would inflate every ranking.
- Books matched to films to flag `adapted = Yes / No`.

---

## 🧮 Methodology — The Scoring Model

### What makes a good **movie**? 3 indices (computed per genre and per director)

| Index | Measures | Built from |
|---|---|---|
| **Popularity** | commercial reach through audience engagement | vote count, public rating, number of films |
| **Prestige / Quality** | critical recognition and longevity | press rating (Metascore), nominations, award wins |
| **Financial** | return on risk | worldwide gross, budget, profit |

- **Per genre:** each metric is ranked in quartiles (`NTILE(4)`), and each index = `12 − sum of 3 ranks` → range 3–9, **higher = better**.
- **Per director:** same logic on deciles (`NTILE(10)`), converted to a **score out of 10**: `(33 − sum of 3 ranks) / 3` → 10 = top 10% on all three metrics.

➡️ Full SQL and formulas: [`sql/`](sql/)

### What makes a good **book**? 4 scores (/25 each) → final score (/100)

| Score | Question | Built from |
|---|---|---|
| **Popularity** | *Is it read?* | number of Goodreads ratings |
| **Affective** | *Is it loved?* | % of 5-star ratings + *Best Books Ever* votes (readers who put it in their all-time top 10) |
| **Quality** | *Is it well written?* | average rating × "liked" percentage |
| **Prestige** | *Is it recognised?* | number of literary awards |

**Sanity check:** 9 of the 10 best-scored books have already been adapted (*The Hunger Games*, *Harry Potter*, *The Hate U Give*, *The Book Thief*…). The model is consistent with what the industry has already chosen.

---

## 💡 Key Insights

### 1. The movie market
- **15.6k films** (2000–2025) · average budget **$30M** · public rating **6.3/10** · press rating **5.8/10**.
- A "Top 5" of genres represents **~70%** of all genre tags; Drama remains #1 in volume, while Comedy and Romance decline and Thriller and Action gain ground in the streaming era.
- **Adventure, Animation, Sci-Fi and Fantasy** convert budget into profit best; **Drama** leads on prestige; **Adventure and Action** lead on popularity → *the right genre depends on what you optimise for.*

![Movies overview](images/movies_overview.png)

![Genre scores](images/genre_scores.png)

### 2. Adaptations: the "Robin" to cinema's Batman
Compared with the average film, a movie adapted from a book shows:

| KPI | Adapted films (n = 1,910) | All films (n = 15,601) | Difference |
|---|---|---|---|
| Average profit | $73.6M | $52.3M | **+41%** |
| Award nominations | 24.2 | 14.5 | **+67%** |
| Vote count (audience engagement) | 110.7k | 48.4k | **+129%** (×2.3) |
| Public rating | 6.41 | 6.33 | ≈ same (+1%) |
| Press rating (Metascore) | 57.5 | 58.4 | slightly lower (−1.5%) |

➡️ Adaptations don't get better reviews (critics are even slightly harsher) — they get **bigger audiences, more award attention and better returns**. The value of a book lies in its built-in fan base.

![Adapted films](images/adapted_films.png)

### 3. The literary goldmine
- **24.1k books** · average rating **4.0/5** · **92% in English** · **~2/3 part of a saga**.
- **Sagas score higher** than standalone books (final score 43 vs 35).
- Adapted books are the most **read** (popularity 14.6 vs 12.3 /25) and **loved**, not necessarily the best **written** (quality 12.1 vs 13.4 /25).
- **Fantasy, Sci-Fi and Historical Fiction** are the most represented genres among adapted books — yet only ~27% of Fantasy books have been adapted (vs ~42% for Drama and Classics) → **a large untapped pool**, which is exactly where the final recommendations come from.
- Page count is not a barrier: adapted books have a median of **330 pages**, the same as the rest.

![Books](images/book_exploration.png)

![Book recommendations](images/book_recommendations.png)

### 4. A good book ≠ a good movie: the *Eragon* case
| | Score | Details |
|---|---|---|
| 📖 Book | **7.5/10** — top 2% of 24k books | 1.4M+ Goodreads ratings · popularity 10/10 · affective 9.2/10 |
| 🎬 Movie (2006) | **3/10** | public rating 5.1/10 · Metascore 38/100 · $250M gross for a $100M budget |

The film made money but was panned by critics and fans, and the planned sequels were never made. The tool identifies a book's **potential**; it doesn't control the **execution** (director, screenplay, art direction).

![Eragon](images/eragon_example.png)

---

## 🎬 Final Recommendation

**Top 3 Adventure books not yet adapted to screen, ranked by final score**

| Rank | Book | Final score | Recommended budget |
|---|---|---|---|
| 🥇 | *The Name of the Wind* — Patrick Rothfuss | **8.9** | $55M – $150M |
| 🥈 | *An Ember in the Ashes* — Sabaa Tahir | **8.8** | $55M – $150M |
| 🥉 | *Illuminae* — Amie Kaufman & Jay Kristoff | **8.6** | $60M – $160M |

All three had their screen rights acquired by major studios (Lionsgate, Paramount, Warner Bros.), but none has reached the screen yet: the industry has spotted their potential, nobody has delivered it.

Budget range = interquartile range (25th–75th percentile) of the real budgets of book adaptations in the same genre (Adventure + Fantasy: 131 films; Adventure + Sci-Fi: 93 films).
Recommended director for Adventure adaptations: **Peter Jackson** — the only director among the 10 with the most adapted Adventure films to rank in the **top 10% on all three indices** (popularity, quality, financials), with *The Lord of the Rings* and *The Hobbit* as proof. Alternative: **Steven Spielberg** (top 10% on popularity and financials).

![Directors](images/directors.png)

![Final result](images/final_result.png)

> *"The next masterpiece has already been written. It's just waiting to be found."*

---

## ⚙️ Tech Stack

| Tool | Usage |
|---|---|
| Python (pandas) | cleaning, merging sources, book ↔ film matching, KPI audit |
| Google BigQuery (SQL) | staging, genre mapping, aggregations, score computation |
| Data Studio (formerly Looker Studio) | 12-page interactive dashboard |

---

## 📁 Repository Structure

```
.
├── README.md
├── images/                 # dashboard screenshots used in this README
├── docs/
│   ├── data_dictionary.md  # description of every table & column
│   └── data_quality.md     # post-project audit of the KPIs
├── sql/                    # BigQuery views: movies, adaptations, books (see sql/README.md)
├── data/sample/            # small extracts of each table (full data: see sources)
└── dashboard/              # full dashboard export (PDF)
```

---

## 🔍 Data Quality & Limitations

After the demo day, every KPI was re-audited against the underlying tables. Details in [`docs/data_quality.md`](docs/data_quality.md).

- **Unconverted currencies:** a few adapted films carried budgets in local currency (e.g. 2.5 billion "USD" for a Hungarian film) in the adaptations table, which pulled their average profit down → comparisons now use the cleaned movie table.
- **Single source of truth:** adapted and non-adapted films are compared within one table (`Movies_dataset` + an `is_adapted` flag), so both sides of every comparison share the same cleaning.
- **Title matching misses some adaptations:** books are matched to films by title, so *The Lightning Thief* (film: *Percy Jackson & the Olympians: The Lightning Thief*) and TV adaptations such as *Six of Crows* (*Shadow and Bone*) are flagged "not adapted". They were manually excluded from the recommendations; fuzzy matching and TV series are the obvious next step.
- **Selection bias:** the Goodreads *Best Books Ever* list over-represents popular, English-language titles (91%).
- **Profit ≠ return:** profit = gross − production budget; marketing costs and streaming revenue are not available.

**Next steps:** fuzzy title matching, TV series and streaming data, social buzz (BookTok), and adaptation-rights availability.

---

## 👥 Team

| Name | Links |
|---|---|
| **Ruoxi Wang** | [LinkedIn](https://www.linkedin.com/in/ruoxi-wang-157840175/) · [GitHub](https://github.com/ruoxiwg) |
| **Benja Razafimandimby** | [LinkedIn](https://www.linkedin.com/in/benja-razafimandimby/) |
| **Lucie Paradis** | [LinkedIn](https://www.linkedin.com/in/lucie-paradis-569ab714b/) |
| **Zoé Le Bras** | [LinkedIn](https://www.linkedin.com/in/zoelebras/) |
| **Quentin Morelle** | [LinkedIn](https://www.linkedin.com/in/quentin-morelle-666722150/) |

*Final project of the Le Wagon Data Analytics bootcamp — built in 2 weeks.*
