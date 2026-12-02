
-- DATABASE VERIFICATION RESULTS
-- skus = 21
-- calendar_weeks = 92
-- weekly_sales = 1760
-- committed_orders = 20
-- Festive = 8
-- Regular = 84

SELECT COUNT(*) AS total_skus FROM skus;

SELECT COUNT(*) AS total_calendar_weeks FROM calendar_weeks;

SELECT COUNT(*) AS total_weekly_sales FROM weekly_sales;

SELECT COUNT(*) AS total_committed_orders FROM committed_orders;

SELECT season, COUNT(*) AS total_weeks
FROM calendar_weeks
GROUP BY season;
