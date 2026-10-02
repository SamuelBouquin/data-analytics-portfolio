-- =============================================================
-- Project:  Austin Animal Center - Intake & Outcome Analysis
-- File:     optional_fast_import.sql
-- Author:   Samuel Bouquin
-- Updated:  2026-08-26
-- Tools:    MySQL 8.0 / MySQL Workbench
-- Run:      After 00_create_tables.sql, instead of the import wizard
--
-- Purpose:  Load both CSVs directly instead of using the Table Data
--           Import Wizard. The wizard took about 40 minutes per CSV
--           to import around 174,000 rows. This approach loaded both
--           files in just over a second each.
-- =============================================================

-- LOAD DATA LOCAL has to be switched on in two places, which isn't
-- obvious - the server allows it, and the client has to ask for it.

-- Server side:
SET GLOBAL local_infile = 1;

-- Client side, no SQL equivalent. On the Workbench home screen,
-- right-click the connection tile -> Edit Connection -> Advanced tab,
-- and add this line to the "Others" box:
--
--     OPT_LOCAL_INFILE=1
--
-- Then reconnect. Without it you get "Loading local data is disabled".

USE austin_shelter;

-- Replace <YOUR-PATH> below with wherever you saved the two CSVs. Use
-- forward slashes on the paths below even on Windows - MySQL reads a 
-- backslash as an escape character, so a path like C:\Users\... will fail. 
-- In Windows File Explorer, Shift + right-click the file and pick "Copy as path", 
-- then swap the backslashes and drop the surrounding quotes.

LOAD DATA LOCAL INFILE '<YOUR-PATH>/Austin_Animal_Center_Intakes_(10_01_2013_to_05_05_2025)_20260826.csv'
INTO TABLE austin_intakes
FIELDS TERMINATED BY ',' ENCLOSED BY '"'   -- Commas inside quoted values stay put
LINES TERMINATED BY '\n'                   -- These files use Unix line endings
IGNORE 1 ROWS;                             -- Skip the header

LOAD DATA LOCAL INFILE '<YOUR-PATH>/Austin_Animal_Center_Outcomes_(10_01_2013_to_05_05_2025)_20260826.csv'
INTO TABLE austin_outcomes
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- Then run 01_prepare_data.sql as normal.
