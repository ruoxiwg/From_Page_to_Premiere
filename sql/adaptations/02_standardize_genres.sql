-- Adaptations · Step 2 — Standard genres
-- Maps 300+ raw IMDb sub-genres to 15 standard genres.
-- Lists include the spelling variants found in the raw data (trailing dots, typos).

WITH source_data AS (
    SELECT * FROM `project-da-le-wagon.dbt_lparadis.Merge_adapted_movie_transform_director_genres`
)

SELECT
    * EXCEPT (genres),
    CASE
        -- Romance
        WHEN genres IN ('Romance', 'Romantic Comedy', 'Feel-Good Romance', 'Dark Romance', 'Teen Romance', 'Steamy Romance', 'Tragic Romance', 'Holiday Romance', 'Romantic Epic', 'Coming-of-Age') THEN 'Romance'
        -- Fantasy
        WHEN genres IN ('Fantasy / Fantastique', 'Fantasy', 'Supernatural Fantasy', 'Dark Fantasy', 'Fairy Tale', 'Fantasy Epic', 'Sword & Sorcery', 'Sword & Sandal', 'Isekai', 'Fantasy.', 'Teen Fantasy', 'Kaiju') THEN 'Fantasy / Fantastique'
        -- Thriller
        WHEN genres IN ('Thriller', 'Crime', 'Mystery', 'Psychological Thriller', 'True Crime', 'Suspense Mystery', 'Whodunnit', 'Serial Killer', 'Conspiracy Thriller', 'Political Thriller', 'Erotic Thriller', 'Caper', 'Heist', 'Disaster', 'Cyber Thriller', 'Legal Thriller', 'Giallo', 'Gangster', 'Drug Crime', 'Heist (souvent lié au crime).', 'Psychological Drama', 'Bumbling Detective', 'Cozy Mystery', 'Hard-boiled Detective') THEN 'Thriller / Mystery '
        -- Science Fiction
        WHEN genres IN ('Science Fiction', 'Sci-Fi', 'Science-FiSpace Sci-Fi', 'Dystopian Sci-Fi', 'Alien Invasion', 'Sci-Fi Epic', 'Artificial Intelligence', 'Time Travel', 'Cyberpunk', 'Mecha', 'Steampunk','Steampunk.','Space Sci-Fi') THEN 'Science Fiction'
        -- Horror
        WHEN genres IN ('Horror', 'Psychological Horror', 'Teen Horror', 'Zombie Horror', 'Splatter Horror', 'Body Horror', 'Monster Horror', 'Found Footage Horror', 'Vampire Horror', 'B-Horror', 'Slasher Horror', 'Werewolf Horror', 'Witch Horror', 'Folk Horror.', 'Supernatural Horror', 'Folk Horror') THEN 'Horror'
        -- Adventure
        WHEN genres IN ('Adventure', 'Quest', 'Road Trip', 'Adventure Epic', 'Survival', 'Spy', 'Teen Adventure', 'Globetrotting Adventure', 'Jungle Adventure', 'Sea Adventure', 'Desert Adventure', 'Mountain Adventure', 'Urban Adventure', 'Swashbuckler.', 'Dinosaur Adventure', 'Swashbuckler') THEN 'Adventure'
        -- Drama
        WHEN genres IN ('Drama', 'Teen Drama', 'Epic', 'Political Drama', 'Showbiz Drama', 'Workplace Drama', 'Docudrama', 'Period Drama', 'Legal Drama', 'Financial Drama', 'Costume Drama', 'Medical Drama', 'Police Procedural', 'Tragedy', 'Slice of Life', 'Historical Epic.','Historical Epic', 'Cop Drame', 'History', 'Korean Drama', 'Prison Drama', 'Cop Drama') THEN 'Drama'
        -- Comedy
        WHEN genres IN ('Comedy', 'Dark Comedy', 'Satire', 'Slapstick', 'Parody', 'buddy comedy', 'Teen Comedy', 'Quirky Comedy', 'Raunchy Comedy', 'High-Concept Comedy', 'Holiday Comedy', 'Farce', 'Stoner Comedy', 'Buddy Comedy', 'Body Swap Comedy', 'Sketch Comedy', 'Sitcom', 'Bumbling Detective.', 'Screwball Comedy') THEN 'Comedy'
        -- Action
        WHEN genres IN ('Action', 'Action Epic', 'Martial Arts', 'Gun Fu', 'Buddy Cop', 'Car Action', 'Superhero', 'B-Action', 'One-Person Army Action', 'Kung Fu', 'Wuxia', 'Samurai', 'War Epic', 'Western', 'Contemporary Western', 'War', 'Western Epic') THEN 'Action'
        -- Documentary
        WHEN genres IN ('Documentary', 'News', 'Crime Documentary', 'Nature Documentary', 'Faith & Spirituality Documentary', 'Political Documentary', 'Food Documentary', 'Music Documentary', 'Sports Documentary', 'History Documentary', 'Military Documentary', 'Travel Documentary', 'Mockumentary', 'Reality TV', 'Talk Show', 'Science & Technology Documentary', 'Stand-Up') THEN 'Documentary'
        -- Family
        WHEN genres IN ('Family', 'Holiday', 'Holiday Family', 'Iyashikei.') THEN 'Family'
        -- Music
        WHEN genres IN ('Music', 'Musical', 'Pop Musical', 'Rock Musical', 'Jukebox Musical', 'Concert', 'Musical.') THEN 'Music'
        -- Animation
        WHEN genres IN ('Animation', 'Computer animation', 'anime', 'Animal aventure', 'Adult Animation', 'Hand-Drawn Animation', 'Stop Motion Animation', 'Computer Animation', 'Anime', 'Holiday Animation', 'Shōjo', 'Shōnen', 'Seinen.', 'Animal Aventure', 'Animal Adventure', 'Seinen', 'Iyashikei') THEN 'Animation'
        -- Sport
        WHEN genres IN ('Sport', 'Basketball', 'Football', 'Boxing', 'Extreme Sport', 'Motorsport', 'Water Sport', 'Soccer', 'Baseball.', 'Baseball') THEN 'Sport'
        -- Biography
        WHEN genres IN ('Biography') THEN 'Biography'
        ELSE 'Unclassified'
    END AS genres
FROM source_data
