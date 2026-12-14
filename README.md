# Cleaning brewery data in Python and analysing it in BigQuery

A small end-to-end exercise from my Data Management course at IHM Business School (December 2025). I took a messy list of 50 US breweries, cleaned it in Python, loaded it into BigQuery next to a production table, and answered ten questions in SQL. The charts were made in Looker Studio.

## Files

| Folder | What's in it |
| --- | --- |
| [`notebooks/clean_breweries.ipynb`](notebooks/clean_breweries.ipynb) | The cleaning, step by step, with plots |
| [`data/`](data/) | The raw file and the cleaned result |
| [`sql/brewery_analysis.sql`](sql/brewery_analysis.sql) | The ten BigQuery queries |
| [`images/`](images/) | Charts of the results |

## Cleaning the data (Python, pandas)

The raw file had 50 breweries and 16 columns. What I found and did:

- **Breweries that weren't in the US.** A scatter plot of longitude and latitude showed two points far from the rest. Filtering to US longitudes (-125 to -66.9) removed them. The 10 breweries with no coordinates at all dropped out in the same step. 50 rows became 38.
- **Empty columns.** `address_2` and `address_3` were 100% empty after filtering, so I dropped them. I also removed `state_province`, as the assignment asked.
- **Rows with gaps.** I filled in missing details for two breweries, then removed every row that still had a missing value. 38 rows became 28.
- **IDs for the database.** The original IDs were long random strings. I replaced them with 1 to 28 so the table could be joined on a simple key, and added 7 new breweries as IDs 29 to 35.

One thing I'd do differently: the two breweries I updated still had an empty `street` column, so the final `dropna()` removed them anyway. The note in the notebook explains why I left the result as it is.

## What the queries showed

Production per state, 2021–2023: California is far ahead with 205,937 liters, followed by Oregon (131,530) and Massachusetts (81,688). Pennsylvania produced only 17,480.

![Total production per state, 2021–2023](images/production-by-state-2021-2023.png)

- The biggest beer styles overall are Amber Ale (345,641 liters), Stout (318,367) and Sour (317,382).
- More than half of the breweries are micro breweries (18 of 35), followed by brewpubs (8).
- Oregon has the most breweries in the cleaned data (5), then Colorado (4) and California (3).
- The four breweries closest to downtown Denver are all in Colorado, the furthest about 41 km away.

![Brewery types](images/brewery-types.png)

### A result I'd read differently now

The last question asked how many brewery names contain a number. 28 of the 35 do, which looks like numbers in names are very common.

![Numbers in brewery names](images/numbers-in-names.png)

Looking at it again, the raw file seems to be the first 50 rows of an alphabetical list. Names that start with a number sort first, so almost every original brewery has one. The 7 without a number are exactly the 7 I added by hand. The result says more about how the sample was taken than about how breweries choose their names. To answer the question properly you'd need a random sample of the full list.

## Tools

Python (pandas, matplotlib), Jupyter, Google BigQuery (joins, subqueries, `REGEXP_CONTAINS`, `ST_DISTANCE`), Looker Studio.
