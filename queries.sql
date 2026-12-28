-- Which region generates the highest/lowest revenue per quarter?
WITH add_flags AS (
    SELECT order_id, 
           freight, 
           order_date, 
           ship_country, 
           ship_via,
          CASE
            WHEN ship_via IN(1,2) THEN 'offline'
            ELSE 'online'
          END AS sale_channel,
          CASE
            WHEN EXTRACT(MONTH FROM order_date) BETWEEN 1 AND 3 THEN 'Q1'
            WHEN EXTRACT(MONTH FROM order_date) BETWEEN 4 AND 6 THEN 'Q2'
            WHEN EXTRACT(MONTH FROM order_date) BETWEEN 7 AND 9 THEN 'Q3'
            ELSE 'Q4'
          END AS quarter
  FROM hbsoe.orders
  ), count_sum AS (
  SELECT SUM(freight) AS amount, 
       ship_country, 
         quarter
  FROM add_flags
  GROUP BY ship_country, quarter
), ranked AS (
  SELECT *        
  FROM (SELECT *, 
             ROW_NUMBER() OVER(PARTITION BY quarter ORDER BY amount DESC ) AS top_rank,
             ROW_NUMBER() OVER(PARTITION BY quarter ORDER BY amount) AS low_rank
        FROM count_sum) t
)
SELECT ship_country,
       quarter,
       amount,
       CASE
          WHEN top_rank = 1 THEN 'TOP'
          WHEN low_rank = 1  THEN 'LOW'
       END AS ranked_by_price
FROM ranked
WHERE top_rank = 1 OR low_rank = 1
ORDER BY quarter, amount DESC;


-- Which region has the highest number of orders?
SELECT COUNT(order_id) AS orders_count, 
       ship_country
FROM hbsoe.orders
GROUP BY ship_country
ORDER BY orders_count DESC
LIMIT 5;


-- Which region has the highest number of orders in each quarter?
WITH add_flags AS (
    SELECT order_id, 
           freight, 
           order_date, 
           ship_country, 
           ship_via,
          CASE
            WHEN EXTRACT(MONTH FROM order_date) BETWEEN 1 AND 3 THEN 'Q1'
            WHEN EXTRACT(MONTH FROM order_date) BETWEEN 4 AND 6 THEN 'Q2'
            WHEN EXTRACT(MONTH FROM order_date) BETWEEN 7 AND 9 THEN 'Q3'
            ELSE 'Q4'
          END AS quarter
  FROM hbsoe.orders
  ) , count_sum AS (    
 SELECT quarter, 
        COUNT(order_id) AS orders_count, 
        ship_country,
        ROW_NUMBER() OVER (PARTITION BY quarter ORDER BY COUNT(order_id) DESC) AS rn 
 FROM add_flags
 GROUP BY quarter, ship_country
)
SELECT *
FROM count_sum
WHERE rn <= 5
ORDER BY quarter, orders_count DESC;


-- Which sales channel (online or offline) generates more revenue? 
WITH add_flags AS (
    SELECT order_id, 
           freight, 
           order_date, 
           ship_country, 
           ship_via,
          CASE
            WHEN ship_via IN(1,2) THEN 'offline'
            ELSE 'online'
          END AS sale_channel
      FROM hbsoe.orders
  )
SELECT SUM(freight) AS total_amount, 
       sale_channel
FROM add_flags
GROUP BY sale_channel
ORDER BY total_amount DESC;

  
-- Which sales channel (online or offline) generates more revenue in each quarter?(to identify seasonal trends)
WITH add_flags AS (
    SELECT order_id, 
           freight, 
           order_date, 
           ship_country, 
           ship_via,
          CASE
            WHEN ship_via IN(1,2) THEN 'offline'
            ELSE 'online'
          END AS sale_channel,
          CASE
            WHEN EXTRACT(MONTH FROM order_date) BETWEEN 1 AND 3 THEN 'Q1'
            WHEN EXTRACT(MONTH FROM order_date) BETWEEN 4 AND 6 THEN 'Q2'
            WHEN EXTRACT(MONTH FROM order_date) BETWEEN 7 AND 9 THEN 'Q3'
            ELSE 'Q4'
          END AS quarter
  FROM hbsoe.orders
  )
SELECT quarter, 
       SUM(freight) AS total_amount, 
       sale_channel
FROM add_flags
GROUP BY sale_channel, quarter
ORDER BY quarter, total_amount DESC;


-- Country with the highest average freight value
SELECT ship_country, 
       SUM(freight) AS total_amount,
       AVG(freight) AS avg_amount
FROM hbsoe.orders
GROUP BY ship_country
ORDER BY avg_amount DESC;

-- Country with the highest total freight value
SELECT ship_country, 
       SUM(freight) AS total_amount,
       AVG(freight) AS avg_amount
FROM hbsoe.orders
GROUP BY ship_country
ORDER BY total_amount DESC;


WITH add_flags AS (
    SELECT freight, order_id,
        CASE
            WHEN EXTRACT(MONTH FROM order_date) BETWEEN 1 AND 3 THEN 'Q1'
            WHEN EXTRACT(MONTH FROM order_date) BETWEEN 4 AND 6 THEN 'Q2'
            WHEN EXTRACT(MONTH FROM order_date) BETWEEN 7 AND 9 THEN 'Q3'
            ELSE 'Q4'
        END AS quarter
    FROM hbsoe.orders
)
SELECT quarter,
    COUNT(order_id) AS orders_count,
    SUM(freight) AS total_revenue,
    AVG(freight) AS avg_check
FROM add_flags
GROUP BY quarter
ORDER BY quarter;


WITH add_flags AS (
    SELECT freight,
        CASE
            WHEN ship_via IN (1, 2) THEN 'offline'
            ELSE 'online'
        END AS sale_channel
    FROM hbsoe.orders
)
SELECT sale_channel,
    COUNT(*) as orders_count,
    SUM(freight) as total_revenue,
    AVG(freight) as avg_check
FROM add_flags
GROUP BY sale_channel
ORDER BY total_revenue DESC;


