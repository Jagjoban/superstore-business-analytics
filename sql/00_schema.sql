-- SQLite table definition for the cleaned Superstore CSV.
-- Create this table before importing data/superstore_clean.csv.
CREATE TABLE IF NOT EXISTS superstore (
  "Row ID" INTEGER,
  "Order ID" TEXT,
  "Order Date" TEXT, -- ISO 8601 YYYY-MM-DD
  "Ship Date" TEXT,  -- ISO 8601 YYYY-MM-DD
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
  "Sales" REAL,
  "Quantity" INTEGER,
  "Discount" REAL,
  "Profit" REAL
);
