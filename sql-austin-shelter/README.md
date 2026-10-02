# Austin Animal Center: Intake & Outcome Analysis

Analysis of 173,812 intake records and 173,775 outcome records from the
Austin Animal Center, using MySQL to look at how long animals stay at
the shelter, what happens to them, and which ones keep coming back.

## What This Is

I volunteered at Oakland Animal Services for a while, so when I went
looking for something to practice SQL joins on, shelter data was where I
started. Austin Animal Center publishes intakes and outcomes as two
separate files, which suited what I wanted to work on. The questions
worth asking all live in the relationship between the two tables rather
than in either one alone.

## The Data

City of Austin open data portal, archived versions covering 10/1/2013
through 5/5/2025. Download links and loading steps are in
[`data/README.md`](./data/README.md).

After importing, I checked that both tables had the row counts I
expected (173,812 and 173,775), that no dates had failed to parse, and
that both date ranges started in October 2013 and ended in early May
2025. All three unparsed-date counts came back zero, which mattered here
because the two files store dates in completely different formats and a
mismatch would have returned NULL silently rather than erroring.

## Questions I Looked Into

1. Does length of stay depend on the condition an animal arrived in?
2. Do sick or injured animals end up with different outcomes than
   healthy ones?
3. Are there seasonal patterns in intakes, and do cats and dogs differ?
4. How many animals come through more than once?
5. What are the most common outcomes for each animal type?

## What I Found

### 1. Length of stay depends on condition, but mostly for dogs

![Average length of stay by intake condition](images/02a_length_of_stay_chart.png)

Injured dogs stayed 29.9 days on average, against 20.4 for dogs arriving
in normal condition — about 47% longer. Dogs arriving as Medical (28.2)
or Nursing (27.6) stayed longer too. Cats barely moved: injured and
normal cats came out identical at 23.6 days each, and every cat
condition I charted landed between 19 and 24 days.

The stranger result was sick animals. Sick dogs averaged 17.0 days and
sick cats 20.7, both *shorter* than their normal-condition counterparts.
That looked backwards until I checked the outcome breakdown in question 2.

"Outcome" here is the shelter's own term for however an animal's stay
ended — adopted, transferred, returned to its owner, euthanized, or died.
So a short stay isn't automatically a good sign.

I only charted conditions with at least 200 animals per group, since a
few had only 30 or 40 and their averages would have looked more solid
than they are. The full table is in
[`results/02a_length_of_stay.csv`](./results/02a_length_of_stay.csv).

### 2. Condition changes outcomes a lot

| Intake condition | Adoption | Transfer | Euthanasia |
|---|---|---|---|
| Normal | 51.9% | 24.5% | 3.3% |
| Injured | 32.3% | 26.0% | 24.1% |
| Sick | 24.7% | 32.5% | 31.1% |

About half of animals arriving in normal condition were adopted, and
3.3% were euthanized. For sick animals, euthanasia jumped to 31.1% —
almost as common as transfer to a partner organization. That's what
explains the short sick-animal stays in question 1. They aren't leaving
faster because they recover quickly; nearly a third of them leave by the
worst route there is.

### 3. Cat intakes are seasonal, dog intakes aren't

![Cat vs dog intakes by month](images/04_seasonal_intake_patterns_chart.png)

Across 2014–2024, cat intakes climbed from a February low of 2,747 to a
May peak of 8,919 — more than three times as many. That lines up with
kitten season in the spring and summer. Dog intakes stayed between about
7,000 and 7,900 every month, with no real season at all. Cats only
outnumber dogs in May and June.

For a shelter, that means the busy season is almost entirely a cat
problem: foster recruitment and kitten care matter most from April
through June.

### 4. About 1 in 12 animals came back

156,287 unique animals made up the 173,812 intake records. 13,487 of
them (8.6%) came in more than once, and one dog was admitted 33 times.

Dogs came back far more often than cats: 13.3% of dogs had more than one
intake, compared with 4.2% of cats. Of the 116 animals with six or more
visits, 115 were dogs.

### 5. Dogs go home, cats get transferred

Adoption was the most common outcome for both, at around half of all
outcomes. After that they split. 24.0% of dogs were returned to their
owner, compared with only 4.1% of cats. Cats were transferred to partner
organizations instead: 38.5% of cats, against 21.8% of dogs.

That might connect to question 4. Dogs are more likely to have an owner
who comes looking for them, and a dog that gets out once and goes home
can get out again. That's my guess rather than something the data
proves, but the two patterns point the same way.

## Problems I Ran Into

