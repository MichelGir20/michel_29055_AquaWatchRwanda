-- =====================================================================
-- Name        : Michel Girinshuti
-- Student ID  : 29055
-- Group       : Wednesday
-- Project     : AquaWatch Rwanda
-- Course      : INSY 8311 - Database Development with PL/SQL
-- Phase       : V - PL/SQL Development
-- Run as      : MICHEL_ADMIN in PDB WED_29055_MICHEL_AQUAWATCH_DB
-- =====================================================================
-- Business question: How does survey coverage in each district compare
-- with the preceding district alphabetically? LAG is comparison, not chronology.
WITH district_counts AS (
  SELECT d.district_name, COUNT(DISTINCT wp.water_point_id) AS water_points
  FROM districts d
  JOIN sectors s ON s.district_id = d.district_id
  JOIN cells c ON c.sector_id = s.sector_id
  JOIN villages v ON v.cell_id = c.cell_id
  JOIN water_points wp ON wp.village_id = v.village_id
  GROUP BY d.district_name
)
SELECT district_name, water_points,
       LAG(water_points) OVER (ORDER BY district_name) AS previous_district_count,
       water_points - LAG(water_points) OVER (ORDER BY district_name) AS difference_from_previous
FROM district_counts
ORDER BY district_name;
