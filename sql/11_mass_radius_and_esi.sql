-- Finding 8: how planet mass relates to size, the closest Earth-like
-- candidates by discovery method, and how the project's Earth-like score
-- (07) compares with the Earth Similarity Index (ESI).

-- 1. Mass vs. radius across all planets with both values
SELECT count(*)                                         AS planet_count,
       round(corr(pl_rade, pl_bmasse)::numeric, 3)      AS radius_mass_r,
       round(regr_r2(pl_rade, pl_bmasse)::numeric, 3)   AS r_squared
FROM planets
WHERE pl_rade IS NOT NULL
  AND pl_bmasse IS NOT NULL;

-- 2. Same, split at 100 Earth masses (Saturn is about 95)
SELECT CASE WHEN pl_bmasse < 100 THEN 'Under 100'
            ELSE '100 or more'
       END                                              AS mass_group,
       count(*)                                         AS planet_count,
       round(corr(pl_rade, pl_bmasse)::numeric, 3)      AS radius_mass_r,
       round(regr_r2(pl_rade, pl_bmasse)::numeric, 3)   AS r_squared
FROM planets
WHERE pl_rade IS NOT NULL
  AND pl_bmasse IS NOT NULL
GROUP BY mass_group
ORDER BY mass_group DESC;

-- 3. Straight-line fit for planets under 100 Earth masses:
--    radius = intercept + slope * mass, with a 5 Earth-mass example
SELECT round(regr_slope(pl_rade, pl_bmasse)::numeric, 3)     AS slope,
       round(regr_intercept(pl_rade, pl_bmasse)::numeric, 3) AS intercept,
       round((regr_intercept(pl_rade, pl_bmasse)
            + regr_slope(pl_rade, pl_bmasse) * 5)::numeric, 3) AS radius_at_5_masses
FROM planets
WHERE pl_rade IS NOT NULL
  AND pl_bmasse IS NOT NULL
  AND pl_bmasse < 100;

-- 4. Power-law check: correlation on log10 of both values (all planets)
SELECT round(corr(log(pl_rade), log(pl_bmasse))::numeric, 3)    AS log_r,
       round(regr_r2(log(pl_rade), log(pl_bmasse))::numeric, 3) AS log_r_squared
FROM planets
WHERE pl_rade IS NOT NULL
  AND pl_bmasse IS NOT NULL;

-- 5. The 3 closest Earth-like candidates for each discovery method
--    (planets in the same system share a distance, so they tie)
WITH ranked_candidates AS (
    SELECT pl_name,
           discoverymethod,
           (sy_dist * 3.26156)::numeric(6,1) AS distance_ly,
           rank() OVER (PARTITION BY discoverymethod
                        ORDER BY sy_dist)    AS distance_rank
    FROM planets
    WHERE pl_rade BETWEEN 0.8 AND 1.6
      AND pl_eqt  BETWEEN 180 AND 310
)
SELECT *
FROM ranked_candidates
WHERE distance_rank <= 3
ORDER BY discoverymethod, distance_rank, pl_name;

-- 6. Project score (07) vs. Earth Similarity Index
--    ESI = 1 - sqrt(0.5 * [((S - 1)/(S + 1))^2 + ((R - 1)/(R + 1))^2])
--    S = starlight received (Earth = 1), R = radius (Earth = 1).
--    Higher ESI = more Earth-like; lower 07 score = more Earth-like.
--    rank_change > 0 means the planet ranks higher under ESI.
WITH candidate_scores AS (
    SELECT pl_name, pl_rade, pl_eqt, pl_insol,
           round(1 - sqrt(0.5 * (((pl_insol - 1) / (pl_insol + 1)) ^ 2
                               + ((pl_rade - 1) / (pl_rade + 1)) ^ 2)), 3) AS esi,
           round(abs(pl_rade - 1) + abs(pl_eqt - 255) / 255, 3)          AS score
    FROM planets
    WHERE pl_rade BETWEEN 0.8 AND 1.6
      AND pl_eqt  BETWEEN 180 AND 310
)
SELECT *,
       rank() OVER (ORDER BY esi DESC) AS esi_rank,
       rank() OVER (ORDER BY score)    AS score_rank,
       rank() OVER (ORDER BY score)
         - rank() OVER (ORDER BY esi DESC) AS rank_change
FROM candidate_scores
ORDER BY esi_rank, pl_name;

-- 7. How closely the two measures agree
WITH candidate_scores AS (
    SELECT round(1 - sqrt(0.5 * (((pl_insol - 1) / (pl_insol + 1)) ^ 2
                               + ((pl_rade - 1) / (pl_rade + 1)) ^ 2)), 3) AS esi,
           round(abs(pl_rade - 1) + abs(pl_eqt - 255) / 255, 3)          AS score
    FROM planets
    WHERE pl_rade BETWEEN 0.8 AND 1.6
      AND pl_eqt  BETWEEN 180 AND 310
)
SELECT round(corr(score, esi)::numeric, 3) AS score_esi_r
FROM candidate_scores;