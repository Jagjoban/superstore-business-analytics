-- Performance by discount level. The relationship is descriptive, not causal.
SELECT "Discount", COUNT(*) AS order_lines,
       ROUND(SUM("Sales"), 2) AS sales,
       ROUND(SUM("Profit"), 2) AS profit,
       ROUND(100.0 * SUM("Profit") / NULLIF(SUM("Sales"), 0), 2) AS margin_pct,
       SUM(CASE WHEN "Profit" < 0 THEN 1 ELSE 0 END) AS loss_lines
FROM superstore
GROUP BY "Discount"
ORDER BY "Discount";

-- Product-level loss ranking, focusing attention on repeatable issues.
SELECT "Category", "Sub-Category", "Product ID", "Product Name",
       COUNT(*) AS order_lines,
       ROUND(SUM("Sales"), 2) AS sales,
       ROUND(SUM("Profit"), 2) AS profit,
       ROUND(100.0 * SUM("Profit") / NULLIF(SUM("Sales"), 0), 2) AS margin_pct,
       ROUND(AVG("Discount"), 3) AS avg_discount
FROM superstore
GROUP BY "Category", "Sub-Category", "Product ID", "Product Name"
HAVING SUM("Profit") < 0
ORDER BY profit ASC
LIMIT 25;

-- Furniture loss breakdown by region and subcategory.
SELECT "Region", "Sub-Category", COUNT(*) AS order_lines,
       ROUND(SUM("Sales"), 2) AS sales,
       ROUND(SUM("Profit"), 2) AS profit,
       ROUND(AVG("Discount"), 3) AS avg_discount
FROM superstore
WHERE "Category" = 'Furniture'
GROUP BY "Region", "Sub-Category"
ORDER BY profit ASC;
