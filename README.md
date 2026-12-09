# Exoplanet Analysis

Exploring NASA's catalog of confirmed exoplanets with SQL, with Power BI and Python to come.

## Questions
- How have exoplanet discoveries changed over time, and which methods found them?
- Which known planets are most Earth-like, and how close are they?
- How complete is the data, and what do the gaps leave out?

## Data
NASA Exoplanet Archive, Planetary Systems Composite Parameters table (pscomppars), pulled 11/13/2026.
https://exoplanetarchive.ipac.caltech.edu

## Tools
PostgreSQL 18, pgAdmin 4

## Files
- data/pscomppars.csv: 6,470 planets, 17 columns
- sql/01_create_and_load.sql: creates the planets table and loads the CSV
- sql/02_discovery_overview.sql: total planets, planets and percent by discovery method, discoveries by year
- sql/03_earth_like_candidates.sql: Earth-like candidates, missing data, and how the candidates were found
- sql/04_export_earth_like.sql: exports the Earth-like candidates to a CSV
- sql/05_planet_size_stats.sql: average vs. median radius, radius quartiles
- sql/06_multi_candidate_systems.sql: pairs of Earth-like candidates in the same system, and a one-row-per-system summary with counts and planet names
- sql/07_most_earth_like.sql: ranks Earth-like candidates by how close they are to Earth in size and temperature
- sql/08_methods_and_facilities.sql: discovery methods by decade, top discovery facilities, median planet size by method
- sql/09_data_quality.sql: checks discovery method labels, counts missing values in key columns, and breaks down missing temperature and radius by discovery method
- sql/10_planet_size_classes.sql: sorts planets into size classes by radius and counts each class overall and by discovery method
- sql/11_mass_radius_and_esi.sql: mass vs. radius correlation and regression, closest Earth-like candidates per discovery method, project score vs. Earth Similarity Index
- sql/12_discovery_pace.sql: planets found per year, running total, and year-over-year change
- results/earth_like_candidates.csv: the 33 Earth-like candidates, closest first

## Findings

### Discoveries overview
- 6,470 confirmed planets (as of 11/13/2026)
- Transit found 4,799 (74.2%); Radial Velocity found 1,205 (18.6%); Microlensing found 294 (4.5%)
- 2016 had the most discoveries of any year

### Methods and facilities
- Discovery methods shifted over time: radial velocity found 90% of 1990s planets and 76% in the 2000s; transit took over in the 2010s (83%) and still leads in the 2020s (70%), while microlensing grew from 80 to 204 planets.
- Nine facilities found 100 or more planets and account for 87% of all discoveries. Kepler alone found 43%; with its K2 mission, 52%. Kepler, TESS, and K2 together found 67%.

### Planet sizes
- Median planet radius is 2.86 Earth radii, but the average is 5.85. A minority of large gas giants pulls the average up, so the median better describes a typical planet.
- Radius quartiles: 25% of planets are under 1.85 Earth radii, and 25% are over 11.9 (about Jupiter-sized)
- Transit planets are small (median 2.46 Earth radii), while radial velocity, microlensing, and imaging planets are mostly giants (medians 12-13 Earth radii). Those three methods measure mass, not size, so most of their radii in this table are estimated from mass (Chen & Kipping 2017 mass-radius relation), which bunches giant planets near the same radius.
- Grouped into the Kepler mission's size classes (Borucki et al. 2011, with the top class left open-ended), Neptune-size planets are the most common: Neptune-size (2-6 Earth radii) 2,446 (37.8%), Jupiter-size (6-15) 1,932 (29.9%), Super-Earth (1.25-2) 1,210 (18.7%), Earth-size (under 1.25) 588 (9.1%), larger than Jupiter (15 and up) 244 (3.8%), and 50 with no radius.
- Transit found 93% of Earth-size planets (546 of 588) and 94% of Super-Earths (1,132 of 1,210). Radial velocity (67%) and microlensing (74%) mostly found Jupiter-size planets, though most of their radii are estimated from mass (see above).
- Imaging found only giants: 94 of its 98 planets are Jupiter-size or larger, since a planet has to be large and bright to be photographed directly.

### Mass and radius
- Across 6,396 planets with both values, mass and radius are only loosely linked on a straight line (r = 0.446, r² = 0.199).
- Below 100 Earth masses, mass is a strong predictor of radius (r = 0.872; mass explains 76% of the variation in radius). Above 100, it predicts nothing (r = -0.062): giant planets stay close to Jupiter's size no matter how massive they get.
- On log scales the link is much tighter (r = 0.917, r² = 0.841), since mass and radius follow a power law rather than a straight line.
- Caveat: many radii in this table are estimated from mass (Chen & Kipping 2017), which likely makes the link look tighter than it really is.

### Earth-like candidates
- 33 planets are Earth-like in both size (0.8-1.6 Earth radii) and equilibrium temperature (180-310 K), about 0.5% of all planets
- Transit found more of them (19 vs. 14), but all 10 closest were found by radial velocity. Transit surveys like Kepler looked at distant stars; radial velocity works best on bright, nearby stars.
- Closest Earth-like candidate: Proxima Cen b, 4.2 light-years
- 6 star systems have more than one Earth-like candidate. TRAPPIST-1 has three (e, f, and g); GJ 1002, GJ 1061, Kepler-1649, Teegarden's Star, and TOI-700 have two each.
- Ranked by combined closeness to Earth's size and temperature, Wolf 1069 b (1.08 Earth radii, 250 K) and TRAPPIST-1 e (0.92 Earth radii, 250 K) are nearly tied as the most Earth-like candidates.
- All 14 radial velocity candidates are within 41 light-years, while transit candidates reach out to 2,073. Even the closest transit system (TRAPPIST-1, 40.5 ly) would rank 14th among radial velocity candidates.
- Compared with the Earth Similarity Index (ESI, based on starlight received and radius), the project's size-and-temperature score barely agrees (r = -0.250). The score's 255 K target favors planets that get only about 65% of Earth's starlight, such as Wolf 1069 b and TRAPPIST-1 e. By ESI, planets receiving close to Earth's starlight rise to the top, led by Teegarden's Star b (ESI 0.968).

