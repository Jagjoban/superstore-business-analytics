# SQL analysis

These starter queries use SQLite and expect a table named `superstore`.

## Prepare the data

1. Place an authorized copy of the workbook at `data/Superstore.csv.xlsx`.
2. Generate the cleaned CSV with `powershell -ExecutionPolicy Bypass -File src/clean_and_eda.ps1`.
3. Open SQLite and create the table by running `sql/00_schema.sql`.
4. Import `data/superstore_clean.csv` into `superstore` using SQLite's CSV import with the header row skipped. For example, from the SQLite prompt: `.mode csv`, then `.import --skip 1 data/superstore_clean.csv superstore`.
5. Run the query files in numeric order.

The cleaning script writes dates as ISO `YYYY-MM-DD`, which the SQLite date functions can read. The generated CSV is ignored by Git; do not add source or derived data to a public repository unless redistribution is permitted.

## Query guide

- `01_data_quality.sql`: profile counts, validate numeric/date fields, find exact duplicates, and inspect repeated order/product combinations.
- `02_sales_profitability.sql`: compare annual, category/subcategory, and state performance.
- `03_discount_and_loss.sql`: examine discounts, loss-making products, and Furniture losses by region.

Use the results to identify questions for follow-up. Aggregated patterns do not by themselves establish why a product or region is unprofitable.
