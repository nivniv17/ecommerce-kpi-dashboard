# Step-by-step build guide

A beginner-friendly record of how this project was built, from raw CSV to Power BI dashboard.

## 1. Tools
- MySQL Server + MySQL Workbench (where you type SQL)
- Power BI Desktop (Windows only)
- Git + a GitHub account

## 2. Get the data
1. Open the [dataset page](https://huggingface.co/datasets/RashmiGN/eCommerce_Data) and go to **Files and versions**.
2. Download the `.csv`.
3. In Excel, delete the last two columns (`instruct`, `Response`), which are AI text we do not need, and save as CSV.

The raw table has 1,000 rows with: `BrandName, Details, Sizes, MRP, Category, Discount_Percentage, Calculated_SellPrice`.

## 3. Load into MySQL
Run `sql/01_setup_and_load.sql`, then right-click `products_raw` in Workbench → **Table Data Import Wizard** → pick the CSV → finish.

Check it worked:
```sql
SELECT COUNT(*) FROM products_raw;                   -- 1000
SELECT COUNT(DISTINCT BrandName) FROM products_raw;  -- 112
SELECT COUNT(DISTINCT Category) FROM products_raw;   -- 7
```

## 4. Clean the data
Run `sql/02_clean_data.sql`. It creates `products_clean` and adds helper columns:

| New column | What it does |
|---|---|
| `discount_amount` | `MRP - selling price` |
| `size_count` | Counts commas in the `Sizes` text + 1 (0 for `['Nan']`) |
| `price_band` | Buckets MRP into 4 price ranges using `CASE WHEN` (an if/else) |
| `discount_band` | Buckets discount % into Low / Medium / High |

`CASE WHEN` = "if this, then that, else something else".

## 5. Write the SQL analysis
`sql/03_kpi_queries.sql` has 29 queries. Run them **one at a time** (select the text, press Ctrl+Enter).

| Section | Queries | Idea |
|---|---|---|
| A. Data quality | Q1-Q5 | counts, nulls, duplicates, price errors |
| B. Category | Q6-Q10 | share, averages, price range, sizes |
| C. Brand | Q11-Q15 | top brands, deepest discounts, premium brands |
| D. Price & discount | Q16-Q20 | price bands, discount bands, outliers |
| E. Size | Q21-Q23 | single-size and no-size products |
| F. Advanced | Q24-Q28 | `ROW_NUMBER`, `RANK`, CTEs (`WITH`) |
| G. KPI view | Q29 | the 6 headline KPIs in one row |

Key SQL ideas used:
- `GROUP BY` makes one row per group, then aggregates (`COUNT`, `AVG`, `SUM`).
- `HAVING` filters groups after grouping (`WHERE` filters rows before).
- Window functions (`RANK() OVER (PARTITION BY ...)`) rank rows inside each group without collapsing them.
- A CTE (`WITH name AS (...)`) is a named temporary result that keeps long queries readable.

## 6. Export for Power BI
In Workbench run `SELECT * FROM products_clean;`, click **Export** in the results grid and save as `e_commerce_clean_dataset.csv`.

## 7. Load into Power BI
**Home → Get data → Text/CSV** → pick the file → **Load**. The table appears as `e_commerce_clean_dataset`.

## 8. Create DAX measures
DAX is Power BI's formula language. Create each measure **separately** (Home → New measure → one line each). See `powerbi/measures.dax`:

```
Total Products        = COUNTROWS(e_commerce_clean_dataset)
Total Brands          = DISTINCTCOUNT(e_commerce_clean_dataset[brand])
Avg MRP               = AVERAGE(e_commerce_clean_dataset[mrp])
Avg Selling Price     = AVERAGE(e_commerce_clean_dataset[sell_price])
Avg Discount %        = AVERAGE(e_commerce_clean_dataset[discount_pct]) / 100
Avg Sizes per Product = AVERAGE(e_commerce_clean_dataset[size_count])
```
Format `Avg Discount %` as a percentage (1 decimal) and the two price measures with 0 decimals (Measure tools → Format).

Common mistake: pasting all lines into one formula box causes a syntax error. One measure, one box.

## 9. Build the visuals
Click an empty canvas area, pick a visual in the **Visualizations** pane, then tick or drag fields from the **Data** pane.

| # | Visual | Fields |
|---|---|---|
| 1-6 | Card ×6 | one KPI measure each |
| 7 | Bar chart | Axis `brand`, value `Total Products`, filter **Top N = 10** |
| 8 | Donut | Legend `category`, value `Total Products` |
| 9 | Bar chart | Axis `category`, value `Avg Discount %` |
| 10 | Column chart | Axis `price_band`, value `Total Products` |
| 11 | Scatter | X `mrp`, Y `sell_price`, Values `details` |
| 12 | Column chart | Axis `discount_band`, value `Total Products` |
| 13 | Bar chart | Axis `category`, value `Avg Sizes per Product` |
| 14 | Table | brand, details, mrp, sell_price, discount_pct |

Gotchas:
- A chart with only a category field looks empty. Add a **number** (a measure such as `Total Products`) to the value box.
- The scatter shows one dot until you add `details` to **Values**.
- For Top N: Filters pane → expand the field → Filter type **Top N** → set 10 → drag the measure into **By value** → **Apply filter**.

## 10. Make it clean
- Position visuals with exact numbers: Format → General → Properties → **Size and position** (page is 1280 × 720).
- Dark canvas background, e.g. `#0F172A`; card and chart backgrounds `#1E293B` with rounded borders.
- Style several visuals at once: hold **Ctrl**, click them, then format together.
- Slicers for `category`, `price_band` and `discount_band` (Format → Slicer settings → Style → Tile).
- Turn off gridlines and axis titles, turn on data labels, use short chart titles.
- Overlapping visuals: use the **View → Selection** pane or **Format → Send to back**.

## 11. Save and publish to GitHub
1. Save the report as `powerbi/e_commerce_dashboard.pbix`.
2. Take a screenshot of the finished dashboard and save it as `images/dashboard.png`. Optionally export a PDF (File → Export → Export to PDF).
3. Push:
```bash
git add .
git commit -m "Add SQL queries, Power BI dashboard and documentation"
git push origin main
```

## 12. What I learned
- Basic SQL: `SELECT`, `WHERE`, `GROUP BY`, `HAVING`, `CASE`, joins of CTEs, window functions.
- Cleaning messy text fields in SQL (the `Sizes` column).
- Power BI: importing data, DAX measures, chart building, slicers and layout.
- Being honest about what a dataset can and cannot answer.