### Pace of discovery
- The 6,470 planets span 1992-2026 (none listed for 1993). Only 498 (7.7%) were found through 2010.
- Two years stand out: 2014 (872 planets) and 2016 (1,504, the most of any year). Both match batch validations of Kepler candidates: 715 planets in multi-planet systems announced in February 2014 (Rowe et al. 2014) and 1,284 planets validated statistically in May 2016 (Morton et al. 2016). Those two years account for 2,376 planets (36.7%).
- The running total passed half of all known planets (3,235) during 2016.
- Since 2018, yearly counts have ranged from 194 to 564 (average 312). 2026 already has 380 as of the 11/13/2026 data pull, the most since 2021.
- Percent change swings wildly around the batch years (+870.3% in 2016, then -89.9% in 2017), so the yearly counts and running total describe the trend better than percent change.

### Data quality
- All 11 discovery method labels are clean (no stray spaces or characters), and together they cover all 6,470 planets.
- Missing values: equilibrium temperature 540 (8.3%), radius 50 (0.8%), mass 31 (0.5%), distance 28 (0.4%).
- Microlensing accounts for 287 of the 540 missing temperatures (53%); about 98% of microlensing planets have no temperature. Their host stars are faint and distant and rarely well measured, so temperature-based screens like the Earth-like filter effectively leave microlensing planets out.
- Radius gaps are small and spread out: radial velocity has 37 of the 50 (about 3% of its planets), and transit has just 1, since transits measure size directly.

## Earth-like criteria
A planet counts as an Earth-like candidate if it passes two filters: size and temperature.

- **Radius 0.8 to 1.6 Earth radii**
  - Upper limit: Rogers (2015) found that most planets at 1.6 Earth radii and larger are too low in density to be made of rock and iron alone. They likely have thick gas layers (mini-Neptunes).
  - The Habitable Worlds Catalog uses the same 1.6 upper limit for its conservative sample (0.5 to 1.6 Earth radii).
  - Lower limit: 0.8 is stricter than the catalog's 0.5, to stay closer to Earth's size. Smaller planets have weaker gravity and may not hold an atmosphere (like Mars).
- **Equilibrium temperature 180 to 310 K**
  - Earth's equilibrium temperature is about 255 K. This range is a rough window around that value, chosen for this project, not a published standard.
  - Equilibrium temperature ignores the atmosphere. Venus would pass this filter, but its surface is about 735 K.
  - Formal catalogs use the habitable zone (starlight received) instead. A future version of this project may compare pl_insol against habitable zone limits.

These are screening filters, so the results are candidates, not habitable planets.

## Caveats
- 540 planets have no equilibrium temperature and 50 have no radius, so they couldn't be checked against the Earth-like filters. Most of the missing temperatures are microlensing planets (see Data quality).
- Equilibrium temperature is calculated from starlight alone and ignores atmosphere (Earth's is about 255 K, versus about 288 K actual).
- Small, cool planets are the hardest to detect, so these counts reflect what has been found, not what exists.

## Column units
- pl_rade: Earth radii; pl_bmasse: Earth masses
- pl_eqt: equilibrium temperature, Kelvin
- pl_orbper: orbital period, days; pl_orbsmax: distance from star, AU
- pl_insol: starlight received, Earth = 1
- st_teff: star temperature, Kelvin; st_rad, st_mass: Sun = 1
- sy_dist: distance, parsecs (1 pc = 3.26 light-years)

## References
- Rogers, L. A. (2015). Most 1.6 Earth-Radius Planets Are Not Rocky. The Astrophysical Journal, 801, 41. https://arxiv.org/abs/1407.4457
- Borucki, W. J., et al. (2011). Characteristics of Planetary Candidates Observed by Kepler. II. Analysis of the First Four Months of Data. The Astrophysical Journal, 736, 19. https://arxiv.org/abs/1102.0541
- PHL @ UPR Arecibo. The Habitable Worlds Catalog. https://phl.upr.edu/hwc
- Chen, J., & Kipping, D. (2017). Probabilistic Forecasting of the Masses and Radii of Other Worlds. The Astrophysical Journal, 834, 17. https://arxiv.org/abs/1603.08614
- Schulze-Makuch, D., et al. (2011). A Two-Tiered Approach to Assessing the Habitability of Exoplanets. Astrobiology, 11, 1041-1052. https://arxiv.org/abs/1110.5486
- Rowe, J. F., et al. 2014, "Validation of Kepler's Multiple Planet Candidates. III: Light Curve Analysis & Announcement of Hundreds of New Multi-planet Systems," ApJ, 784, 45
- Morton, T. D., et al. 2016, "False Positive Probabilities for all Kepler Objects of Interest: 1284 Newly Validated Planets and 428 Likely False Positives," ApJ, 822, 86
