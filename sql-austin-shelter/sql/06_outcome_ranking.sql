-- =============================================================
-- Project:  Austin Animal Center - Intake & Outcome Analysis
-- File:     06_outcome_ranking.sql
-- Author:   Samuel Bouquin
-- Updated:  2026-08-26
-- Tools:    MySQL 8.0 / MySQL Workbench
-- Run:      After 01_prepare_data.sql
--
-- Purpose:  Rank the most common outcomes separately for each type
--           of animal, so dogs and cats can be compared directly.
-- =============================================================

USE austin_shelter;

-- Splitting this into two steps - count first, rank second - was
-- easier to follow than nesting it all into one query.
WITH outcome_counts AS (
    SELECT
        animal_type,
        outcome_type,
        COUNT(*) AS total_outcomes
    FROM austin_outcomes
    GROUP BY animal_type, outcome_type
)
SELECT
    animal_type,
    outcome_type,
    total_outcomes,
    RANK() OVER (PARTITION BY animal_type ORDER BY total_outcomes DESC) AS outcome_rank
    -- Ranking restarts for each animal type, so dogs and cats each
    -- get their own 1, 2, 3
FROM outcome_counts
ORDER BY animal_type, outcome_rank;

-- Used RANK() rather than ROW_NUMBER() because tied counts should
-- share a position instead of one being picked arbitrarily.
