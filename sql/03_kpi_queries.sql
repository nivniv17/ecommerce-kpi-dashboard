USE ecommerce_kpi;


-- =====================================================================
-- SECTION A: DATA QUALITY CHECKS
-- =====================================================================

-- Q1. How many rows, brands and categories do we have?
SELECT
  COUNT(*)                  AS total_products,
  COUNT(DISTINCT brand)     AS total_brands,
  COUNT(DISTINCT category)  AS total_categories
FROM products_clean;

-- Q2. Are there missing or zero values in key columns?
SELECT
  SUM(brand IS NULL OR brand = '')   AS missing_brand,
  SUM(mrp IS NULL OR mrp <= 0)       AS bad_mrp,
  SUM(sell_price IS NULL OR sell_price <= 0) AS bad_sell_price,
  SUM(discount_pct IS NULL)          AS missing_discount
FROM products_clean;

-- Q3. Duplicate products (same brand + same product name)
SELECT brand, details, COUNT(*) AS times_listed
FROM products_clean
GROUP BY brand, details
HAVING COUNT(*) > 1
ORDER BY times_listed DESC;

-- Q4. Products where selling price is higher than MRP (should be none)
SELECT brand, details, mrp, sell_price
FROM products_clean
WHERE sell_price > mrp;

-- Q5. Does the selling price match MRP minus the discount %?
--     (shows rows where the difference is more than Rs 5)
SELECT brand, details, mrp, discount_pct, sell_price,
       ROUND(mrp * (1 - discount_pct / 100)) AS expected_price
FROM products_clean
WHERE ABS(sell_price - ROUND(mrp * (1 - discount_pct / 100))) > 5;


-- =====================================================================
-- SECTION B: CATEGORY ANALYSIS
-- =====================================================================

-- Q6. Number of products in each category and its share of the catalog
SELECT
  category,
  COUNT(*) AS products,
  ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM products_clean), 1) AS share_pct
FROM products_clean
GROUP BY category
ORDER BY products DESC;

-- Q7. Average MRP, selling price and discount per category
SELECT
  category,
  ROUND(AVG(mrp))          AS avg_mrp,
  ROUND(AVG(sell_price))   AS avg_sell_price,
  ROUND(AVG(discount_pct), 1) AS avg_discount_pct
FROM products_clean
GROUP BY category
ORDER BY avg_discount_pct DESC;

-- Q8. Cheapest and most expensive product price in each category
SELECT
  category,
  MIN(sell_price) AS cheapest,
  MAX(sell_price) AS most_expensive,
  MAX(sell_price) - MIN(sell_price) AS price_range
FROM products_clean
GROUP BY category
ORDER BY price_range DESC;

-- Q9. Total money "given away" as discount per category
SELECT
  category,
  SUM(discount_amount) AS total_discount_value,
  ROUND(SUM(discount_amount) * 100.0 / SUM(mrp), 1) AS discount_as_pct_of_total_mrp
FROM products_clean
GROUP BY category
ORDER BY total_discount_value DESC;

-- Q10. Average number of sizes offered per category
SELECT
  category,
  ROUND(AVG(size_count), 1) AS avg_sizes_per_product
FROM products_clean
GROUP BY category
ORDER BY avg_sizes_per_product DESC;


-- =====================================================================
-- SECTION C: BRAND ANALYSIS
-- =====================================================================

-- Q11. Top 10 brands by number of products
SELECT brand, COUNT(*) AS products
FROM products_clean
GROUP BY brand
ORDER BY products DESC
LIMIT 10;

-- Q12. Brands with the deepest average discount (at least 3 products)
SELECT
  brand,
  COUNT(*) AS products,
  ROUND(AVG(discount_pct), 1) AS avg_discount_pct
FROM products_clean
GROUP BY brand
HAVING COUNT(*) >= 3
ORDER BY avg_discount_pct DESC
LIMIT 10;

-- Q13. Most premium brands (highest average selling price, at least 3 products)
SELECT
  brand,
  COUNT(*) AS products,
  ROUND(AVG(sell_price)) AS avg_sell_price
FROM products_clean
GROUP BY brand
HAVING COUNT(*) >= 3
ORDER BY avg_sell_price DESC
LIMIT 10;

-- Q14. Brands that sell in more than one category
SELECT
  brand,
  COUNT(DISTINCT category) AS categories_covered,
  COUNT(*) AS products
FROM products_clean
GROUP BY brand
HAVING COUNT(DISTINCT category) > 1
ORDER BY categories_covered DESC, products DESC;

-- Q15. Top 10 brands by total discount value
SELECT
  brand,
  SUM(discount_amount) AS total_discount_value
FROM products_clean
GROUP BY brand
ORDER BY total_discount_value DESC
LIMIT 10;


-- =====================================================================
-- SECTION D: PRICE AND DISCOUNT ANALYSIS
-- =====================================================================

-- Q16. How many products fall in each price band?
SELECT
  price_band,
  COUNT(*) AS products,
  ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM products_clean), 1) AS share_pct
FROM products_clean
GROUP BY price_band
ORDER BY MIN(mrp);

