-- Brewery analysis in BigQuery
-- Tables:
--   DataTest.clean_breweries  one row per brewery (output of notebooks/clean_breweries.ipynb), id is the primary key
--   DataTest.production       production per brewery, year and beer style; brewery_id points to clean_breweries.id


-- 1. Total beer production (liters) per state for the most recent year
SELECT
  b.state,
  SUM(p.production_liters) AS total_production
FROM `DataTest.production` p
JOIN `DataTest.clean_breweries` b
  ON p.brewery_id = b.id
WHERE p.year = (SELECT MAX(year) FROM `DataTest.production`)  -- most recent year
GROUP BY b.state
ORDER BY total_production DESC;


-- 2. Top 10 breweries by total production across all years
-- Grouped by id as well as name: some breweries share a name
-- (10 Barrel Brewing Co has three locations), and grouping by name alone adds them together.
SELECT
  b.id,
  b.name,
  SUM(p.production_liters) AS total_production
FROM `DataTest.production` p
JOIN `DataTest.clean_breweries` b
  ON p.brewery_id = b.id
GROUP BY b.id, b.name
ORDER BY total_production DESC
LIMIT 10;


-- 3. Total beer production per beer style in Colorado
SELECT
  p.beer_style,
  SUM(p.production_liters) AS total_production
FROM `DataTest.production` p
JOIN `DataTest.clean_breweries` b
  ON p.brewery_id = b.id
WHERE b.state = 'Colorado'
GROUP BY p.beer_style
ORDER BY total_production DESC;


-- 4. Average number of batches per brewery (per location, same reason as query 2)
SELECT
  b.id,
  b.name,
  AVG(p.num_batches) AS average_batches
FROM `DataTest.production` p
JOIN `DataTest.clean_breweries` b
  ON p.brewery_id = b.id
GROUP BY b.id, b.name
ORDER BY average_batches DESC;


-- 5. Top 5 beer styles by total production (one table)
SELECT
  beer_style,
  SUM(production_liters) AS total_liters
FROM `DataTest.production`
GROUP BY beer_style
ORDER BY total_liters DESC
LIMIT 5;


-- 6. Number of breweries per brewery type (one table)
SELECT
  brewery_type,
  COUNT(*) AS num_breweries
FROM `DataTest.clean_breweries`
GROUP BY brewery_type
ORDER BY num_breweries DESC;


-- 7. Total production per state, 2021–2023
SELECT
  b.state,
  SUM(p.production_liters) AS total_liters
FROM `DataTest.production` p
JOIN `DataTest.clean_breweries` b
  ON p.brewery_id = b.id
WHERE p.year BETWEEN 2021 AND 2023
GROUP BY b.state
ORDER BY total_liters DESC;


-- 8. The 4 breweries closest to downtown Denver
-- ST_GEOGPOINT takes longitude first, then latitude.
SELECT
  b.name,
  b.state,
  ROUND(ST_DISTANCE(
    ST_GEOGPOINT(b.longitude, b.latitude),
    ST_GEOGPOINT(-104.9903, 39.7392)  -- downtown Denver
  ) / 1000, 1) AS distance_km
FROM `DataTest.clean_breweries` b
ORDER BY distance_km
LIMIT 4;


-- 9. The state with the third most breweries
SELECT
  state,
  COUNT(*) AS num_breweries
FROM `DataTest.clean_breweries`
GROUP BY state
ORDER BY num_breweries DESC
LIMIT 1 OFFSET 2;  -- skip the first two


-- 10. How many brewery names contain a number?
SELECT
  CASE
    WHEN REGEXP_CONTAINS(name, r'\d') THEN 'Contains number'
    ELSE 'No number'
  END AS name_type,
  COUNT(*) AS brewery_count
FROM `DataTest.clean_breweries`
GROUP BY name_type;
