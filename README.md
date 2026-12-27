# Superstore Business Analytics

A business analytics project exploring sales and profitability in a US retail Superstore dataset. The goal is to find where revenue turns into profit, where it does not, and what actions a business could investigate.

## Business question

**How can a retailer improve profitability while continuing to grow sales?**

## Dataset

The source workbook contains **9,994 order-line records** covering **January 2014 through December 2017**. It includes order and ship dates, ship mode, customer and segment, geography, product category and subcategory, sales, quantity, discount, and profit.

The workbook provided for this analysis is named `Superstore.csv.xlsx`. Before publishing the raw data, confirm that its source terms allow public redistribution. If that is unclear, keep the workbook out of the repository and document how readers can obtain an authorized copy.

## Initial findings

These figures are calculated from the provided workbook and are the starting point for deeper analysis:

- **Sales:** $2,297,200.86
- **Profit:** $286,397.02
- **Overall profit margin:** 12.47%
- **Orders:** 5,009
- **Customers:** 793
- **Sales trend:** sales increased from about $484K in 2014 to $733K in 2017.
- **Furniture:** about $742K in sales and $18.5K in profit, for a 2.5% margin.
- **Technology and Office Supplies:** each had margins around 17%.
- **Lowest-profit subcategories:** Tables lost about $17.7K and Bookcases about $3.5K over the period.
- **Negative-profit rows:** 1,871 of 9,994 order lines recorded a loss.
- **Discount pattern:** rows with discounts of 30% or more had negative aggregate profit in this dataset. Every row at 32%, 45%, 50%, 60%, 70%, and 80% discount was loss-making; this is a strong diagnostic signal, but it does not prove the discount alone caused the loss.

These are descriptive results. They do not establish that a factor such as discount caused a loss; that requires further analysis and careful interpretation.

## Analysis roadmap

1. Check data types, missing values, duplicate rows, and date and numeric fields.
2. Define reusable measures, including sales, profit, profit margin, order count, and average order value.
3. Analyze sales and profit trends by year, quarter, and month.
4. Compare category, subcategory, and product performance, including loss-making items.
5. Examine how discount levels relate to profit and margin.
6. Compare performance across region, state, customer segment, and ship mode.
7. Turn findings into practical recommendations and state the limits of the data.

## Planned deliverables

- Reproducible analysis (SQL, Python, or both)
- Data quality notes and a concise data dictionary
- Visualizations or an interactive dashboard
- Business findings with recommendations and limitations

## Repository structure

```text
.
├── README.md
├── data/                 # Add only data you are permitted to redistribute
├── notebooks/            # Exploratory analysis
├── sql/                  # SQLite and PostgreSQL analysis queries
├── src/                  # Reusable cleaning and analysis code
├── dashboard/            # Standalone business findings dashboard
├── visuals/              # Exported charts and dashboard screenshots
└── reports/              # Data quality and EDA findings
```

## How to reproduce

Open `dashboard/index.html` to view the findings dashboard. To reproduce the analysis, place an authorized copy of the workbook at `data/Superstore.csv.xlsx`, then run `powershell -ExecutionPolicy Bypass -File src/clean_and_eda.ps1`. The script writes a local cleaned CSV (ignored by Git) and updates `reports/eda_initial.md`. PostgreSQL setup and query instructions are in `sql/postgresql/README.md`; query results are summarized in `reports/postgresql_query_results.md`.

## Scope and limitations

This is a historical, descriptive dataset. It includes recorded sales and profit but does not provide inventory, operating costs, marketing spend, or a reason for each discount. Findings can help prioritize questions and actions to investigate; they should not be presented as causal proof or a reliable forecast.

## License and attribution

The source workbook is not included because its redistribution terms have not been confirmed. No project license is included yet; add one if you want others to reuse the analysis code. Dataset permissions and code licensing are separate.





