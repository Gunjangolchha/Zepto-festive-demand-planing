
import sqlite3
from collections import defaultdict

# Connect to database
conn = sqlite3.connect("zepto_festive.db")

# Load required records
query = """
SELECT w.week_no, w.sku_id, s.category,
       w.units_sold, w.stockout_days, c.season
FROM weekly_sales w
JOIN skus s ON w.sku_id = s.sku_id
JOIN calendar_weeks c ON w.week_no = c.week_no
"""

data = conn.execute(query).fetchall()

failures = 0

print("CROSS-CHECK VERIFICATION REPORT")
print("=" * 45)

# CHECK 1: Baseline sales verification
baseline = defaultdict(list)

for week, sku, category, units, stockout, season in data:
    if 77 <= week <= 88 and stockout == 0:
        baseline[sku].append(units)

sql_baseline = conn.execute("""
SELECT sku_id, ROUND(AVG(units_sold), 2)
FROM weekly_sales
WHERE week_no BETWEEN 77 AND 88
AND stockout_days = 0
GROUP BY sku_id
""").fetchall()

sql_map = dict(sql_baseline)

print("\n1. BASELINE VERIFICATION")

for sku in sorted(set(baseline) | set(sql_map)):
    values = baseline.get(sku, [])
    py = round(sum(values) / len(values), 2) if values else None
    sql = sql_map.get(sku)

    status = "PASS" if py == sql else "FAIL"
    if status == "FAIL":
        failures += 1

    print(f"SKU {sku}: Python={py}, SQL={sql}, {status}")

# CHECK 2: Stock-out incidence
season_total = defaultdict(int)
season_affected = defaultdict(int)

for week, sku, category, units, stockout, season in data:
    season_total[season] += 1
    if stockout > 0:
        season_affected[season] += 1

targets = {"Festive": 22.5, "Regular": 6.01}

print("\n2. STOCK-OUT VERIFICATION")

for season in sorted(season_total):
    total = season_total[season]
    affected = season_affected[season]
    percentage = round(affected * 100 / total, 2)

    status = "PASS" if percentage == targets.get(season) else "FAIL"

    if status == "FAIL":
        failures += 1

    print(f"{season}: {percentage}% | {status}")

# CHECK 3: Category-wise sales uplift
pre_sales = defaultdict(list)
festive_sales = defaultdict(list)
sku_category = {}

for week, sku, category, units, stockout, season in data:
    sku_category[sku] = category

    if stockout == 0:
        if 25 <= week <= 36:
            pre_sales[sku].append(units)
        elif 37 <= week <= 40:
            festive_sales[sku].append(units)

category_uplifts = defaultdict(list)

for sku in sku_category:
    if pre_sales[sku] and festive_sales[sku]:
        pre_avg = sum(pre_sales[sku]) / len(pre_sales[sku])
        festive_avg = sum(festive_sales[sku]) / len(festive_sales[sku])

        if pre_avg != 0:
            category_uplifts[sku_category[sku]].append(
                festive_avg / pre_avg
            )

sql_uplifts = conn.execute("""
WITH pre AS (
    SELECT sku_id, AVG(units_sold) AS avg_sales
    FROM weekly_sales
    WHERE week_no BETWEEN 25 AND 36
    AND stockout_days = 0
    GROUP BY sku_id
),
festive AS (
    SELECT sku_id, AVG(units_sold) AS avg_sales
    FROM weekly_sales
    WHERE week_no BETWEEN 37 AND 40
    AND stockout_days = 0
    GROUP BY sku_id
)
SELECT s.category, AVG(f.avg_sales / p.avg_sales)
FROM skus s
JOIN pre p ON s.sku_id = p.sku_id
JOIN festive f ON s.sku_id = f.sku_id
GROUP BY s.category
""").fetchall()

sql_uplift_map = dict(sql_uplifts)

print("\n3. CATEGORY UPLIFT VERIFICATION")

for category, values in sorted(category_uplifts.items()):
    py = round(sum(values) / len(values), 4)
    sql = round(sql_uplift_map[category], 4)

    status = "PASS" if py == sql else "FAIL"

    if status == "FAIL":
        failures += 1

    print(f"{category}: Python={py}, SQL={sql}, {status}")

conn.close()

# FINAL RESULT
print("\n" + "=" * 45)

if failures == 0:
    print("ALL CHECKS PASSED")
else:
    print("CHECKS FAILED:", failures)
