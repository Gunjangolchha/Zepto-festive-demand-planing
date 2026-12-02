
-- TASK 5: RANKING AND WINDOW FUNCTIONS

-- (a) Focus List: Top 2 SKUs in each category
WITH festive_totals AS (
    SELECT
        s.sku_id,
        s.sku_name,
        s.category,
        SUM(ws.units_sold) AS festive_units
    FROM weekly_sales ws
    JOIN skus s
        ON ws.sku_id = s.sku_id
    WHERE ws.week_no BETWEEN 37 AND 40
    GROUP BY s.sku_id, s.sku_name, s.category
),
ranked_skus AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY category
            ORDER BY festive_units DESC
        ) AS category_rank
    FROM festive_totals
)
SELECT
    sku_id,
    sku_name,
    category,
    festive_units,
    category_rank
FROM ranked_skus
WHERE category_rank <= 2
ORDER BY category, category_rank;

-- (b) Running total for Sweets & Mithai
SELECT
    ws.week_no,
    SUM(ws.units_sold) AS weekly_units,
    SUM(SUM(ws.units_sold)) OVER (
        ORDER BY ws.week_no
    ) AS running_units
FROM weekly_sales ws
JOIN skus s
    ON ws.sku_id = s.sku_id
WHERE s.category = 'Sweets & Mithai'
AND ws.week_no BETWEEN 33 AND 40
GROUP BY ws.week_no
ORDER BY ws.week_no;
