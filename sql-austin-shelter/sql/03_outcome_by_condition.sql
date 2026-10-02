-- =============================================================
-- Project:  Austin Animal Center - Intake & Outcome Analysis
-- File:     03_outcome_by_condition.sql
-- Author:   Samuel Bouquin
-- Updated:  2026-08-26
-- Tools:    MySQL 8.0 / MySQL Workbench
-- Run:      After 01_prepare_data.sql
--
-- Purpose:  Compare what actually happens to animals depending on
--           the condition they arrived in - adopted, transferred,
--           euthanized, and so on.
-- =============================================================

USE austin_shelter;

-- Raw counts weren't useful here because far more animals arrive in
-- normal condition than injured, so every category was dominated by
-- the same few outcome types. Percentages within each condition make
-- the comparison work: the numbers add to 100% inside "Injured",
-- inside "Sick" and inside "Normal" separately.
SELECT
    i.intake_condition,
    o.outcome_type,
    COUNT(*) AS total_outcomes,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY i.intake_condition),
        1
    ) AS pct_of_condition_group   -- This row's share of its own condition group
FROM austin_intakes AS i
JOIN austin_outcomes AS o
    ON  i.animal_id = o.animal_id
    AND o.`datetime` > i.`datetime`
WHERE i.intake_condition IN ('Normal', 'Injured', 'Sick')   -- 3 of the 20 conditions
GROUP BY i.intake_condition, o.outcome_type
ORDER BY i.intake_condition, pct_of_condition_group DESC;

-- Note this uses the plain join rather than the nearest-outcome CTE
-- from 02. It's measuring which outcomes happen rather than how long
-- they take, and duplicate pairings move percentages far less than
-- they move an average.
