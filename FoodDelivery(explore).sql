select * from raw_orders;
select * from raw_restaurants;
select * from raw_couriers;
select * from raw_customers;
select count(distinct customer_id) as number_customers,count(distinct order_id) as number_orders,sum(amount) as revenue,round(avg(rating),2) as average_rating
from raw_orders
where status='Delivered';
select extract(month from order_time) as number_month,to_char(ORDER_TIME,'Month') as order_date,sum(amount) as revenue,lag(sum(amount)) over(order by  extract(month from order_time) asc) as previous_revenue,
round((sum(amount)-lag(sum(amount)) over(order by  extract(month from order_time) asc))/lag(sum(amount)) over(order by  extract(month from order_time) asc) *100,2) as growth_percent
from raw_orders
where status='Delivered'
group by to_char(ORDER_TIME,'Month'),
 extract(month from order_time)
order by number_month asc;


select r.name,r.CUISINE,r.DISTRICT,sum(o.amount) as revenue 
from raw_orders o
left join raw_restaurants  r
on r.RESTAURANT_ID=o.RESTAURANT_ID
where o.status='Delivered'
GROUP by r.name,r.CUISINE,r.DISTRICT
order by revenue desc
fetch first 5 rows only;

select c.NAME,c.VEHICLE_TYPE,count(o.order_id) as order_count, round(avg(o.rating),2) as average_rating
from raw_orders o
left join raw_couriers c
using(COURIER_ID)
where o.status='Delivered'
GROUP by c.NAME,c.VEHICLE_TYPE
order by 3 desc,4 desc;

with loyalth_customer as(
    select c.customer_id,c.name,row_number() over(partition by c.customer_id, c.name order by c.name) as rn 
    from raw_orders o
    inner JOIN raw_customers c
    on c.customer_id=o.customer_id
    where o.status='Delivered')
select* from loyalth_customer
where rn>1;

SELECT
    ROUND(
        COUNT(CASE WHEN status = 'Cancelled' THEN 1 END) * 100
        / COUNT(*),
        2
    ) AS cancellation_rate
FROM raw_orders;


select r.restaurant_id,r.name,count(*) as all_orders,count(case when o.status='Cancelled' then 1 end) as cancelled_count_orders,round(count(case when o.status='Cancelled' then 1 end)*100/count(*),2) as cancel_rate,
sum(case when o.status='Cancelled' then o.amount end) as lost_revenue
from raw_orders o
inner join raw_restaurants r
on o.restaurant_id=r.restaurant_id
group by r.restaurant_id,r.name
having count(*)>5
order by 5 desc,6 desc nulls last;

SELECT r.name,r.cuisine,count(*),sum(o.amount) as revenue   FROM raw_restaurants r
join raw_orders o
on o.restaurant_id=r.restaurant_id
group by r.name,r.cuisine
order by revenue desc;



SELECT EXTRACT(HOUR FROM CAST(order_time AS TIMESTAMP)) AS hour,
       COUNT(*) AS all_orders,
       COUNT(CASE WHEN status = 'Cancelled' THEN 1 END) AS cancelled,
       ROUND(COUNT(CASE WHEN status = 'Cancelled' THEN 1 END) * 100 / COUNT(*), 2) AS cancel_rate,
       ROUND(SUM(COUNT(CASE WHEN status = 'Cancelled' THEN 1 END)) OVER () * 100
             / SUM(COUNT(*)) OVER (), 2) AS overall_rate
FROM raw_orders
where EXTRACT(HOUR FROM CAST(order_time AS TIMESTAMP)) between 15 and 22
GROUP BY EXTRACT(HOUR FROM CAST(order_time AS TIMESTAMP))
ORDER BY hour;


SELECT r.restaurant_id,
       r.name,
       COUNT(*) AS lunch_orders,
       COUNT(CASE WHEN o.status = 'Cancelled' THEN 1 END) AS cancelled
FROM raw_orders o
JOIN raw_restaurants r
  ON r.restaurant_id = o.restaurant_id
WHERE EXTRACT(HOUR FROM CAST(o.order_time AS TIMESTAMP)) BETWEEN 15 AND 22
GROUP BY r.restaurant_id, r.name
ORDER BY cancelled DESC, lunch_orders DESC
FETCH FIRST 10 ROWS ONLY;


SELECT c.vehicle_type,
       COUNT(*) AS all_orders,
       COUNT(CASE WHEN o.status = 'Cancelled' THEN 1 END) AS cancelled,
       ROUND(COUNT(CASE WHEN o.status = 'Cancelled' THEN 1 END) * 100 / COUNT(*), 2) AS cancel_rate
FROM raw_orders o
JOIN raw_couriers c
  ON c.courier_id = o.courier_id
WHERE EXTRACT(HOUR FROM CAST(o.order_time AS TIMESTAMP)) BETWEEN 15 AND 22
GROUP BY c.vehicle_type
ORDER BY cancel_rate DESC;


SELECT CASE WHEN EXTRACT(HOUR FROM CAST(order_time AS TIMESTAMP)) BETWEEN 11 AND 14
            THEN 'Gunduz' ELSE 'Axsam' END AS vaxt,
       COUNT(*) AS orders,
       ROUND(AVG((CAST(DELIVERED_TIME AS DATE) - CAST(order_time AS DATE)) * 1440), 1) AS avg_min,
       ROUND(MEDIAN((CAST(DELIVERED_TIME AS DATE) - CAST(order_time AS DATE)) * 1440), 1) AS median_min
FROM raw_orders
WHERE status = 'Delivered'
  AND DELIVERED_TIME IS NOT NULL
GROUP BY CASE WHEN EXTRACT(HOUR FROM CAST(order_time AS TIMESTAMP)) BETWEEN 11 AND 14
              THEN 'Gunduz' ELSE 'Axsam' END;




WITH monthly AS (
    SELECT TRUNC(order_time, 'MM') AS month,
           COUNT(*) AS all_orders,
           COUNT(CASE WHEN status = 'Delivered' THEN 1 END) AS delivered,
           COUNT(CASE WHEN status = 'Cancelled' THEN 1 END) AS cancelled,
           SUM(CASE WHEN status = 'Delivered' THEN amount END) AS revenue,
           SUM(CASE WHEN status = 'Cancelled' THEN amount END) AS lost_revenue
    FROM raw_orders
    GROUP BY TRUNC(order_time, 'MM')
)
SELECT month,
       all_orders,
       delivered,
       cancelled,
       ROUND(cancelled * 100 / all_orders, 2) AS cancel_rate,
       revenue,
       lost_revenue,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY month)) * 100
             / NULLIF(LAG(revenue) OVER (ORDER BY month), 0), 2) AS growth_percent
FROM monthly
ORDER BY month;




SELECT TRUNC(order_time, 'MM') AS ay,
       ROUND(AVG(amount), 2) AS avg_order,
       MEDIAN(amount) AS median_order,
       MAX(amount) AS max_order,
       COUNT(CASE WHEN amount > 500 THEN 1 END) AS big_orders,
       SUM(CASE WHEN amount > 500 THEN amount END) AS big_revenue
FROM raw_orders
WHERE status = 'Delivered'
GROUP BY TRUNC(order_time, 'MM')
ORDER BY ay;



SELECT order_id, amount
FROM raw_orders
WHERE amount > 200
  AND status = 'Delivered'
ORDER BY amount DESC;



UPDATE raw_orders
SET amount = amount / 100
WHERE order_id IN (380, 905, 302, 520, 524, 60, 314, 577, 404, 324);



SELECT MAX(order_time) FROM raw_orders;