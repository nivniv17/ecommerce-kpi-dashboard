-- Step 1: create the database and the raw table (MySQL 8+)
-- Then load the raw CSV with: right-click table -> Table Data Import Wizard.
-- Raw data: https://huggingface.co/datasets/RashmiGN/eCommerce_Data
-- (delete the last two columns "instruct" and "Response" before importing)

CREATE DATABASE IF NOT EXISTS ecommerce_kpi;
USE ecommerce_kpi;

CREATE TABLE IF NOT EXISTS products_raw (
  BrandName            VARCHAR(100),
  Details              VARCHAR(300),
  Sizes                VARCHAR(700),
  MRP                  INT,
  Category             VARCHAR(60),
  Discount_Percentage  INT,
  Calculated_SellPrice INT
);

-- Quick checks after loading
SELECT * FROM products_raw LIMIT 10;
SELECT COUNT(*)                   AS total_rows      FROM products_raw;
SELECT COUNT(DISTINCT BrandName)  AS total_brands    FROM products_raw;
SELECT COUNT(DISTINCT Category)   AS total_categories FROM products_raw;
