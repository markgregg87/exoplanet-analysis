-- Pace of discovery: planets found each year, the running total,
-- and the change from the previous year.
-- Note: no planets in this data were discovered in 1993,
-- so 1994 is compared with 1992.

WITH count_per_year AS (
    SELECT disc_year,
           count(*) AS planets_found
    FROM planets
    GROUP BY disc_year
)
SELECT disc_year,
       planets_found,
       sum(planets_found) OVER w AS running_total,
       lag(planets_found) OVER w AS prev_year_found,
       planets_found - lag(planets_found) OVER w AS change_from_prev_year,
       round(100.0 * (planets_found - lag(planets_found) OVER w)
             / lag(planets_found) OVER w, 1) AS pct_change
FROM count_per_year
WINDOW w AS (ORDER BY disc_year)
ORDER BY disc_year;

-- Results (data pulled 11/13/2026): 34 rows, 1992-2026; running total ends at 6,470.