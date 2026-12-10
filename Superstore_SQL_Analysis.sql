SELECT *
FROM superstore_analysis.orders
LIMIT 10;
SELECT ROUND(SUM(sales), 2) AS total_sales
FROM superstore_analysis.orders;
SELECT ROUND(SUM(profit), 2) AS total_profit
FROM superstore_analysis.orders;
SELECT ROUND(
    SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2
) AS profit_margin
FROM superstore_analysis.orders;
SELECT COUNT(DISTINCT order_id) AS total_orders
FROM superstore_analysis.orders;
SELECT COUNT(DISTINCT customer_id) AS total_customers
FROM superstore_analysis.orders;
SELECT ROUND(
    SUM(sales) / NULLIF(COUNT(DISTINCT order_id), 0), 2
) AS average_order_value
FROM superstore_analysis.orders;
SELECT SUM(quantity) AS total_quantity_sold
FROM superstore_analysis.orders;
SELECT SUM(quantity) AS total_quantity_sold
FROM superstore_analysis.orders;
SELECT ROUND(AVG(discount) * 100, 2)
    AS average_discount_percentage
FROM superstore_analysis.orders;
SELECT category,
       ROUND(SUM(sales), 2) AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit
FROM superstore_analysis.orders
GROUP BY category
ORDER BY total_sales DESC;
SELECT region,
       ROUND(SUM(sales), 2) AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit,
       COUNT(DISTINCT order_id) AS total_orders
FROM superstore_analysis.orders
GROUP BY region
ORDER BY total_sales DESC;
SELECT segment,
       COUNT(DISTINCT customer_id) AS total_customers,
       ROUND(SUM(sales), 2) AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit
FROM superstore_analysis.orders
GROUP BY segment
ORDER BY total_sales DESC;
SELECT sub_category,
       ROUND(SUM(sales), 2) AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit,
       ROUND(SUM(profit) /
       NULLIF(SUM(sales), 0) * 100, 2)
       AS profit_margin
FROM superstore_analysis.orders
GROUP BY sub_category
ORDER BY profit_margin DESC;
SELECT product_id,
       product_name,
       ROUND(SUM(sales), 2) AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit
FROM superstore_analysis.orders
GROUP BY product_id, product_name
ORDER BY total_sales DESC
LIMIT 10;
SELECT product_id,
       product_name,
       ROUND(SUM(sales), 2) AS total_sales,
       ROUND(SUM(profit), 2) AS total_loss
FROM superstore_analysis.orders
GROUP BY product_id, product_name
HAVING SUM(profit) < 0
ORDER BY total_loss ASC
LIMIT 10;
SELECT discount * 100 AS discount_percentage,
       COUNT(*) AS total_transactions,
       ROUND(SUM(sales), 2) AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit,
       ROUND(SUM(profit) /
       NULLIF(SUM(sales), 0) * 100, 2)
       AS profit_margin
FROM superstore_analysis.orders
GROUP BY discount
ORDER BY discount ASC;
SELECT state,
       ROUND(SUM(sales), 2) AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit,
       COUNT(DISTINCT order_id) AS total_orders
FROM superstore_analysis.orders
GROUP BY state
ORDER BY total_sales DESC
LIMIT 10;
SELECT customer_id,
       customer_name,
       COUNT(DISTINCT order_id) AS total_orders,
       ROUND(SUM(sales), 2) AS total_spending,
       ROUND(SUM(profit), 2) AS total_profit
FROM superstore_analysis.orders
GROUP BY customer_id, customer_name
ORDER BY total_spending DESC
LIMIT 10;
SELECT customer_id,
       customer_name,
       COUNT(DISTINCT order_id) AS total_orders,
       ROUND(SUM(sales), 2) AS total_spending
FROM superstore_analysis.orders
GROUP BY customer_id, customer_name
HAVING COUNT(DISTINCT order_id) > 1
ORDER BY total_orders DESC;
SELECT order_date
FROM superstore_analysis.orders
LIMIT 10;
SELECT DATE_FORMAT(
       STR_TO_DATE(order_date, '%m/%d/%Y'),
       '%Y-%m') AS sales_month,
       ROUND(SUM(sales), 2) AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit
FROM superstore_analysis.orders
GROUP BY sales_month
ORDER BY sales_month;
SELECT YEAR(STR_TO_DATE(order_date, '%m/%d/%Y'))
       AS sales_year,
       ROUND(SUM(sales), 2) AS total_sales,
       ROUND(SUM(profit), 2) AS total_profit,
       COUNT(DISTINCT order_id) AS total_orders
