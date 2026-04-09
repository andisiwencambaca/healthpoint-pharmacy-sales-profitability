--Monthly Revenue and Growth
WITH monthly_revenue AS (SELECT dd.year, dd.month_number,dp.country, dp.region, pr.category, SUM(fs.revenue) AS total_revenue,
        MIN(dd.date) AS month_start_date  -- for chronological ordering
    FROM fact_sales fs
    JOIN dim_date dd ON fs.datekey = dd.datekey
    JOIN dim_pharmacy dp ON fs.pharmacy_id = dp.pharmacy_id 
    JOIN dim_product pr ON fs.product_id = pr.product_id 
    GROUP BY dd.year, dd.month_number, dp.country, dp.region, pr.category),
    
lagged AS (select *, LAG(total_revenue) OVER (PARTITION BY country, region, category ORDER BY month_start_date) AS prev_revenue
    FROM monthly_revenue)

SELECT year, month_number,country, region, category, total_revenue, prev_revenue, (total_revenue - prev_revenue) / NULLIF(prev_revenue, 0) AS growth_rate
FROM lagged
ORDER BY year, month_number,country, region, category;

--Product Lifecyle
SELECT pr.product_name, pr.category, dd.year, country, region, SUM(revenue) AS total_revenue
FROM fact_sales fs
JOIN dim_date dd ON fs.datekey = dd.datekey
JOIN dim_pharmacy dp ON fs.pharmacy_id = dp.pharmacy_id 
JOIN dim_product pr ON fs.product_id = pr.product_id
where pr.is_discontinued ='No'
GROUP BY pr.product_name, pr.category, dd.year, country, region;

WITH monthly_revenue AS (
    SELECT 
        dd.year, 
        dd.month_number,
        dp.country, 
        dp.region, 
        pr.category, 
        SUM(fs.revenue) AS total_revenue,
        MIN(dd.date) AS month_start_date
    FROM fact_sales fs
    JOIN dim_date dd ON fs.datekey = dd.datekey
    JOIN dim_pharmacy dp ON fs.pharmacy_id = dp.pharmacy_id 
    JOIN dim_product pr ON fs.product_id = pr.product_id 
    GROUP BY 
        dd.year, dd.month_number, 
        dp.country, dp.region, pr.category
),

lagged AS (
    SELECT 
        *,
        LAG(total_revenue) OVER (
            PARTITION BY country, region, category 
            ORDER BY month_start_date
        ) AS prev_revenue
    FROM monthly_revenue
)

SELECT 
    year, 
    month_number,
    month_start_date,   -- ✅ ADD THIS
    country, 
    region, 
    category, 
    total_revenue, 
    prev_revenue, 
    (total_revenue - prev_revenue) / NULLIF(prev_revenue, 0) AS growth_rate
FROM lagged
ORDER BY month_start_date, country, region, category;