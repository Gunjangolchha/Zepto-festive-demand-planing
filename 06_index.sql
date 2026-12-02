
-- Task 8: Indexing Optimization & Query Plan Analysis

-- 1. Query Plan Before Creating Index
-- Output: SCAN weekly_sales

EXPLAIN QUERY PLAN
SELECT *
FROM weekly_sales
WHERE sku_id = 13;

-- 2. Create Index on sku_id

CREATE INDEX IF NOT EXISTS idx_weekly_sales_sku_id
ON weekly_sales(sku_id);

-- 3. Query Plan After Creating Index
-- Output: SEARCH weekly_sales USING INDEX

EXPLAIN QUERY PLAN
SELECT *
FROM weekly_sales
WHERE sku_id = 13;

/*
Index Justification:

The column sku_id is suitable for indexing because it is used
for filtering weekly sales records. The index helps SQLite
locate matching records more efficiently instead of scanning
the entire weekly_sales table.
*/