FROM superstore_analysis.orders
GROUP BY sales_year
ORDER BY sales_year;
SELECT
    CASE
        WHEN discount IS NULL THEN 'Unknown'
        WHEN discount = 0 THEN 'No Discount'
        WHEN discount <= 0.20 THEN 'Low Discount'
        WHEN discount <= 0.40 THEN 'Medium Discount'
        ELSE 'High Discount'
    END AS discount_level,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM superstore_analysis.orders
GROUP BY discount_level
ORDER BY total_profit DESC;
SELECT order_id,
       ROUND(SUM(sales), 2) AS order_value
FROM superstore_analysis.orders
GROUP BY order_id
HAVING SUM(sales) > (
    SELECT SUM(sales) /
           NULLIF(COUNT(DISTINCT order_id), 0)
    FROM superstore_analysis.orders
)
ORDER BY order_value DESC;
WITH product_sales AS (
    SELECT category,
           product_id,
           product_name,
           SUM(sales) AS total_sales
    FROM superstore_analysis.orders
    GROUP BY category, product_id, product_name
)
SELECT category,
       product_name,
       ROUND(total_sales, 2) AS total_sales,
       DENSE_RANK() OVER (
           PARTITION BY category
           ORDER BY total_sales DESC
       ) AS product_rank
FROM product_sales
ORDER BY category, product_rank;
WITH monthly_sales AS (
    SELECT DATE_FORMAT(
        STR_TO_DATE(order_date, '%m/%d/%Y'),
        '%Y-%m') AS sales_month,
        SUM(sales) AS total_sales
    FROM superstore_analysis.orders
    GROUP BY sales_month
),
growth_analysis AS (
    SELECT sales_month,
           total_sales,
           LAG(total_sales) OVER (
               ORDER BY sales_month
           ) AS previous_month_sales
    FROM monthly_sales
)
SELECT sales_month,
       ROUND(total_sales, 2) AS total_sales,
       ROUND(previous_month_sales, 2) AS previous_sales,
       ROUND(
           (total_sales - previous_month_sales) /
           NULLIF(previous_month_sales, 0) * 100, 2
       ) AS growth_percentage
FROM growth_analysis
ORDER BY sales_month;
WITH monthly_sales AS (
    SELECT DATE_FORMAT(
        STR_TO_DATE(order_date, '%m/%d/%Y'),
        '%Y-%m') AS sales_month,
        SUM(sales) AS total_sales
    FROM superstore_analysis.orders
    GROUP BY sales_month
)
SELECT sales_month,
       ROUND(total_sales, 2) AS monthly_sales,
       ROUND(SUM(total_sales) OVER (
           ORDER BY sales_month
           ROWS BETWEEN UNBOUNDED PRECEDING
           AND CURRENT ROW
       ), 2) AS cumulative_sales
FROM monthly_sales
ORDER BY sales_month;
SELECT category,
       ROUND(SUM(sales), 2) AS category_sales,
       ROUND(
           SUM(sales) /
           NULLIF(SUM(SUM(sales)) OVER (), 0)
           * 100, 2
       ) AS revenue_contribution
FROM superstore_analysis.orders
GROUP BY category
ORDER BY revenue_contribution DESC;
WITH product_sales AS (
    SELECT category,
           product_id,
           product_name,
           SUM(sales) AS total_sales
    FROM superstore_analysis.orders
    GROUP BY category, product_id, product_name
),
category_average AS (
    SELECT category,
           AVG(total_sales) AS avg_product_sales
    FROM product_sales
    GROUP BY category
)
SELECT p.category,
       p.product_name,
       ROUND(p.total_sales, 2) AS product_sales,
       ROUND(c.avg_product_sales, 2) AS category_average
FROM product_sales p
INNER JOIN category_average c
    ON p.category = c.category
WHERE p.total_sales > c.avg_product_sales
ORDER BY p.category, p.total_sales DESC;
WITH customer_orders AS (
    SELECT customer_id,
           COUNT(DISTINCT order_id) AS total_orders
    FROM superstore_analysis.orders
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
)
SELECT COUNT(*) AS total_customers,
       SUM(CASE
           WHEN total_orders > 1 THEN 1
           ELSE 0
       END) AS repeat_customers,
       ROUND(
           SUM(CASE
               WHEN total_orders > 1 THEN 1
               ELSE 0
           END) / NULLIF(COUNT(*), 0) * 100, 2
       ) AS repeat_customer_percentage
FROM customer_orders;
SELECT
    COUNT(*) AS total_records,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2)
        AS profit_margin,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    ROUND(SUM(sales) / NULLIF(COUNT(DISTINCT order_id), 0), 2)
        AS average_order_value,
    SUM(quantity) AS total_quantity
FROM superstore_analysis.orders;

