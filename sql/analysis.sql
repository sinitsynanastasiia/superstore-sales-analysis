-- SQLite. Таблица sales загружается из CSV в ноутбуке.

-- query
SELECT
    COUNT(DISTINCT "Order ID") AS orders,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND(SUM(Sales) / COUNT(DISTINCT "Order ID"), 2) AS average_order_value,
    ROUND(100.0 * SUM(Profit) / SUM(Sales), 2) AS profit_margin_pct
FROM sales;

-- query_categories
SELECT
    Category AS category,
    COUNT(DISTINCT "Order ID") AS orders,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND(100.0 * SUM(Profit) / SUM(Sales), 2) AS profit_margin_pct,
    ROUND(100.0 * SUM(Sales) / SUM(SUM(Sales)) OVER (), 2) AS sales_share_pct
FROM sales
GROUP BY Category
ORDER BY total_profit DESC;

-- query_furniture
SELECT
    "Sub-Category" AS subcategory,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND(100.0 * SUM(Profit) / SUM(Sales), 2) AS profit_margin_pct
FROM sales
WHERE Category = 'Furniture'
GROUP BY "Sub-Category"
ORDER BY total_profit;

-- query_discounts
SELECT
    "Sub-Category" AS subcategory,
    Discount AS discount,
    COUNT(*) AS order_lines,
    ROUND(SUM(Sales), 2) AS total_sales,
    ROUND(SUM(Profit), 2) AS total_profit,
    ROUND(100.0 * SUM(Profit) / SUM(Sales), 2) AS profit_margin_pct
FROM sales
WHERE Category = 'Furniture'
GROUP BY "Sub-Category", Discount
ORDER BY subcategory, discount;

-- query_monthly
WITH monthly AS (
    SELECT
        strftime('%Y-%m', "Order Date") AS month,
        COUNT(DISTINCT "Order ID") AS orders,
        SUM(Sales) AS total_sales,
        SUM(Profit) AS total_profit
    FROM sales
    GROUP BY strftime('%Y-%m', "Order Date")),
with_previous AS (SELECT *, LAG(total_sales) OVER (ORDER BY month) AS previous_sales
    FROM monthly)
SELECT
    month,
    orders,
    ROUND(total_sales, 2) AS total_sales,
    ROUND(total_profit, 2) AS total_profit,
    ROUND(total_sales / orders, 2) AS average_order_value,
    ROUND(100.0 * total_profit / total_sales, 2) AS profit_margin_pct,
    ROUND(100.0 * (total_sales - previous_sales) / NULLIF(previous_sales, 0), 2) AS sales_growth_pct
FROM with_previous
ORDER BY month;
