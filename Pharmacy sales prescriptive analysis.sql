--High Volume, Low Margin Products
SELECT pr.product_name, pr.category, country, region, dd.year, SUM(units_sold) AS total_units,
    SUM(margin) AS total_margin,
    SUM(margin) * 1.0 / NULLIF(SUM(revenue),0) AS margin_pct
FROM fact_sales fs
JOIN dim_date dd ON fs.datekey = dd.datekey
JOIN dim_pharmacy dp ON fs.pharmacy_id = dp.pharmacy_id 
JOIN dim_product pr ON fs.product_id = pr.product_id
GROUP BY pr.product_name, pr.category, country, region, dd.year
HAVING SUM(units_sold) > 20
    AND SUM(margin) * 1.0 / NULLIF(SUM(revenue),0) < 0.2
order by total_units desc;

--Underperforming Pharmacies
WITH pharmacy_perf AS (SELECT dp.pharmacy_id, dp.pharmacy_name, region, country,dd.year, SUM(revenue) AS total_revenue
FROM fact_sales fs
JOIN dim_date dd ON fs.datekey = dd.datekey
JOIN dim_pharmacy dp ON fs.pharmacy_id = dp.pharmacy_id 
GROUP BY dp.pharmacy_id, dp.pharmacy_name, region, country,dd.year),

avg_perf AS (SELECT year, AVG(total_revenue) AS avg_revenue
    FROM pharmacy_perf
    GROUP BY year)
    
SELECT pharmacy_id, pharmacy_name,region, country,pp.year, total_revenue, ap.avg_revenue
FROM pharmacy_perf pp
JOIN avg_perf ap 
ON pp.Year = ap.Year
WHERE pp.total_revenue < ap.avg_revenue;

--Best Category per Region
WITH regional_category_ranks AS (
    SELECT region, country, dd.year, pr.category, SUM(revenue) AS total_revenue,
        RANK() OVER (PARTITION BY region, dd.year ORDER BY SUM(revenue) DESC) AS ranking
   FROM fact_sales fs
JOIN dim_date dd ON fs.datekey = dd.datekey
JOIN dim_pharmacy dp ON fs.pharmacy_id = dp.pharmacy_id 
JOIN dim_product pr ON fs.product_id = pr.product_id 
    GROUP BY region, country, dd.year, pr.category)
    
SELECT region, country, year, category, total_revenue
FROM regional_category_ranks
WHERE ranking = 1
ORDER BY region, year;