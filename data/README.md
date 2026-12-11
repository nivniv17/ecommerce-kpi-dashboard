# Data

| File | Description |
|---|---|
| `e_commerce_clean_dataset.csv` | Cleaned table exported from MySQL (`products_clean`), 1,000 rows, 10 columns. Used by the Power BI dashboard. |

## Source
Raw data: [RashmiGN/eCommerce_Data on Hugging Face](https://huggingface.co/datasets/RashmiGN/eCommerce_Data)
(women's fashion listings from an Indian e-commerce site). Check the dataset page for its license before reuse.
The raw file also has two AI text columns (`instruct`, `Response`) that were dropped.

## Columns in the cleaned file
| Column | Meaning |
|---|---|
| brand | Brand name |
| details | Product name / description |
| category | One of 7 categories (e.g. Westernwear-Women) |
| mrp | Maximum retail price (Rs) |
| sell_price | Price after discount (Rs) |
| discount_pct | Discount percentage |
| discount_amount | `mrp - sell_price` (Rs) |
| size_count | Number of sizes listed (0 = no size, e.g. watches) |
| price_band | Under 500 / 500-1499 / 1500-2999 / 3000+ (based on MRP) |
| discount_band | Low (<20%) / Medium (20-49%) / High (50%+) |
