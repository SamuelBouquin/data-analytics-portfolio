-- =============================================================
-- Project:  Austin Animal Center - Intake & Outcome Analysis
-- File:     04_seasonal_intake_patterns.sql
-- Author:   Samuel Bouquin
-- Updated:  2026-08-26
-- Tools:    MySQL 8.0 / MySQL Workbench
-- Run:      After 01_prepare_data.sql
--
-- Purpose:  Find out which months are busiest for intakes, and
--           whether cats and dogs follow different patterns.
-- =============================================================

USE austin_shelter;

-- The date range here isn't a whole number of years - the data runs
-- October 2013 to May 2025. That means June through September only
-- appear 11 times in the file while every other month appears 12,
-- so raw monthly totals understate summer by roughly 8%. Summer is
-- also when kitten season shows up, so the gap was hiding the exact
-- pattern I was looking for.
--
-- Limiting this to complete calendar years puts every month on the
-- same footing.
SELECT
    MONTH(`datetime`) AS intake_month,   -- 1-12, year ignored so months pool
    animal_type,
    COUNT(*) AS total_intakes
FROM austin_intakes
WHERE animal_type IN ('Cat', 'Dog')
  AND YEAR(`datetime`) BETWEEN 2014 AND 2024   -- 11 full years, no partials
GROUP BY MONTH(`datetime`), animal_type
ORDER BY animal_type, intake_month;
