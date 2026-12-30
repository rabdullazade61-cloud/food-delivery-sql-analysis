


select *from raw_customers
where customer_id in(
    Select customer_id from raw_customers
    group by customer_id
    having count(*)>1)
    
    
```
DELETE FROM raw_customers
WHERE ROWID IN (
    SELECT rid
    FROM (
        SELECT ROWID AS rid,
               ROW_NUMBER() OVER (
                   PARTITION BY customer_id
                   ORDER BY ROWID
               ) AS rn
        FROM raw_customers
    )
    WHERE rn > 1
);
--Row id - ile hesablama 



select * from raw_customers;
--editing customer names in raw customers
select trim(initcap(name)) from raw_customers;
update raw_customers
set name=trim(initcap(name))
update raw_customers
set name=replace(name,'N/A','Unknown')

select distinct(DISTRICT) from raw_customers

select trim(initcap(DISTRICT)) from raw_customers;
update raw_customers
set DISTRICT=trim(initcap(DISTRICT))
select distinct(case when DISTRICT = 'Nerimanov' then 'Narimanov'
 when DISTRICT = 'Yasamall' then 'Yasamal'
  when DISTRICT = 'Nesimi' then 'Nasimi'
   when DISTRICT = 'Xetai' then 'Khatai' else DISTRICT
   end)as nw from raw_customers
update raw_customers
set DISTRICT=case when DISTRICT = 'Nerimanov' then 'Narimanov'
 when DISTRICT = 'Yasamall' then 'Yasamal'
  when DISTRICT = 'Nesimi' then 'Nasimi'
   when DISTRICT = 'Xetai' then 'Khatai' else DISTRICT
   end;



select * from raw_customers;
select case when DISTRICT is null or DISTRICT in ('-','N/A') then 'Unknown' else DISTRICT end   from raw_customers;
update raw_customers
set DISTRICT=(case when DISTRICT is null or DISTRICT in ('-','N/A') then 'Unknown' else DISTRICT end)

select case when trim(SIGNUP_DATE) like '____-__-__' then to_date(trim(SIGNUP_DATE),'yyyy-mm-dd')
when trim(SIGNUP_DATE) like '__.__.____' then to_date(trim(SIGNUP_DATE),'dd.mm.yyyy')
when trim(SIGNUP_DATE) like '__/__/____' then to_date(trim(SIGNUP_DATE),'dd/mm/yyyy')
else null end as times from raw_customers

select * from raw_customers
update raw_customers
set SIGNUP_DATE=case when trim(SIGNUP_DATE) like '____-__-__' then to_date(trim(SIGNUP_DATE),'yyyy-mm-dd')
when trim(SIGNUP_DATE) like '__.__.____' then to_date(trim(SIGNUP_DATE),'dd.mm.yyyy')
when trim(SIGNUP_DATE) like '__/__/____' then to_date(trim(SIGNUP_DATE),'dd/mm/yyyy')
else null end


ALTER TABLE raw_customers ADD signup_dt DATE;
select * from raw_customers
UPDATE raw_customers
SET signup_dt = TO_DATE(signup_date, 'DD-MON-RR', 'NLS_DATE_LANGUAGE=ENGLISH');

alter table raw_customers drop column SIGNUP_DATE;
alter table raw_customers rename column signup_dt to SIGNUP_DATE;

select * from raw_customers

COMMIT;


-------------------------------------------------------------------------------


select  COURIER_ID,count(*) from raw_couriers
group by COURIER_ID
having count(*)>1;

update raw_couriers
set name=trim(initcap(name))

update raw_couriers
set VEHICLE_TYPE=trim(initcap(VEHICLE_TYPE))

select case when VEHICLE_TYPE='Moto' then  'Motorcycle'
when VEHICLE_TYPE ='-' then 'Unknown' else VEHICLE_TYPE end as nw 
from raw_couriers

update raw_couriers
set VEHICLE_TYPE=
case when VEHICLE_TYPE='Moto' then  'Motorcycle'
when VEHICLE_TYPE ='-' then 'Unknown' else VEHICLE_TYPE end

select * from raw_couriers;
commit;

-------------------------------------------------------------------------------
select * from raw_restaurants;

select  RESTAURANT_ID,count(*) from raw_restaurants
group by RESTAURANT_ID
having count(*)>1;

update raw_restaurants
set name=trim(initcap(name))
CUISINE=trim(initcap(CUISINE))
DISTRICT=trim(initcap(DISTRICT));

update raw_restaurants
set DISTRICT=
case when DISTRICT is null or DISTRICT ='-' then 'Unknown'
else DISTRICT end

update raw_restaurants
set CUISINE=case when CUISINE='-' then 'Unknown'
else CUISINE end 

commit;

--------------------------------------------------------------------------------
select * from raw_orders;

desc raw_orders;

select * from(
    select order_id, row_number() over(partition by order_id order by order_id) as rd
    from raw_orders)
    where rd>1;


delete from raw_orders
where rowid in(
select rowid from(select rowid, order_id, row_number() over(partition by order_id order by order_id) as rd
    from raw_orders)
where rd>1);

select count(*) from raw_orders;

update raw_orders
set CUSTOMER_ID=trim(CUSTOMER_ID),
RESTAURANT_ID=trim(RESTAURANT_ID),
COURIER_ID=trim(COURIER_ID);
update raw_orders
set COURIER_ID=case when COURIER_ID in('N/A','-') then null else trim(COURIER_ID) end,
STATUS=initcap(trim(STATUS));


UPDATE raw_orders
SET amount = NULL
WHERE TRIM(amount) IN ('N/A', '-');

UPDATE raw_orders
SET amount = TRIM(REPLACE(REPLACE(amount, 'AZN', ''), ',', '.'));


update raw_orders
set amount=abs(cast(trim(amount) as number(10,5)));

UPDATE raw_orders
SET rating = CASE
    WHEN TRIM(rating) IN ('1', '2', '3', '4', '5') THEN TRIM(rating)
    ELSE NULL
END;
UPDATE raw_orders
SET rating = cast(rating as number);

select case when trim(rating) in('-','-1') then null else cast(trim(rating) as integer) end
from raw_orders;


ALTER TABLE raw_orders ADD (
    order_dt DATE,
    promised_dt DATE,
    delivered_dt DATE
);

UPDATE raw_orders
SET order_dt = CASE
        WHEN order_time LIKE '____-__-__ __:__' THEN TO_DATE(order_time, 'YYYY-MM-DD HH24:MI')
        WHEN order_time LIKE '__.__.____ __:__' THEN TO_DATE(order_time, 'DD.MM.YYYY HH24:MI')
        WHEN order_time LIKE '__/__/____ __:__' THEN TO_DATE(order_time, 'DD/MM/YYYY HH24:MI')
    END,
    promised_dt = CASE
        WHEN promised_time LIKE '____-__-__ __:__' THEN TO_DATE(promised_time, 'YYYY-MM-DD HH24:MI')
        WHEN promised_time LIKE '__.__.____ __:__' THEN TO_DATE(promised_time, 'DD.MM.YYYY HH24:MI')
        WHEN promised_time LIKE '__/__/____ __:__' THEN TO_DATE(promised_time, 'DD/MM/YYYY HH24:MI')
    END,
    delivered_dt = CASE
        WHEN delivered_time LIKE '____-__-__ __:__' THEN TO_DATE(delivered_time, 'YYYY-MM-DD HH24:MI')
        WHEN delivered_time LIKE '__.__.____ __:__' THEN TO_DATE(delivered_time, 'DD.MM.YYYY HH24:MI')
        WHEN delivered_time LIKE '__/__/____ __:__' THEN TO_DATE(delivered_time, 'DD/MM/YYYY HH24:MI')
    END;


SELECT order_time, order_dt, promised_time, promised_dt, delivered_time, delivered_dt
FROM raw_orders
WHERE (order_dt IS NULL AND order_time NOT IN ('N/A', '-'))
   OR (promised_dt IS NULL AND promised_time NOT IN ('N/A', '-'))
   OR (delivered_dt IS NULL AND delivered_time NOT IN ('N/A', '-'));
   
   
   ALTER TABLE raw_orders DROP (order_time, promised_time, delivered_time);

ALTER TABLE raw_orders RENAME COLUMN order_dt TO order_time;
ALTER TABLE raw_orders RENAME COLUMN promised_dt TO promised_time;
ALTER TABLE raw_orders RENAME COLUMN delivered_dt TO delivered_time;


select * from raw_orders;

ALTER TABLE raw_orders ADD rating1 NUMBER;

UPDATE raw_orders
SET rating1 = CAST(rating AS NUMBER);

ALTER TABLE raw_orders DROP COLUMN rating;
ALTER TABLE raw_orders RENAME COLUMN rating1 TO rating;

