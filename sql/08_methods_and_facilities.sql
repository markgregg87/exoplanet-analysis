-- Discovery methods and facilities: how the way planets are found has
-- changed over time, which facilities found the most, and whether each
-- method tends to find different-sized planets.

-- 1. Planets found by each method, per decade
--    disc_year / 10 * 10 turns a year into its decade (2014 -> 2010),
--    since integer division drops the remainder.
SELECT disc_year / 10 * 10 AS decade,
       discoverymethod,
       count(*) AS planets
FROM planets
GROUP BY decade, discoverymethod
ORDER BY decade, planets DESC;

-- 2. Facilities that found 100 or more planets
--    HAVING filters groups after counting (WHERE can't use count).
SELECT disc_facility,
       count(*) AS planets
FROM planets
GROUP BY disc_facility
HAVING count(*) >= 100
ORDER BY planets DESC;

-- 3. Median planet radius (Earth radii) for each discovery method
--    Planets with no radius are left out. For methods that measure mass
--    rather than size (radial velocity, microlensing, imaging), most radii
--    in this table are estimated from mass by the NASA Exoplanet Archive.
SELECT discoverymethod,
       count(*) AS with_radius,
       round(percentile_cont(0.5) WITHIN GROUP (ORDER BY pl_rade)::numeric, 2)
           AS median_radius
FROM planets
WHERE pl_rade IS NOT NULL
GROUP BY discoverymethod
ORDER BY median_radius DESC;
