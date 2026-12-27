-- PostgreSQL table definition for data/superstore_clean.csv
CREATE TABLE IF NOT EXISTS superstore (
  "Row ID" INTEGER,
  "Order ID" TEXT,
  "Order Date" DATE,
  "Ship Date" DATE,
  "Ship Mode" TEXT,
  "Customer ID" TEXT,
  "Customer Name" TEXT,
  "Segment" TEXT,
  "Country" TEXT,
  "City" TEXT,
  "State" TEXT,
  "Postal Code" INTEGER,
  "Region" TEXT,
  "Product ID" TEXT,
  "Category" TEXT,
  "Sub-Category" TEXT,
  "Product Name" TEXT,
  "Sales" NUMERIC(14,4),
  "Quantity" INTEGER,
  "Discount" NUMERIC(4,2),
  "Profit" NUMERIC(12,4)
);

