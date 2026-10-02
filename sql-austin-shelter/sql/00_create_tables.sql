-- =============================================================
-- Project:  Austin Animal Center - Intake & Outcome Analysis
-- File:     00_create_tables.sql
-- Author:   Samuel Bouquin
-- Updated:  2026-08-26
-- Tools:    MySQL 8.0 / MySQL Workbench
-- Run:      First, before importing the CSVs
--
-- Purpose:  Create the database and the two tables the CSV files
--           get loaded into. Everything comes in as text at this
--           stage, including the dates.
-- =============================================================

CREATE DATABASE IF NOT EXISTS austin_shelter;
USE austin_shelter;

-- The two CSV files downloaded from the Austin Animal Center portal
-- don't have the same layout, which caught me off guard at first.
-- In the outcomes file, "Date of Birth" is the SECOND column, but in
-- the intakes file that position holds Name. The import wizard maps
-- each CSV column to a table column, so the structure below has to
-- match each file or the mapping won't line up.

-- Intakes: Animal ID, Name, DateTime, MonthYear, Found Location,
-- Intake Type, Intake Condition, Animal Type, Sex upon Intake,
-- Age upon Intake, Breed, Color
DROP TABLE IF EXISTS austin_intakes;

CREATE TABLE austin_intakes (
    animal_id        VARCHAR(20),
    name             VARCHAR(100),
    datetime_raw     VARCHAR(30),   -- Stays text until 01_prepare_data.sql
    monthyear        VARCHAR(30),   -- Repeat of the date, not used
    found_location   VARCHAR(255),  -- Free text, longest one is 85 characters
    intake_type      VARCHAR(50),
    intake_condition VARCHAR(50),
    animal_type      VARCHAR(30),
    sex_upon_intake  VARCHAR(30),
    age_upon_intake  VARCHAR(30),   -- Text like "7 years", not a number
    breed            VARCHAR(100),
    color            VARCHAR(100)
);

-- Outcomes: Animal ID, Date of Birth, Name, DateTime, MonthYear,
-- Outcome Type, Outcome Subtype, Animal Type, Sex upon Outcome,
-- Age upon Outcome, Breed, Color
DROP TABLE IF EXISTS austin_outcomes;

CREATE TABLE austin_outcomes (
    animal_id         VARCHAR(20),
    date_of_birth_raw VARCHAR(30),  -- Second column here, not fifth
    name              VARCHAR(100),
    datetime_raw      VARCHAR(30),
    monthyear         VARCHAR(30),
    outcome_type      VARCHAR(50),
    outcome_subtype   VARCHAR(50),  -- Often blank
    animal_type       VARCHAR(30),
    sex_upon_outcome  VARCHAR(30),
    age_upon_outcome  VARCHAR(30),
    breed             VARCHAR(100),
    color             VARCHAR(100)
);

-- Import both CSVs now, then run 01_prepare_data.sql.
