
-- TASK 4: AGGREGATION AND JOINS

-- (a) INNER JOIN + GROUP BY + HAVING
SELECT
    s.category,
    SUM(ws.units_sold) AS total_units,
    SUM(ws.stockout_days) AS total_stockout_days
FROM weekly_sales ws
INNER JOIN skus s
    ON ws.sku_id = s.sku_id
GROUP BY s.category
HAVING SUM(ws.units_sold) > 300000
ORDER BY total_units DESC;

-- (b) LEFT JOIN: SKU sales history
SELECT
    s.sku_id,
    s.sku_name,
    COUNT(ws.week_no) AS sku_weeks
FROM skus s
LEFT JOIN weekly_sales ws
    ON s.sku_id = ws.sku_id
GROUP BY s.sku_id, s.sku_name
ORDER BY sku_weeks ASC;

-- (c) Stock-out incidence by season
WITH season_totals AS (
    SELECT
        cw.season,
        COUNT(*) AS total_sku_weeks
    FROM weekly_sales ws
    JOIN calendar_weeks cw
        ON ws.week_no = cw.week_no
    GROUP BY cw.season
),
stockout_totals AS (
    SELECT
        cw.season,
        COUNT(*) AS affected_sku_weeks
    FROM weekly_sales ws
    JOIN calendar_weeks cw
        ON ws.week_no = cw.week_no
    WHERE ws.stockout_days > 0
    GROUP BY cw.season
)
SELECT
    st.season,
    st.total_sku_weeks,
    so.affected_sku_weeks,
    ROUND(
        so.affected_sku_weeks * 100.0 / st.total_sku_weeks,
        2
    ) AS incidence_pct
FROM season_totals st
JOIN stockout_totals so
    ON st.season = so.season;
