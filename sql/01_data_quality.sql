-- Check row counts, unique row IDs, missing values, and invalid numeric/date values.
SELECT
  COUNT(*) AS row_count,
  COUNT(DISTINCT "Row ID") AS unique_row_ids,
  COUNT(DISTINCT "Order ID") AS distinct_orders,
  COUNT(DISTINCT "Customer ID") AS distinct_customers,
  SUM(CASE WHEN "Order ID" IS NULL OR trim("Order ID") = '' THEN 1 ELSE 0 END) AS missing_order_id,
  SUM(CASE WHEN "Product ID" IS NULL OR trim("Product ID") = '' THEN 1 ELSE 0 END) AS missing_product_id,
  SUM(CASE WHEN "Sales" < 0 OR "Quantity" <= 0 OR "Discount" < 0 OR "Discount" > 1 THEN 1 ELSE 0 END) AS invalid_numeric_rows,
  SUM(CASE WHEN date("Ship Date") < date("Order Date") THEN 1 ELSE 0 END) AS ship_before_order
FROM superstore;

-- Exact duplicate records, if any.
SELECT "Row ID", "Order ID", "Order Date", "Ship Date", "Ship Mode",
       "Customer ID", "Product ID", "Sales", "Quantity", "Discount", "Profit", COUNT(*) AS copies
FROM superstore
GROUP BY "Row ID", "Order ID", "Order Date", "Ship Date", "Ship Mode",
         "Customer ID", "Customer Name", "Segment", "Country", "City", "State",
         "Postal Code", "Region", "Product ID", "Category", "Sub-Category",
         "Product Name", "Sales", "Quantity", "Discount", "Profit"
HAVING COUNT(*) > 1;

-- Review repeated order/product pairs. Do not automatically treat these as duplicates.
SELECT "Order ID", "Product ID", "Product Name", COUNT(*) AS line_count,
       SUM("Quantity") AS total_quantity, ROUND(SUM("Sales"), 2) AS sales,
       ROUND(SUM("Profit"), 2) AS profit
FROM superstore
GROUP BY "Order ID", "Product ID", "Product Name"
HAVING COUNT(*) > 1
ORDER BY line_count DESC, "Order ID";