-- Q17. Average discount in each price band (do expensive items get bigger discounts?)
SELECT
  price_band,
  ROUND(AVG(discount_pct), 1) AS avg_discount_pct
FROM products_clean
GROUP BY price_band
ORDER BY MIN(mrp);

-- Q18. Discount bands split by category (one row per category)
SELECT
  category,
  SUM(discount_band = 'Low (<20%)')       AS low_discount,
  SUM(discount_band = 'Medium (20-49%)')  AS medium_discount,
  SUM(discount_band = 'High (50%+)')      AS high_discount
FROM products_clean
GROUP BY category;

-- Q19. Heavily discounted products (60% or more)
SELECT brand, details, category, mrp, sell_price, discount_pct
FROM products_clean
WHERE discount_pct >= 60
ORDER BY discount_pct DESC, mrp DESC;

-- Q20. Premium items (MRP above 5000) that are barely discounted (under 20%)
SELECT brand, details, category, mrp, discount_pct
FROM products_clean
WHERE mrp > 5000 AND discount_pct < 20
ORDER BY mrp DESC;


-- =====================================================================
-- SECTION E: SIZE ANALYSIS
-- =====================================================================

-- Q21. How many products offer 0, 1, 2, ... sizes?
SELECT size_count, COUNT(*) AS products
FROM products_clean
GROUP BY size_count
ORDER BY size_count;

-- Q22. Products with only ONE size listed (possible low availability), by category
SELECT category, COUNT(*) AS single_size_products
FROM products_clean
WHERE size_count = 1
GROUP BY category
ORDER BY single_size_products DESC;

-- Q23. Products with no size information (watches, jewellery, sarees, etc.)
SELECT category, COUNT(*) AS no_size_products
FROM products_clean
WHERE size_count = 0
GROUP BY category
ORDER BY no_size_products DESC;


-- =====================================================================
-- SECTION F: ADVANCED (WINDOW FUNCTIONS AND CTEs)
-- =====================================================================

-- Q24. Most expensive product in each category (ROW_NUMBER)
SELECT category, brand, details, sell_price
FROM (
  SELECT category, brand, details, sell_price,
         ROW_NUMBER() OVER (PARTITION BY category ORDER BY sell_price DESC) AS rn
  FROM products_clean
) ranked
WHERE rn = 1;

-- Q25. Rank brands by average price inside each category (RANK)
SELECT
  category,
  brand,
  ROUND(AVG(sell_price)) AS avg_sell_price,
  RANK() OVER (PARTITION BY category ORDER BY AVG(sell_price) DESC) AS price_rank
FROM products_clean
GROUP BY category, brand;

-- Q26. Brands that discount MORE than their category average (CTE)
WITH category_avg AS (
  SELECT category, AVG(discount_pct) AS cat_avg_discount
  FROM products_clean
  GROUP BY category
),
brand_avg AS (
  SELECT category, brand, COUNT(*) AS products, AVG(discount_pct) AS brand_avg_discount
  FROM products_clean
  GROUP BY category, brand
  HAVING COUNT(*) >= 3
)
SELECT b.category, b.brand, b.products,
       ROUND(b.brand_avg_discount, 1) AS brand_avg_discount,
       ROUND(c.cat_avg_discount, 1)   AS category_avg_discount
FROM brand_avg b
JOIN category_avg c ON b.category = c.category
WHERE b.brand_avg_discount > c.cat_avg_discount
ORDER BY b.brand_avg_discount - c.cat_avg_discount DESC;

-- Q27. How concentrated is the catalog? Cumulative share of products by brand
WITH brand_counts AS (
  SELECT brand, COUNT(*) AS products
  FROM products_clean
  GROUP BY brand
)
SELECT
  brand,
  products,
  ROUND(100.0 * SUM(products) OVER (ORDER BY products DESC, brand)
        / SUM(products) OVER (), 1) AS cumulative_pct
FROM brand_counts
ORDER BY products DESC, brand
LIMIT 20;

-- Q28. Top 3 brands in each category by number of products
SELECT category, brand, products
FROM (
  SELECT category, brand, COUNT(*) AS products,
         ROW_NUMBER() OVER (PARTITION BY category ORDER BY COUNT(*) DESC) AS rn
  FROM products_clean
  GROUP BY category, brand
) t
WHERE rn <= 3
ORDER BY category, products DESC;


-- =====================================================================
-- SECTION G: KPI SUMMARY VIEW 
-- =====================================================================

-- Q29. One row with all six headline KPIs
CREATE OR REPLACE VIEW kpi_summary AS
SELECT
  COUNT(*)                      AS total_products,
  COUNT(DISTINCT brand)         AS total_brands,
  ROUND(AVG(mrp))               AS avg_mrp,
  ROUND(AVG(sell_price))        AS avg_sell_price,
  ROUND(AVG(discount_pct), 1)   AS avg_discount_pct,
  ROUND(AVG(size_count), 1)     AS avg_sizes_per_product
FROM products_clean;

SELECT * FROM kpi_summary;