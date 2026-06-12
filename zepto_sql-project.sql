
DROP TABLE zepto;

CREATE TABLE zepto (
    category VARCHAR(150),
    name VARCHAR(255),
    mrp DECIMAL(8,2),
    discountPercent DECIMAL(5,2),
    availableQuantity INT,
    discountedSellingPrice DECIMAL(8,2),
    weightInGms INT,
    outOfStock VARCHAR(10),
    quantity INT
);
select * from zepto;

-- data exploration
-- count rows
select count(*) from zepto;

-- sample data
select * from zepto
limit 10;

-- null values
select * from zepto
where name is null
or category is null
or mrp is null
or discountPercent is null
or availableQuantity is null
or discountedSellingPrice is null
or weightInGms is null
or outOfStock is null
or quantity is null;

-- different product
select distinct(category) from zepto;
-- different product count
select count(distinct(category)) from zepto;

-- product in stock vs out of stock
select outOfStock,count(*) as total from zepto
group by outOfStock;

-- product names presten multiple times
select name,count(*) as frequently from zepto
group by name
having count(*)>1
order by frequently desc;

-- data cleaning
-- product with price 0
select * from zepto
where mrp = 0 or discountedSellingPrice = 0; -- 1 row found

-- adding primary key 
ALTER TABLE zepto
ADD COLUMN ser_id INT AUTO_INCREMENT PRIMARY KEY FIRST;
select * from zepto;

DESCRIBE zepto;

-- delete product with price 0
delete from zepto
where id = 3624; -- successfully delete that row

-- convert paise to rupees
UPDATE zepto
set mrp=mrp/100.00,
discountedSellingPrice=discountedSellingPrice/100.00;
-- because safe mode is on so we have to do this way
SET SQL_SAFE_UPDATES = 0;
UPDATE zepto
SET mrp = mrp / 100.00,
    discountedSellingPrice = discountedSellingPrice / 100.00;
SET SQL_SAFE_UPDATES = 1;

select * from zepto;

-- Q1. Find top 10 best-value products based on the discount-percentage.
select distinct name,mrp,discountPercent,discountedSellingPrice from zepto
order by discountPercent desc
limit 10;

-- Q.2 what are the products with mrp is high but out of stock
select distinct name,mrp,outOfStock from zepto
where outOfStock = 'True'
order by mrp desc
limit 10;

-- Q.3 Calculate estamited revenue for each category
select category, 
sum(discountedSellingPrice*availableQuantity) as total_revenue from zepto
group by category
order by total_revenue;

-- find all the products  where mrp is greater then 500 and  discount is less then 10%
select * from zepto
where mrp > 500 and discountPercent < 10; -- this are famous items

-- identify  top 10 category  offring highest average discount %
select category,
round(avg(discountPercent),2) as high_avg_discount from zepto
group by category
order by high_avg_discount desc
limit 10;

-- find the price per gm for products above 100 gm and sort by best value
SELECT name,
weightInGms,
discountedSellingPrice,
ROUND(discountedSellingPrice / weightInGms, 2) AS price_per_gm
FROM zepto
WHERE weightInGms > 100
ORDER BY price_per_gm ASC;

-- group all the product like low medium high
SELECT distinct name, category,mrp,
    CASE
        WHEN mrp < 100 THEN 'Low'
        WHEN mrp BETWEEN 100 AND 500 THEN 'Medium'
        ELSE 'High'
    END AS price_category
FROM zepto;

-- what is total weight per catogory
select category, sum(weightInGms*availableQuantity)as category_weight
from zepto
group by category
order by category_weight desc;

