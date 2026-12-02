
-- TASK 6: PLAN TABLE AND EXPORTS

-- (a) Clean-week baseline and category uplift

WITH pre_festive AS (
    SELECT sku_id, AVG(units_sold) AS pre_festive_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
      AND stockout_days = 0
    GROUP BY sku_id
),
festive AS (
    SELECT sku_id, AVG(units_sold) AS festive_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
      AND stockout_days = 0
    GROUP BY sku_id
),
sku_uplift AS (
    SELECT p.sku_id,
           f.festive_avg / p.pre_festive_avg AS uplift
    FROM pre_festive p
    JOIN festive f ON p.sku_id = f.sku_id
),
category_uplift AS (
    SELECT s.category, AVG(u.uplift) AS category_uplift
    FROM sku_uplift u
    JOIN skus s ON u.sku_id = s.sku_id
    GROUP BY s.category
),
current_baseline AS (
    SELECT sku_id,
           COUNT(*) AS clean_weeks,
           AVG(units_sold) AS baseline_units
    FROM weekly_sales
    WHERE week_no BETWEEN 77 AND 88
      AND stockout_days = 0
    GROUP BY sku_id
)
SELECT
    s.sku_id,
    s.sku_name,
    s.category,
    cb.clean_weeks,
    ROUND(cb.baseline_units, 2) AS baseline_units,
    ROUND(cu.category_uplift, 4) AS category_uplift,
    ROUND(cb.baseline_units * cu.category_uplift, 0)
        AS planned_weekly_units,
    co.committed_weekly_units
FROM current_baseline cb
JOIN skus s ON cb.sku_id = s.sku_id
JOIN category_uplift cu ON s.category = cu.category
LEFT JOIN committed_orders co ON s.sku_id = co.sku_id
ORDER BY s.sku_id;

-- (b) Focus weeks export query
-- Export the result separately as focus_weeks.csv

WITH festive_totals AS (
    SELECT s.sku_id, s.sku_name, s.category,
           SUM(ws.units_sold) AS festive_units
    FROM weekly_sales ws
    JOIN skus s ON ws.sku_id = s.sku_id
    WHERE ws.week_no BETWEEN 37 AND 40
    GROUP BY s.sku_id, s.sku_name, s.category
),
ranked_skus AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY category
               ORDER BY festive_units DESC
           ) AS category_rank
    FROM festive_totals
),
focus_list AS (
    SELECT sku_id
    FROM ranked_skus
    WHERE category_rank <= 2
)
SELECT
    ws.week_no,
    ws.sku_id,
    s.sku_name,
    s.category,
    ws.units_sold
FROM weekly_sales ws
JOIN skus s ON ws.sku_id = s.sku_id
JOIN focus_list f ON ws.sku_id = f.sku_id
WHERE ws.week_no BETWEEN 77 AND 88
  AND ws.stockout_days = 0
ORDER BY ws.sku_id, ws.week_no;

-- (c) All-weeks category uplift comparison
WITH pre_festive AS (
    SELECT sku_id, AVG(units_sold) AS pre_festive_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
    GROUP BY sku_id
),
festive AS (
    SELECT sku_id, AVG(units_sold) AS festive_avg
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
    GROUP BY sku_id
),
sku_uplift AS (
    SELECT p.sku_id,
           f.festive_avg / p.pre_festive_avg AS uplift
    FROM pre_festive p
    JOIN festive f ON p.sku_id = f.sku_id
)
SELECT
    s.category,
    ROUND(AVG(u.uplift), 4) AS category_uplift_all_weeks
FROM sku_uplift u
JOIN skus s ON u.sku_id = s.sku_id
GROUP BY s.category
ORDER BY s.category;

-- Clean-week category uplifts:
-- Dry Fruits & Gifting: 2.0771
-- Pooja & Decor: 3.0651
-- Snacks & Beverages: 1.4270
-- Sweets & Mithai: 2.4028

-- All-weeks category uplifts:
-- Dry Fruits & Gifting: 2.0073
-- Pooja & Decor: 2.8552
-- Snacks & Beverages: 1.3723
-- Sweets & Mithai: 2.2939

-- All-weeks uplifts are lower because stock-out weeks
-- understate recorded sales and reduce the averages.
