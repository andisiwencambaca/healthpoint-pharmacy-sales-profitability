--KPI Base (use cards)
SELECT dd.year, country, region, pr.category, SUM(revenue) AS total_revenue, SUM(units_sold) AS total_units,
    SUM(margin) AS total_margin,
    SUM(margin) * 1.0 / NULLIF(SUM(fs.revenue),0) AS margin_pct
FROM fact_sales fs
JOIN dim_date dd  ON fs.datekey = dd.datekey
JOIN dim_pharmacy dp ON fs.pharmacy_id  = dp.pharmacy_id 
JOIN dim_product pr ON fs.product_id = pr.product_id 
GROUP BY dd.year, dp.country, dp.region, pr.category
order by dd.year;

--Time-series trend
SELECT dd.year, month_number, month_name, year_month, country, region, pr.category,SUM(revenue) AS total_revenue,
    SUM(margin) AS total_margin,
    SUM(units_sold) AS total_units
FROM fact_sales fs
JOIN dim_date dd  ON fs.datekey = dd.datekey
JOIN dim_pharmacy dp ON fs.pharmacy_id  = dp.pharmacy_id 
JOIN dim_product pr ON fs.product_id = pr.product_id
GROUP BY dd.year, dd.month_number, dd.month_name, dd.year_month, dp.country, dp.region, pr.category;

--Geography
SELECT country, region, city, dp.pharmacy_id, dp.latitude, dp.longitude, dd.year, pr.category,
    SUM(revenue) AS total_revenue,
    SUM(margin) AS roral_margin
FROM fact_sales fs
JOIN dim_date dd  ON fs.datekey = dd.datekey
JOIN dim_pharmacy dp ON fs.pharmacy_id  = dp.pharmacy_id 
JOIN dim_product pr ON fs.product_id = pr.product_id
GROUP BY country, region, city, dp.pharmacy_id, dp.latitude, dp.longitude, dd.year, pr.category;

--Product Performance
SELECT pr.category, pr.brand, country, region, dd.year, SUM(revenue) AS total_revenue, SUM(margin) AS total_margin,
    SUM(units_sold) AS total_units
FROM fact_sales fs
JOIN dim_date dd  ON fs.datekey = dd.datekey
JOIN dim_pharmacy dp ON fs.pharmacy_id  = dp.pharmacy_id 
JOIN dim_product pr ON fs.product_id = pr.product_id
GROUP BY pr.category, pr.brand, country, region, dd.year;