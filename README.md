# E-Commerce KPI Discovery & Analytics Dashboard

Turning raw fashion e-commerce listings into a SQL-backed, interactive **Power BI** dashboard for centralized KPI monitoring and business analysis.

> Self project, built for learning SQL and Power BI end to end.

!<img width="662" height="373" alt="image" src="https://github.com/user-attachments/assets/2754d519-ba9c-49f4-a612-1c441dec7c22" />


## Project at a glance
| | |
|---|---|
| **Data** | 1,000 product listings, **112 brands**, **7 categories** (women's fashion) |
| **SQL** | **29 queries** (MySQL 8): data quality, category, brand, price, size, window functions, CTEs |
| **Power BI** | **6 KPI cards** + brand, category, price-band, discount-band and size-level visuals with slicers |
| **Tools** | MySQL, MySQL Workbench, Power BI Desktop, DAX, Git/GitHub |

## Business questions
1. Which categories and brands make up the catalog?
2. How deep are discounts, and where are they deepest?
3. Does discount depth change with price?
4. How many products have limited or no size information?

## KPIs
| KPI | Definition |
|---|---|
| Total Products | Number of listings |
| Total Brands | Distinct brands |
| Avg MRP | Mean maximum retail price (Rs) |
| Avg Selling Price | Mean price after discount (Rs) |
| Avg Discount % | Mean discount percentage |
| Avg Sizes per Product | Mean number of sizes listed (0 when a product has no size) |

Current values: **1,000 products · 112 brands · Avg MRP Rs 2,733 · Avg selling price Rs 1,550 · Avg discount 44.69% · 3.53 sizes per product**.

## Key insights
- **Two categories dominate:** Westernwear (41.8%) and Indianwear (34.3%) make up about 76% of listings.
- **Discounts are deep:** the average is 44.7%, and 601 of 1,000 products (60%) carry a 50%+ discount; only 34 products are under 20%.
- **Indianwear is discounted most** (avg 50.6%), while Fragrance (17.5%) and Watches (32.7%) are discounted least.
- **Discount does not scale with price:** the average discount is 44 to 47% in every price band.
- **Price levels differ a lot by category:** Watches average Rs 7,290 vs Rs 774 for Lingerie & Nightwear.
- **Brand mix:** the top 10 brands hold about 36% of listings; vastranand (53), zink london (52) and global desi (44) lead.
- **Size data:** 162 products (16%) have no size (watches, jewellery, sarees) and 110 list only one size.

## Repository structure
```
ecommerce-kpi-dashboard/
├── data/        cleaned CSV + column dictionary
├── sql/         01_setup_and_load.sql, 02_clean_data.sql, 03_kpi_queries.sql
├── powerbi/     e_commerce_dashboard.pbix, measures.dax
├── images/      dashboard screenshots
├── docs/        STEP_BY_STEP.md (full build guide)
└── README.md
```

## How to reproduce
1. Install MySQL Server + Workbench and Power BI Desktop (Windows).
2. Download the raw CSV from [Hugging Face](https://huggingface.co/datasets/RashmiGN/eCommerce_Data), delete the `instruct` and `Response` columns, and run `sql/01_setup_and_load.sql`; import the CSV into `products_raw`.
3. Run `sql/02_clean_data.sql` to create `products_clean`.
4. Run `sql/03_kpi_queries.sql` one query at a time.
5. Open `powerbi/e_commerce_dashboard.pbix` in Power BI Desktop (or load `data/e_commerce_clean_dataset.csv` and add the measures from `powerbi/measures.dax`).

The full walkthrough, with explanations for beginners, is in [docs/STEP_BY_STEP.md](docs/STEP_BY_STEP.md).

## Limitations
- The dataset is a **catalog snapshot**: it has no sales, orders, dates or delivery times, so the analysis covers listings, prices and discounts, not revenue or lead time.
- It covers **women's fashion only** and is small (1,000 rows), so results describe this sample, not the whole market.
- 22 rows repeat the same brand and product name as an earlier row. They are likely duplicate listings and were left in, so counts may be slightly high (SQL query Q3 lists them).
- A product's `Sizes` field is text, so `size_count` is a count of listed sizes, not stock.

## Data source
[RashmiGN/eCommerce_Data](https://huggingface.co/datasets/RashmiGN/eCommerce_Data) on Hugging Face. Check the dataset page for license terms.
