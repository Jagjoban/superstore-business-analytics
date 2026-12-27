# PostgreSQL query run: initial results

The PostgreSQL query set was run against the cleaned Superstore extract (9,994 rows) using PostgreSQL 18.4. The sales column is `NUMERIC(14,4)` so fractional-cent source values are retained. The local analysis database was named `superstore_analytics`.

## Data quality results

- Rows imported: 9,994
- Distinct row IDs: 9,994
- Exact duplicate records: 0
- Missing values: 0 in the workbook fields (also checked during cleaning)
- Invalid numeric rows: 0
- Ship date before order date: 0
- Distinct orders: 5,009
- Distinct customers: 793
- Repeated Order ID + Product ID combinations: 8. These were returned for review and retained because this combination is not a guaranteed unique line key.

## Business results

| Measure | Result |
|---|---:|
| Sales | $2,297,200.8603 |
| Profit | $286,397.0217 |
| Profit margin | 12.47% |
| Loss-making order lines | 1,871 |

Sales and profit by year:

| Year | Sales | Profit | Margin |
|---|---:|---:|---:|
| 2014 | $484,247.50 | $49,543.97 | 10.23% |
| 2015 | $470,532.51 | $61,618.60 | 13.10% |
| 2016 | $609,205.60 | $81,795.17 | 13.43% |
| 2017 | $733,215.26 | $93,439.27 | 12.74% |

Lowest-profit subcategories:

| Subcategory | Sales | Profit | Margin |
|---|---:|---:|---:|
| Tables | $206,965.53 | -$17,725.48 | -8.56% |
| Bookcases | $114,880.00 | -$3,472.56 | -3.02% |
| Supplies | $46,673.54 | -$1,189.10 | -2.55% |

Four states with the largest aggregate losses were Texas (-$25,729.36), Ohio (-$16,971.38), Pennsylvania (-$15,559.96), and Illinois (-$12,607.89). East-region Tables alone lost $11,025.38, while West-region Tables were slightly profitable ($1,482.61); the category issue varies by region.

Rows at discount levels of 30% or higher have negative aggregate profit at every observed discount level. Every row at 32%, 45%, 50%, 60%, 70%, and 80% discount was loss-making. This is descriptive evidence and does not prove discounting caused the losses.

## Recommended next analysis

Investigate the loss-making products and state/subcategory combinations, then compare discount levels within the same product and region. Treat the eight repeated order/product combinations as a data review item, not as duplicates to delete automatically.

## Reproduction

Generate the cleaned CSV, start or connect to a local PostgreSQL database, then follow `sql/postgresql/README.md`. The raw workbook and generated CSV are not included in the repository by default.
