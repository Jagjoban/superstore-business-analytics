# Initial data quality and EDA report

## Data quality

- Input rows: 9994
- Exact duplicate rows found: 0
- Rows after removing exact duplicates: 9994
- Duplicate Order ID + Product ID combinations: 8 combinations. These are flagged for review, not automatically removed because the pair is not guaranteed to be a unique transaction key.
- Missing values:

| Field | Missing rows |
|---|---:|
| None | 0 |

- Ship date earlier than order date: 0
- Invalid numeric rows (negative sales, nonpositive quantity, or discount outside 0–100%): 0
- Dates are converted from Excel serial values; sales, profit, discount, and quantity are numeric.

## Overall performance

| Measure | Value |
|---|---:|
| Sales | $2,297,200.86 |
| Profit | $286,397.02 |
| Profit margin | 12.47% |
| Loss-making rows | 1871 of 9994 |
| Orders | 5009 |
| Customers | 793 |

## Category performance

| Category | Sales | Profit | Margin |
|---|---:|---:|---:|
| Technology | $836,154.03 | $145,454.95 | 17.40% |
| Office Supplies | $719,047.03 | $122,490.80 | 17.04% |
| Furniture | $741,999.80 | $18,451.27 | 2.49% |

## Lowest-profit subcategories

| Subcategory | Sales | Profit |
|---|---:|---:|
| Tables | $206,965.53 | $-17,725.48 |
| Bookcases | $114,880.00 | $-3,472.56 |
| Supplies | $46,673.54 | $-1,189.10 |
| Fasteners | $3,024.28 | $949.52 |
| Machines | $189,238.63 | $3,384.76 |

## Annual trend

| Year | Sales | Profit |
|---|---:|---:|
| 2014 | $484,247.50 | $49,543.97 |
| 2015 | $470,532.51 | $61,618.60 |
| 2016 | $609,205.60 | $81,795.17 |
| 2017 | $733,215.26 | $93,439.27 |

## Discount and profit signal

Discount levels are compared descriptively. The table lists discount levels of 30% and higher; it does not establish that discounts caused the losses.

| Discount | Rows | Sales | Profit | Margin | Loss rows |
|---:|---:|---:|---:|---:|---:|
| 30% | 227 | $103,226.65 | $-10,369.28 | -10.05% | 208 |
| 32% | 27 | $14,493.46 | $-2,391.14 | -16.50% | 27 |
| 40% | 206 | $116,417.78 | $-23,057.05 | -19.81% | 180 |
| 45% | 11 | $5,484.97 | $-2,493.11 | -45.45% | 11 |
| 50% | 66 | $58,918.54 | $-20,506.43 | -34.80% | 66 |
| 60% | 138 | $6,644.70 | $-5,944.66 | -89.46% | 138 |
| 70% | 418 | $40,620.28 | $-40,075.36 | -98.66% | 418 |
| 80% | 300 | $16,963.76 | $-30,539.04 | -180.03% | 300 |

## Initial interpretation

Furniture has much weaker aggregate margin than the other categories. Tables and Bookcases are the lowest-profit subcategories. Higher discount levels coincide with substantial losses, which is a useful lead for follow-up analysis by product, category, and region. Before proposing changes, check whether this pattern persists within comparable products and customer/market segments.

## Notes

The cleaned CSV is generated locally at data/superstore_clean.csv and is ignored by Git by default. This report is reproducible with powershell -ExecutionPolicy Bypass -File src/clean_and_eda.ps1 -InputPath <path-to-workbook>.
