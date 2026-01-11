							--Retail Sales Data Analysis and Reporting - P1--

--Create Table
use RSAP --imported external table in db hence had to specify the db
drop table if exists retail_sales;
create table retail_sales
		(transactions_id int primary key,	
		sale_date date,
		sale_time time,
		customer_id int,
		gender varchar (10),
		age int,
		category varchar (20),
		quantity int,	
		price_per_unit float,	
		cogs float ,
		total_sale float);

/*EXEC sp_rename 'retail_sals.quantiy','quantity','COLUMN'; */


--inserted the imported table data into the required table
insert into retail_sales
select * 
from rsadata  


select * from retail_sales
select * from rsadata 
select count (*) as cnt_fr from retail_sales --to check the total schema

--Checking the null values in schema
select * from retail_sales
where transactions_id is Null
or sale_date is null
or sale_time is null
or gender is null
or age is null
or category is null
or quantity is null
or price_per_unit is null
or cogs is null
or total_sale is null

--deleted the null values from the tables
delete from retail_sales
where transactions_id is Null
or sale_date is null
or sale_time is null
or gender is null
or age is null
or category is null
or quantity is null
or price_per_unit is null
or cogs is null
or total_sale is null

--DATA EXPLORATION
--How many sales do we have?
Select count(*) as total_sales from retail_sales

--How many customers do we have?
select count(distinct customer_id) as uni_cus from retail_sales

--Q&A

--Retrieve all columns for sales made on 2022-11-05
select * from retail_sales 
where sale_date = '2022-11-05'

--Q2write a query to retrieve all transactions where category is clothing and the quantity sold >10 in nov-2022
SELECT *
FROM retail_sales
WHERE category = 'Clothing'
  AND quantity >= 4
  AND sale_date >= '2022-11-01'
  AND sale_date <  '2022-12-01';

--Q3Write a SQL query to calculate the total sales (total_sale) for each category.

select category,
	SUM(total_sale) as net_sale,
	count(*) as total_or
from retail_sales
group by category

--Q4Write a SQL query to find the average age of customers who purchased items from the 'Beauty' category.
select avg(age) as avg_age from retail_sales
where category = 'Beauty'

--Q5Write a SQL query to find all transactions where the total_sale is greater than 1000.
select * from retail_sales
where total_sale>1000

--Q6Write a SQL query to find the total number of transactions (transaction_id) made by each gender in each category.
select category, gender,
COUNT(*) as trans_total
from retail_sales
group by category, gender

--Q7 Write a SQL query to calculate the average sale for each month. Find out best selling month in each year.

--The avg function returns the average value of a numeric column

SELECT 
    sales_year,
    sales_month,
    avg_sale
FROM (
    SELECT
        YEAR(sale_date)  AS sales_year,
        MONTH(sale_date) AS sales_month,
        AVG(CAST(total_sale AS DECIMAL(10,2))) AS avg_sale,
        RANK() OVER (
            PARTITION BY YEAR(sale_date)
            ORDER BY AVG(CAST(total_sale AS DECIMAL(10,2))) DESC
        ) AS sales_rank
    FROM retail_sales
    GROUP BY
        YEAR(sale_date),
        MONTH(sale_date)
) t1
WHERE sales_rank = 1
ORDER BY sales_year;

--Q8 Write a SQL query to find the top 5 customers based on the highest total sales
SELECT TOP 5
    customer_id,
    SUM(TRY_CAST(total_sale AS DECIMAL(10,2))) AS total_sales
FROM retail_sales
GROUP BY customer_id
ORDER BY total_sales DESC;

--Q9 Write a SQL query to find the number of unique customers who purchased items from each category.:
SELECT 
    category,    
    COUNT(DISTINCT customer_id) as cnt_unique_cs
FROM retail_sales
GROUP BY category

/*Q10 Write a SQL query to create each shift and number of orders
(Example Morning <12, Afternoon Between 12 & 17, Evening >17*/

SELECT
    CASE
        WHEN DATEPART(HOUR, sale_time) < 12 THEN 'Morning'
        WHEN DATEPART(HOUR, sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END AS shift,
    COUNT(*) AS number_of_orders
FROM retail_sales
GROUP BY
    CASE
        WHEN DATEPART(HOUR, sale_time) < 12 THEN 'Morning'
        WHEN DATEPART(HOUR, sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
        ELSE 'Evening'
    END
ORDER BY number_of_orders DESC;
