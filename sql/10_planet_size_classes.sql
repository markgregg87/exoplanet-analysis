-- Planet size classes
-- Sorts every planet into a size class by radius (pl_rade, Earth radii),
-- then counts each class overall and by discovery method.
-- Size classes follow the Kepler mission bins (Borucki et al. 2011):
--   Earth-size < 1.25, Super-Earth 1.25-2, Neptune-size 2-6,
--   Jupiter-size 6-15, Larger than Jupiter 15+.
-- Each lower edge belongs to the larger class (2.0 = Neptune-size).


-- 1. How many planets are in each size class?
WITH planet_sizes (pl_name, pl_category) AS (
    SELECT pl_name,
           CASE WHEN pl_rade < 1.25 THEN 'Earth-size'
                WHEN pl_rade >= 1.25 AND pl_rade < 2 THEN 'Super-Earth'
                WHEN pl_rade >= 2 AND pl_rade < 6 THEN 'Neptune-size'
                WHEN pl_rade >= 6 AND pl_rade < 15 THEN 'Jupiter-size'
                WHEN pl_rade >= 15 THEN 'Larger than Jupiter'
                ELSE 'no radius'
           END
    FROM planets
)
SELECT pl_category,
       count(*) AS planets
FROM planet_sizes
GROUP BY pl_category
ORDER BY planets DESC;


-- 2. Size classes by discovery method (one row per method)
-- crosstab() comes from the tablefunc extension.
CREATE EXTENSION IF NOT EXISTS tablefunc;

SELECT *
FROM crosstab(
    'WITH planet_sizes (pl_name, discoverymethod, pl_category) AS (
         SELECT pl_name,
                discoverymethod,
                CASE WHEN pl_rade < 1.25 THEN ''Earth-size''
                     WHEN pl_rade >= 1.25 AND pl_rade < 2 THEN ''Super-Earth''
                     WHEN pl_rade >= 2 AND pl_rade < 6 THEN ''Neptune-size''
                     WHEN pl_rade >= 6 AND pl_rade < 15 THEN ''Jupiter-size''
                     WHEN pl_rade >= 15 THEN ''Larger than Jupiter''
                     ELSE ''no radius''
                END
         FROM planets
     )
     SELECT discoverymethod, pl_category, count(*)
     FROM planet_sizes
     GROUP BY discoverymethod, pl_category
     ORDER BY discoverymethod',

    'VALUES (''Earth-size''), (''Super-Earth''), (''Neptune-size''),
            (''Jupiter-size''), (''Larger than Jupiter''), (''no radius'')'
)
AS (discoverymethod varchar(50),
    earth_size bigint,
    super_earth bigint,
    neptune_size bigint,
    jupiter_size bigint,
    larger_than_jupiter bigint,
    no_radius bigint);
-- Blank cells = no planets of that size found by that method.