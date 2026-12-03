-- 09_data_quality.sql
-- Data quality checks on the planets table
-- (NASA Exoplanet Archive, Planetary Systems Composite).

-- 1. Discovery method labels: check for stray characters or near-duplicates.
--    length() exposes hidden spaces or quote marks that would split one method into two groups.
SELECT discoverymethod,
       length(discoverymethod) AS name_length,
       count(*) AS planets
FROM planets
GROUP BY discoverymethod
ORDER BY planets DESC;
-- Result: 11 clean labels covering all 6,470 planets; Transit = 4,799.

-- 2. Missing values in key columns.
SELECT count(*) AS total_planets,
       count(*) - count(pl_rade)   AS missing_radius,
       count(*) - count(pl_bmasse) AS missing_mass,
       count(*) - count(pl_eqt)    AS missing_temp,
       count(*) - count(sy_dist)   AS missing_distance
FROM planets;
-- Result: radius 50 (0.8%), mass 31 (0.5%), equilibrium temperature 540 (8.3%), distance 28 (0.4%).

-- 3. Missing equilibrium temperature by discovery method.
SELECT discoverymethod,
       count(*) AS missing_temp
FROM planets
WHERE pl_eqt IS NULL
GROUP BY discoverymethod
ORDER BY missing_temp DESC;
-- Result: microlensing accounts for 287 of the 540 (53%);
-- 287 of its 294 planets (~98%) have no temperature, so temperature-based screens
-- (like the Earth-like candidates) effectively exclude microlensing planets.

-- 4. Missing radius by discovery method.
SELECT discoverymethod,
       count(*) AS missing_radius
FROM planets
WHERE pl_rade IS NULL
GROUP BY discoverymethod
ORDER BY missing_radius DESC;
-- Result: radial velocity accounts for 37 of the 50 (74%), only ~3% of its 1,205 planets;
-- transit has just 1, since transits measure size directly. Radius gaps are small
-- and have little effect on radius-based screens; temperature is the main gap.