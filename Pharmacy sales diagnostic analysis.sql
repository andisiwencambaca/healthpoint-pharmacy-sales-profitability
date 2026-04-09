--Pharmacy vs Regional Benchmark
WITH base AS (
    SELECT region, dp.pharmacy_id, dd.year, pr.category, SUM(revenue) AS total_revenue, SUM(margin) AS total_margin
    FROM fact_sales fs
JOIN dim_date dd  ON fs.datekey = dd.datekey
JOIN dim_pharmacy dp ON fs.pharmacy_id  = dp.pharmacy_id 
JOIN dim_product pr ON fs.product_id = pr.product_id 
GROUP BY region, dp.pharmacy_id, dd.year, pr.category),

regional_avg AS (
    SELECT region, year, category, AVG(total_revenue) AS avg_revenue, AVG(total_margin) AS avg_margin
    FROM base
    GROUP BY region, year, category)
    
SELECT 
    b.region, b.pharmacy_id, b.year, b.category, total_revenue,total_margin, r.avg_revenue, r.avg_margin,
    b.total_revenue - r.avg_revenue AS revenue_diff,
    b.total_margin - r.avg_margin AS margin_diff
FROM base b
JOIN regional_avg r 
    ON b.region = r.region 
    AND b.year = r.year
    AND b.category = r.category;

--Promo Impact
SELECT promo_flag, dd.year, dp.country, dp.region, pr.category, SUM(revenue) AS total_revenue,
SUM(margin) AS total_margin,
    SUM(units_sold) AS total_units,
    SUM(margin) * 1.0 / NULLIF(SUM(revenue),0) AS margin_pct
FROM fact_sales fs
JOIN dim_date dd  ON fs.datekey = dd.datekey
JOIN dim_pharmacy dp ON fs.pharmacy_id  = dp.pharmacy_id 
JOIN dim_product pr ON fs.product_id = pr.product_id 
GROUP BY promo_flag, dd.year, dp.country, dp.region, pr.category;

--Units vs Margin
SELECT pr.product_name, pr.category, dp.country, dp.region, dd.year, SUM(units_sold) AS total_units, SUM(margin) AS total_margin
FROM fact_sales fs
JOIN dim_date dd  ON fs.datekey = dd.datekey
JOIN dim_pharmacy dp ON fs.pharmacy_id  = dp.pharmacy_id 
JOIN dim_product pr ON fs.product_id = pr.product_id 
GROUP BY pr.product_name, pr.category, dp.country, dp.region, dd.year;

--Regional Contribution (%)
SELECT region, country, dd.year, pr.category, SUM(revenue) AS total_revenue,
    SUM(revenue) * 1.0 
        / SUM(SUM(revenue)) OVER (PARTITION BY dd.year) AS contribution_pct
FROM fact_sales fs
JOIN dim_date dd  ON fs.datekey = dd.datekey
JOIN dim_pharmacy dp ON fs.pharmacy_id  = dp.pharmacy_id 
JOIN dim_product pr ON fs.product_id = pr.product_id 
GROUP BY region, country, dd.year, pr.category;