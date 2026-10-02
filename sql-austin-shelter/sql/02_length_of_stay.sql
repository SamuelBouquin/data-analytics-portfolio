-- =============================================================
-- Project:  Austin Animal Center - Intake & Outcome Analysis
-- File:     02_length_of_stay.sql
-- Author:   Samuel Bouquin
-- Updated:  2026-08-26
-- Tools:    MySQL 8.0 / MySQL Workbench
-- Run:      After 01_prepare_data.sql
--
-- Purpose:  Work out how long animals stay at the shelter, and
--           whether that changes based on the condition they were
--           in when they arrived.
-- =============================================================

USE austin_shelter;

-- A fair number of animals show up in this data more than once -
-- repeat strays, or animals that got adopted and returned. Joining
-- on animal_id alone pairs every intake with every outcome for that
-- animal, so a 2015 intake was getting matched to a 2023 outcome and
-- counted as an eight-year stay. That pushed my first set of averages
-- way too high.
--
-- The CTE below fixes it by keeping only the earliest outcome that
-- happened after each intake.
WITH matched_visits AS (
    SELECT
        i.animal_id,
        i.intake_condition,
        i.animal_type,
        i.`datetime`      AS intake_date,
        MIN(o.`datetime`) AS outcome_date   -- Earliest outcome after this intake
    FROM austin_intakes   AS i
    JOIN austin_outcomes  AS o
        ON  i.animal_id = o.animal_id
        AND o.`datetime` > i.`datetime`     -- Only outcomes that came later
    GROUP BY
        i.animal_id,
        i.intake_condition,
        i.animal_type,
        i.`datetime`                        -- One row per visit, not per animal
)

-- Now average the stay length across each condition and animal type.
SELECT
    intake_condition,
    animal_type,
    COUNT(*) AS total_visits,
    ROUND(AVG(DATEDIFF(outcome_date, intake_date)), 1) AS avg_days_to_outcome
FROM matched_visits
GROUP BY intake_condition, animal_type
HAVING COUNT(*) >= 200    -- a few conditions only had 30-40 animals, and averaging
                          -- those next to a group of 56,000 made them look more
                          -- solid than they are. Medical/Cat sits exactly at 200,
                          -- so make sure to use >= rather than > to include it.
ORDER BY intake_condition, animal_type;      


-- Below is the version I wrote first, without the CTE. Running both and
-- comparing is what showed me how much the repeat animals were skewing
-- things. If you want to see the difference, uncomment the /* */ syntax 
-- and run it after the CTE version above - the counts come out higher 
-- because each intake gets paired with every later outcome for that animal, 
-- and the averages come out much higher too.

/* 
SELECT
     i.intake_condition,
     i.animal_type,
     COUNT(*) AS total_rows,
     ROUND(AVG(DATEDIFF(o.`datetime`, i.`datetime`)), 1) AS avg_days_to_outcome
FROM austin_intakes AS i
JOIN austin_outcomes AS o
     ON  i.animal_id = o.animal_id
     AND o.`datetime` > i.`datetime`
 GROUP BY i.intake_condition, i.animal_type
 HAVING COUNT(*) >= 200
 ORDER BY i.intake_condition, i.animal_type;
*/