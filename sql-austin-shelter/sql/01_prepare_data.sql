-- =============================================================
-- Project:  Austin Animal Center - Intake & Outcome Analysis
-- File:     01_prepare_data.sql
-- Author:   Samuel Bouquin
-- Updated:  2026-08-26
-- Tools:    MySQL 8.0 / MySQL Workbench
-- Run:      After both CSVs have been imported
--
-- Purpose:  Convert the text date columns into real dates, add
--           indexes on the join column, and check that the import
--           actually worked before running any analysis.
-- =============================================================

USE austin_shelter;

SET SQL_SAFE_UPDATES = 0;   -- Workbench blocks UPDATEs that hit every row

-- The dates come in as text because neither file's format is
-- something MySQL recognises on its own. Importing straight into a
-- DATETIME column just fills it with NULLs and doesn't tell you why,
-- so the raw text lands in its own column and gets converted here.
ALTER TABLE austin_intakes  ADD COLUMN `datetime` DATETIME AFTER datetime_raw;
ALTER TABLE austin_outcomes ADD COLUMN `datetime` DATETIME AFTER datetime_raw;
ALTER TABLE austin_outcomes ADD COLUMN date_of_birth DATE AFTER date_of_birth_raw;

-- The two files store dates completely differently, which I only
-- found by opening them. Intakes uses the US style with AM/PM:
--   10/01/2013 07:51:00 AM
UPDATE austin_intakes
SET `datetime` = STR_TO_DATE(datetime_raw, '%m/%d/%Y %h:%i:%s %p');

-- Outcomes uses ISO format on a 24-hour clock:
--   2013-12-02T00:00:00
-- and about 3,600 rows have a "-05:00" timezone offset stuck on the
-- end. Cutting the string to its first 19 characters handles both
-- versions with one statement.
UPDATE austin_outcomes
SET `datetime` = STR_TO_DATE(LEFT(datetime_raw, 19), '%Y-%m-%dT%H:%i:%s');

UPDATE austin_outcomes
SET date_of_birth = STR_TO_DATE(date_of_birth_raw, '%Y-%m-%d');

-- Both tables have around 174,000 rows, so joining them without an
-- index on animal_id takes minutes instead of seconds.
CREATE INDEX idx_intakes_animal_id  ON austin_intakes  (animal_id);
CREATE INDEX idx_outcomes_animal_id ON austin_outcomes (animal_id);

-- Checks. Worth running every time - a bad import looks exactly like
-- a good one until a query comes back empty.
SELECT COUNT(*) AS intake_rows  FROM austin_intakes;   -- expect 173,812
SELECT COUNT(*) AS outcome_rows FROM austin_outcomes;  -- expect 173,775

-- These three should all be 0. Anything higher means a date format
-- above didn't match, and STR_TO_DATE returns NULL without erroring.
SELECT COUNT(*) AS unparsed_intake_dates  FROM austin_intakes  WHERE `datetime` IS NULL;
SELECT COUNT(*) AS unparsed_outcome_dates FROM austin_outcomes WHERE `datetime` IS NULL;
SELECT COUNT(*) AS unparsed_birth_dates   FROM austin_outcomes WHERE date_of_birth IS NULL;

-- Both should run October 2013 to early May 2025. A date in 1970 or
-- in the future means something parsed wrong without going NULL.
SELECT MIN(`datetime`) AS earliest, MAX(`datetime`) AS latest FROM austin_intakes;
SELECT MIN(`datetime`) AS earliest, MAX(`datetime`) AS latest FROM austin_outcomes;

-- There are 20 different intake conditions. 03_outcome_by_condition
-- only uses three of them, so this confirms the spelling first.
SELECT intake_condition, COUNT(*) AS total_intakes
FROM austin_intakes
GROUP BY intake_condition
ORDER BY total_intakes DESC;

SET SQL_SAFE_UPDATES = 1;


-- Optional scratch query. The checks above produce eight separate result
-- tabs; this returns the same information as one grid, which is easier to
-- read and to screenshot. UNION ALL stacks separate queries into a single
-- output - they just need matching column counts, which is why the numbers
-- get cast to text so they can share a column with the date ranges.
-- Not needed to prepare the data. Commented out so it doesn't run by accident.


/* SELECT 'intake_rows' AS validation_check, CAST(COUNT(*) AS CHAR) AS result FROM austin_shelter.austin_intakes
UNION ALL SELECT 'outcome_rows', CAST(COUNT(*) AS CHAR) FROM austin_shelter.austin_outcomes
UNION ALL SELECT 'unparsed_intake_dates', CAST(COUNT(*) AS CHAR) FROM austin_shelter.austin_intakes WHERE `datetime` IS NULL
UNION ALL SELECT 'unparsed_outcome_dates', CAST(COUNT(*) AS CHAR) FROM austin_shelter.austin_outcomes WHERE `datetime` IS NULL
UNION ALL SELECT 'unparsed_birth_dates', CAST(COUNT(*) AS CHAR) FROM austin_shelter.austin_outcomes WHERE date_of_birth IS NULL
UNION ALL SELECT 'intake_date_range', CONCAT(MIN(`datetime`), ' to ', MAX(`datetime`)) FROM austin_shelter.austin_intakes
UNION ALL SELECT 'outcome_date_range', CONCAT(MIN(`datetime`), ' to ', MAX(`datetime`)) FROM austin_shelter.austin_outcomes;
*/ 