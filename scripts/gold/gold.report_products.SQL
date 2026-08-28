/* 
=================================================================
The gold.report_products view is designed as a business-ready 
analytical dataset that transforms transactional sales data 
into meaningful product performance insights and KPIs.

This Gold-layer report demonstrates my ability to move 
beyond basic SQL querying and apply analytical SQL, dimensional 
modeling concepts, aggregation logic, defensive calculations, 
and business-focused KPI development to create reporting-ready 
datasets.
=================================================================
*/


CREATE VIEW gold.report_products AS 
WITH base_query AS (
SELECT

f.order_number,
f.order_date,
f.customer_key,
f.sales_amount,
f.quantity,
p.product_key,
p.product_name,
p.category,
p.subcategory,
p.cost

FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON f.product_key = p.product_key
WHERE order_date IS NOT NULL
),

product_aggregation AS (
SELECT 
product_key,
product_name,
category,
subcategory,
SUM(sales_amount) total_sales,
SUM(quantity) total_quantity,
COUNT(DISTINCT order_number) total_orders,
COUNT(DISTINCT customer_key) total_customers,
DATEDIFF(month, MIN(order_date), MAX(order_date)) lifespan,
MAX(order_date) last_sale_date,
ROUND(AVG(CAST(sales_amount AS FLOAT) / NULLIF(quantity, 0)), 1) avg_selling_price
FROM base_query
GROUP BY 
product_key,
product_name,
category,
subcategory)

SELECT 
product_key,
product_name,
category,
subcategory,
total_sales,
total_quantity,
total_orders,
total_customers,
lifespan,
last_sale_date,
DATEDIFF(month, last_sale_date, GETDATE()) recency,
CASE WHEN total_sales > 50000 THEN 'High-Performer'
	 WHEN total_sales >= 10000 THEN 'Mid-Range'
	 ELSE 'Low-Performer'
END product_segment,
avg_selling_price,
CASE WHEN total_orders = 0 THEN 0
	 ELSE total_sales / total_orders
END avg_order_value,
CASE WHEN lifespan = 0 THEN total_sales
	 ELSE total_sales / lifespan
END avg_monthly_spend

FROM product_aggregation
