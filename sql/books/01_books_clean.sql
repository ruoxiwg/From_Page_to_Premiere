-- Books · Step 1 — Cleaning of the Goodreads "Best Books Ever" list
-- Keeps books with a valid page count, a latin-alphabet title and a mainstream format;
-- cleans list-like text fields and counts literary awards.

WITH with_pages AS (
    SELECT
        *,
        SAFE_CAST(REGEXP_REPLACE(pages, r'[^0-9]', '') AS INT64) AS pages_clean
    FROM `project-da-le-wagon.Books_transform.df_bbooks_clean`
    WHERE REGEXP_REPLACE(pages, r'[^0-9]', '') != ''      -- drop rows without any page number
)

SELECT
    title,
    series,
    author,
    description,
    `language`,
    main_genres,

    -- Remove list brackets and quotes: "['A', 'B']" -> "A, B"
    REGEXP_REPLACE(characters,  r"[\[\]']", "")        AS characters,
    REGEXP_REPLACE(awards,      r"[\[\]']", "")        AS awards_clean,
    REGEXP_REPLACE(main_genres, r"[\[\]']", "")        AS genres,

    -- Number of literary awards
    CASE
        WHEN awards IS NULL OR awards IN ('', '[]') THEN 0
        ELSE ARRAY_LENGTH(SPLIT(REGEXP_REPLACE(awards, r"[\[\]']", ""), ","))
    END                                                AS nb_awards,

    bookFormat                                         AS original_format,
    pages,
    publisher,

    -- First publication date when available, otherwise edition date
    COALESCE(firstPublishDate, publishDate)            AS final_publish_date,
    EXTRACT(YEAR FROM SAFE.PARSE_DATE('%m/%d/%y', COALESCE(firstPublishDate, publishDate))) AS publish_year,

    nb_people_rated,
    avg_rating_bbooks,
    likedPercent,
    bbeScore,
    bbeVotes,
    ratingsByStars,
    `5_stars`,
    `4_stars`,
    `3_stars`,
    `2_stars`,
    `1_star`

FROM with_pages
WHERE
    -- Latin-alphabet titles only
    REGEXP_CONTAINS(title, r'^[a-zA-Z0-9\s\.,!\?\'"\(\)\-&]+$')
    -- Mainstream print and digital formats
    AND bookFormat IN ('Paperback', 'Hardcover', 'ebook', 'Kindle Edition', 'Mass Market Paperback', 'Audiobook')
