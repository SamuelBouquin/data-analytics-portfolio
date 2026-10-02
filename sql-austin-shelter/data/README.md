# Data Source — Austin Animal Center

- **Project:** Austin Animal Center - Intake & Outcome Analysis
- **Updated:** 2026-09-29

The raw CSVs aren't in this repository. Together they're about 54 MB,
and GitHub isn't the right place for files that size when the source is
public and stable.

## What to download

Both files come from the City of Austin's open data portal. Use the
**archived** versions covering 10/01/2013 through 05/05/2025, not the
live datasets. The live ones only go back about a year and update
hourly, so the numbers in this analysis would shift underneath it.

**Intakes** (173,812 rows)
https://data.austintexas.gov/Health-and-Community-Services/Austin-Animal-Center-Intakes-10-01-2013-to-05-05-2/wter-evkm

**Outcomes** (173,775 rows)
https://data.austintexas.gov/Health-and-Community-Services/Austin-Animal-Center-Outcomes-10-01-2013-to-05-05-/9t4d-g238

On each page: **Export → CSV**. Save both into `data/raw/`.

## How to load it

1. Run `sql/00_create_tables.sql` to create the database and tables.
2. Load the two CSVs using either of these:
   - **Table Data Import Wizard** — in MySQL Workbench, right-click each
     table in the Navigator → Table Data Import Wizard → point it at the
     matching CSV → choose "Use existing table." This took me about 40
     minutes per file.
   - **`sql/optional_fast_import.sql`** — loads both files in about a
     second each. It needs `local_infile` turned on in two places first;
     the steps are in the file.
3. Run `sql/01_prepare_data.sql` to convert the dates, add indexes, and
   check that the import worked.
4. Everything from `02_` onward can then run in any order.