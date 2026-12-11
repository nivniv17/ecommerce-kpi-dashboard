-- Step 2: build the clean analysis table from the raw table
USE ecommerce_kpi;

CREATE TABLE products_clean AS
SELECT
  BrandName                       AS brand,
  Details                         AS details,
  Category                        AS category,
  MRP                             AS mrp,
  Calculated_SellPrice            AS sell_price,
  Discount_Percentage             AS discount_pct,
  MRP - Calculated_SellPrice      AS discount_amount,
  -- Sizes is stored as text like ['Size:Large', 'Medium']; count the commas + 1.
  -- ['Nan'] means the product has no size (watches, jewellery, sarees...).
  CASE WHEN Sizes = "['Nan']" THEN 0
       ELSE LENGTH(Sizes) - LENGTH(REPLACE(Sizes, ',', '')) + 1 END AS size_count,
  CASE WHEN MRP < 500  THEN 'Under 500'
       WHEN MRP < 1500 THEN '500-1499'
       WHEN MRP < 3000 THEN '1500-2999'
       ELSE '3000+' END           AS price_band,
  CASE WHEN Discount_Percentage < 20 THEN 'Low (<20%)'
       WHEN Discount_Percentage < 50 THEN 'Medium (20-49%)'
       ELSE 'High (50%+)' END     AS discount_band
FROM products_raw
WHERE MRP > 0;

-- Sanity checks
SELECT COUNT(*) FROM products_clean;
SELECT * FROM products_clean WHERE sell_price > mrp;   -- expect 0 rows