**The two files store dates differently.** I assumed both exports would
match since they come from the same portal. Intakes writes timestamps
the American way (`10/01/2013 07:51:00 AM`), outcomes uses ISO format on
a 24-hour clock (`2013-12-02T00:00:00`), and about 3,600 outcome rows
have a timezone offset on the end that the others don't. The outcomes
file also puts Date of Birth in the second column, where intakes has
Name. None of this throws an error — a wrong date format just returns
NULL. I wrote a separate conversion for each file and added a check that
counts unparsed dates, so it can't slip through quietly.

**Repeat animals inflated the length-of-stay numbers.** My first version
joined intakes to outcomes on Animal ID and took the difference between
the dates. The averages came back much higher than seemed reasonable.
The cause was animals that had been to the shelter more than once: a
plain join pairs every intake with every outcome for that animal, so a
2015 intake could get matched to a 2023 outcome and counted as an
eight-year stay. I rewrote it with a CTE that keeps only the nearest
outcome after each intake.

Running both versions side by side showed how big the problem was.
Across the same groups, the plain join produced 195,305 rows, and the
CTE version produced 171,219. The extra 24,086 rows weren't extra
animals; they were the same animals counted several times. Normal-
condition dogs went from an average of 92.5 days down to 20.4, and
normal-condition cats from 41.5 down to 23.6. Both versions are in
`results/` (`02b` is the original).

**The date range isn't a whole number of years.** The data runs from
October 2013 to May 2025, so June through September appear eleven times
in the file while every other month appears twelve. Raw monthly counts
would have understated summer by about 8%, and summer is when kitten
season shows up, so the gap was working against the pattern I was
looking for. I limited the seasonal query to complete calendar years,
2014 through 2024.

**The import wizard was slow.** MySQL Workbench's Table Data Import
Wizard took about 40 minutes per file. I switched to `LOAD DATA LOCAL
INFILE`, which loaded both files in about a second each once I'd
enabled `local_infile` on the server and `OPT_LOCAL_INFILE` on the
connection. Both routes are documented in
[`data/README.md`](./data/README.md).

## How to Run It

Everything is in [`sql/`](./sql), numbered in the order it runs:

| File | What it does |
|---|---|
| `00_create_tables.sql` | Creates the database and tables. Run before importing. |
| `optional_fast_import.sql` | Optional. Loads both CSVs in seconds instead of the wizard's 40 minutes. |
| `01_prepare_data.sql` | Converts the dates, adds indexes, runs the import checks. |
| `02_length_of_stay.sql` | Length of stay by intake condition and animal type |
| `03_outcome_by_condition.sql` | Outcome breakdown within each intake condition |
| `04_seasonal_intake_patterns.sql` | Monthly intake patterns for cats and dogs |
| `05_repeat_visit_animals.sql` | How many animals appear more than once, overall and by type |
| `06_outcome_ranking.sql` | Most common outcomes ranked per animal type |

Query output is saved as CSV in [`results/`](./results), with
screenshots of each result grid in [`images/`](./images). The
screenshots for `05d` and `06` show most of the rows but not all of
them; the full results are in the matching CSV files.

## Tools Used

MySQL 8.0 and MySQL Workbench for the analysis, Excel for the two
charts, and VS Code for writing the scripts and documentation. The
queries are written in MySQL. The logic would carry over to other
databases, but a few functions (`STR_TO_DATE`, `DATEDIFF`) and the
backtick quoting are MySQL-specific.

## Limitations and What I'd Do Next

- The nearest-outcome matching still isn't exact. If an animal has two
  intakes with only one outcome recorded between them, both intakes
  match to that same outcome. Numbering the visits in sequence and
  pairing them properly would fix it.
- Intake condition is a judgment call made at the front desk, not a
  clinical assessment. If staff applied "injured" inconsistently, or the
  standard shifted over eleven years, it would move these results and
  nothing in the data would show it.
- Intake and outcome counts are close but not identical (173,812 vs
  173,775). Animals still at the shelter when the data was archived
  have an intake with no outcome, so they drop out of any query that
  joins the two tables.
- 46 outcome records have no outcome type recorded at all. They show up
  as blank rows in the `03` and `06` results.
- Date of birth only exists in the outcomes file. A stray arriving at
  the front desk has no known history, so staff estimate its age by
  looking at it, which is why `age_upon_intake` holds text like "7
  years" rather than a real number. The birth date assigned later is
  often back-calculated from that same estimate, so it looks more
  precise than it is.
- The repeat-visit breakdown by animal type assumes each animal's type
  was recorded the same way every time. If it wasn't, that animal would
  be counted twice. It's probably rare, but I didn't check for it.
- The timezone offsets on some outcome timestamps get dropped rather
  than converted. Nothing here is finer-grained than a day, so it
  doesn't change any result, but it's a shortcut.
- The archive stops in May 2025, so none of this says anything about the
  shelter today.
- **Next:** date of birth is converted but unused. Comparing length of
  stay for kittens and puppies against adult animals is a real question
  for a shelter, and it's the obvious next query.