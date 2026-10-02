-- =============================================================
-- Project:  Austin Animal Center - Intake & Outcome Analysis
-- File:     05_repeat_visit_animals.sql
-- Author:   Samuel Bouquin
-- Updated:  2026-08-26
-- Tools:    MySQL 8.0 / MySQL Workbench
-- Run:      After 01_prepare_data.sql
--
-- Purpose:  Count how many animals come through the shelter more
--           than once. This is also what put a number on the
--           problem that 02_length_of_stay.sql had to work around.
-- =============================================================

USE austin_shelter;

-- The gap between these two figures is the repeat-visit population.
SELECT
    COUNT(DISTINCT animal_id) AS unique_animals,
    COUNT(*)                  AS total_intake_events
FROM austin_intakes;

-- Every animal that came in more than once, most frequent first.
SELECT
    animal_id,
    COUNT(*) AS number_of_intakes
FROM austin_intakes
GROUP BY animal_id
HAVING COUNT(*) > 1
ORDER BY number_of_intakes DESC;

-- The list above is long, so this summarises it - how many animals
-- visited twice, how many three times, and so on. Easier to quote
-- in a sentence.
SELECT
    number_of_intakes,
    COUNT(*) AS animals_with_this_many_visits
FROM (
    SELECT animal_id, COUNT(*) AS number_of_intakes
    FROM austin_intakes
    GROUP BY animal_id
) AS visit_counts
GROUP BY number_of_intakes
ORDER BY number_of_intakes;

-- Breaking the same thing down by animal type, since "do cats or dogs
-- come back more often" seemed like the more useful version of the
-- question.
SELECT
    animal_type,
    number_of_intakes,
    COUNT(*) AS animals_with_this_many_visits
FROM (
    SELECT animal_id, animal_type, COUNT(*) AS number_of_intakes
    FROM austin_intakes
    GROUP BY animal_id, animal_type
) AS visit_counts
GROUP BY animal_type, number_of_intakes
ORDER BY animal_type, number_of_intakes;
