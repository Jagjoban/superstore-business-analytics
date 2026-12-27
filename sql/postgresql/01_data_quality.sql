-- Profile record counts, missing values, invalid numeric/date values.
SELECT COUNT(*) AS row_count,
       COUNT(DISTINCT "Row ID") AS unique_row_ids,
       COUNT(DISTINCT "Order ID") AS distinct_orders,
       COUNT(DISTINCT "Customer ID") AS distinct_customers,
       COUNT(*) FILTER (WHERE "Order ID" IS NULL OR btrim("Order ID") = '') AS missing_order_id,
       COUNT(*) FILTER (WHERE "Product ID" IS NULL OR btrim("Product ID") = '') AS missing_product_id,
       COUNT(*) FILTER (WHERE "Sales" < 0 OR "Quantity" <= 0 OR "Discount" < 0 OR "Discount" > 1) AS invalid_numeric_rows,
       COUNT(*) FILTER (WHERE "Ship Date" < "Order Date") AS ship_before_order
FROM superstore;

-- Exact duplicate records across all fields.
SELECT "Row ID", "Order ID", "Order Date", "Ship Date", "Ship Mode",
       "Customer ID", "Customer Name", "Segment", "Country", "City", "State",
       "Postal Code", "Region", "Product ID", "Category", "Sub-Category",
       "Product Name", "Sales", "Quantity", "Discount", "Profit", COUNT(*) AS copies
FROM superstore
GROUP BY "Row ID", "Order ID", "Order Date", "Ship Date", "Ship Mode",
         "Customer ID", "Customer Name", "Segment", "Country", "City", "State",
         "Postal Code", "Region", "Product ID", "Category", "Sub-Category",
         "Product Name", "Sales", "Quantity", "Discount", "Profit"
HAVING COUNT(*) > 1;

-- Review repeated order/product pairs; they are not automatically duplicates.
SELECT "Order ID", "Product ID", "Product Name", COUNT(*) AS line_count,
       SUM("Quantity") AS total_quantity, SUM("Sales") AS sales, SUM("Profit") AS profit
FROM superstore
GROUP BY "Order ID", "Product ID", "Product Name"
HAVING COUNT(*) > 1
ORDER BY line_count DESC, "Order ID";
