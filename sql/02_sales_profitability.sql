-- Sales, profit, margin, orders, and loss-making lines by year.
SELECT strftime('%Y', date("Order Date")) AS order_year,
       ROUND(SUM("Sales"), 2) AS sales,
       ROUND(SUM("Profit"), 2) AS profit,
       ROUND(100.0 * SUM("Profit") / NULLIF(SUM("Sales"), 0), 2) AS margin_pct,
       COUNT(DISTINCT "Order ID") AS orders,
       SUM(CASE WHEN "Profit" < 0 THEN 1 ELSE 0 END) AS loss_lines
FROM superstore
GROUP BY order_year
ORDER BY order_year;

-- Compare category and subcategory profitability.
SELECT "Category", "Sub-Category",
       ROUND(SUM("Sales"), 2) AS sales,
       ROUND(SUM("Profit"), 2) AS profit,
       ROUND(100.0 * SUM("Profit") / NULLIF(SUM("Sales"), 0), 2) AS margin_pct,
       SUM(CASE WHEN "Profit" < 0 THEN 1 ELSE 0 END) AS loss_lines
FROM superstore
GROUP BY "Category", "Sub-Category"
ORDER BY profit ASC;

-- State-level performance, useful for locating high-sales/low-profit areas.
SELECT "Region", "State", ROUND(SUM("Sales"), 2) AS sales,
       ROUND(SUM("Profit"), 2) AS profit,
       ROUND(100.0 * SUM("Profit") / NULLIF(SUM("Sales"), 0), 2) AS margin_pct
FROM superstore
GROUP BY "Region", "State"
ORDER BY profit ASC;
