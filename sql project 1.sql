USE `modelcarsdb`;
-- TASK1
-- 1.FIND THE TOP 10 CUSTOMER BY CREDIT LIMIT
select customerName, creditLimit from customers
order by creditLimit DESC
limit 10;
-- interpretation: this queries gives the customer name and creditlimit of the top 10 customers with the highest credit limits from the customer table
-- 2 FIND THE AVERAGE CREDIT LIMIT FOR CUSTOMERS IN EACH COUNTRY
select country, avg(creditLimit) as avgCreditLimit from customers
group by country;
-- interpretation: calculated the average credit limit of customers grouped by their country
-- 3) FIND THE NUMBER OF CUSTOMERS IN EAXH STATE
select state, count(*) as numCustomers from customers
group by state;
-- interpretation: used count to find the number of customers located in each state
-- 4) FIND THE CUSTOMERS WHO HAVEN'T PLACED ANY ORDER
select c.customerName from customers c
left join orders o on c.customerNumber = o.customerNumber
where o.orderNumber is null;
-- interpretation: identifies customers in the customer table who have no matching order in the order table
-- 5) CALCULATE TOTAL SALES FOR EACH CUSTOMER
select c.customername, sum(od.quantityOrdered * od.priceEach) as totalSales from customers c
join orders o on c.customernumber = o.customerNumber
join orderdetails od on o.orderNumber = od.orderNumber
group by c.customername;
-- interpretation: calculates the total sales amount for each customer by multiplying quantity and price from orderdetailes
-- 6)LIST CUSTOMERS WITH THEIR ASSIGNED SALES REPRESENTATIVES
 select c.customerName, e.firstName, e.lastName from customers c
join employees e on c.salesRepEmployeeNumber = e.employeeNumber;
-- interpretation: find the customer names along with the first and last name of their assigned sales representative from the employees tabble
-- 7) RETRIVES CUSTOMER INFORMATION WITH THEIR MOST RECENT PAYMENT DETAILS
select c.customerName, p.paymentDate, p.amount from customers c
join payments p on c.customerNumber = p.customerNumber
where (c.customerNumber, p.paymentDate) 
in (select customerNumber, max(paymentDate)
    from payments
    group by customerNumber
);
-- interpretaion:this query and subquery returns the customers most recent payment and latest payment date 
-- 8)  Identify the customers who have exceeded their credit limit
select c.customerName, c.creditLimit, sum(od.quantityOrdered * od.priceEach) as totalOrders
from customers c
join orders o on c.customerNumber = o.customerNumber
join orderdetails od on o.orderNumber = od.orderNumber
group by c.customerName, c.creditLimit
having totalOrders > c.creditLimit;
-- interpretation: finds customers whose total order value is greater than their credit limit.
-- 9)Find the names of all customers who have placed an order for a product from a specific product line
select distinct c.customername from customers c
join orders o on c.customernumber = o.customernumber
join orderdetails od on o.orderNumber = od.orderNumber
join products p on od.productCode = p.productCode
where p.productLine = 'Classic Cars';
-- interpretation: returns a unique list of customers who ordered items from a specified product line, like Classic Cars.
-- 10)Find the names of all customers who have placed an order for the most expensive product
select distinct c.customerName from customers c
join orders o on c.customerNumber = o.customerNumber
join orderdetails od on o.orderNumber = od.orderNumber
join products p on od.productCode = p.productCode
where p.buyPrice = (
    select max(buyPrice)
    from products
);
-- interpretation:Identifies customers who have ordered the product with the highest purchase price.

-- TASK2

-- 1 NUMBER OF EMPLOYEES WORKING IN EACH OFFICE
USE `modelcarsdb`;
SELECT offices.city, COUNT(employees.employeeNumber) AS Total_employees FROM employees
JOIN offices ON offices.officeCode = employees.officeCode
GROUP BY offices.city;
-- 2)Identify the offices with less than a certain number of employees (e.g., 3)
DELIMITER // 
create procedure Num_of_employees(IN Num_emp INT)
BEGIN
select offices.city, COUNT(employees.employeeNumber) as Total_employees from employees
join offices on offices.officeCode = employees.officeCode
group by offices.city having COUNT(employees.employeeNumber) < Num_emp;
END//
DELIMITER ;

CALL Num_of_employees(3);
-- 3) List offices along with their assigned territories
select officeCode, city, territory from offices;
-- 4)Find the offices that have no employees assigned to them
select o.officeCode, o.city from offices o
join employees e on o.officeCode = e.officeCode
WHERE e.employeeNumber IS NULL;
-- 5) MOST PROFITABILITY OFFICE BASED ON TOTAL SALES
select o.city, SUM(od.quantityOrdered*od.priceEach) as Total_sales from offices o
join employees e on e.officeCode = o.officeCode
join customers c on c.salesRepEmployeeNumber = e.employeeNumber
join orders ord on ord.customerNumber = c.customerNumber
join orderdetails od on od.orderNumber = ord.orderNumber
group by o.city order by Total_sales desc limit 1;
-- 6) FIND THE OFFICE WITH THE HIGHEST NO OF EMPLOYEES
select offices.city, COUNT(employees.employeeNumber) as Total_employees from employees
join offices on offices.officeCode = employees.officeCode
group by offices.city order by Total_employees desc limit 1;
-- 7)  AVERAGE CREDIT LIMIT OF CUSTOMER IN EACH OFFICE
select offices.city, AVG(customers.creditLimit) as Avg_credit_limit from customers
join employees on employees.employeeNumber = customers.salesRepEmployeeNumber
join offices on offices.officeCode = employees.officeCode
group by offices.city 
order by Avg_credit_limit desc limit 1;
-- 8)NUMBER OF OFFICE IN EACH COUNTRY
select country, COUNT(city) from offices group by country;
-- overall interpretation:This task supports data-driven decisions about staffing, office utilization, and regional coverage. It’s essential for improving organizational efficiency, strategic planning, and human resource management.
-- TASK3
-- 1)COUNT THE NO OF PRODUCTS IN EACH PRODUCT LINE
select productLine, COUNT(*) as product_count from products
group by productLine;
-- 2) FIND THE PRODUCT LINE WIT THE HIGHEST AVG PRODUCT PRICE
select productLine, AVG(MSRP) AS avg_price from products
group by productLine
order by avg_price desc limit 1;
-- 3) FIND ALL PRODUCTS WITH A PRICE B/W 50 AND 100(MSRP)
select productCode, productName, productLine, MSRP from products
where MSRP between 50 and 100;
-- 4)FIND THE TOTAL SALES AMOUNT FOR EACH PRODUCT LINE
select p.productLine, SUM(od.quantityOrdered * od.priceEach) As total_sales from orderdetails od
join products p on od.productCode = p.productCode
group by p.productLine;
-- 5) IDENTIFY PRODUCTS WITH LOW INVENTORY LEVELS(<10)
select productCode, productName, quantityInStock from products
where quantityInStock < 10;
-- 6)RETRIVES THE MOST EXPENSIVE PRODUCT BASED ON MSRP
select productCode, productName, MSRP from products
order by MSRP desc limit 1;
-- 7) CALCULATE TOTAL SALES FOR EACH PRODUCT
select p.productCode, p.productName, SUM(od.quantityOrdered * od.priceEach) as total_sales from products p
join orderdetails od on p.productCode = od.productCode
group by p.productCode, p.productName;
-- 8) identify top selling using sp
DELIMITER //
create procedure GetTopSellingProducts(IN topN INT)
BEGIN
    select p.productCode, p.productName, SUM(od.quantityOrdered) as total_quantity from products p
    join orderdetails od on p.productCode = od.productCode
    group by p.productCode, p.productNmae
    order by total_quantity desc limit topN;
END//
DELIMITER ;
-- 9)
select productCode, productName, productLine, quantityInStock from products
where quantityInStock < 10 and productLine in ('Classic Cars', 'Motorcycles');
-- 10) FIND PRODUCTS ORDERED BY MORE THAN 10 DIFF CUSTOMERS
select p.productCode, p.productName from products p
join orderdetails od on p.productCode = od.productCode
join orders o on od.orderNumber = o.orderNumber
group by p.productCode, p.productName
HAVING COUNT(DISTINCT o.customerNumber) > 10;
-- 11)Find products ordered more than the average order count for their product line
select products.productName, products.productLine, SUM(orderdetails.quantityOrdered) as Total_qty from products 
join orderdetails on orderdetails.productCode = products.productCode
group by products.productName, products.productLine
having SUM(orderdetails.quantityOrdered) >= (SELECT AVG(orderdetails.quantityOrdered) FROM products p2
join orderdetails ON orderdetails.productCode = p2.productCode 
where products.productLine = p2.productLine
group by p2.productLine);

select p.productName, p.productLine, SUM(od.quantityOrdered) as Total_qty from products p
join orderdetails od on od.productCode = p.productCode
group by p.productName, p.productLine
HAVING SUM(od.quantityOrdered) > (
    select avg(sub.total_qty)
    FROM (
        SELECT SUM(od2.quantityOrdered) AS total_qty
        FROM products p2
        JOIN orderdetails od2 ON od2.productCode = p2.productCode
        WHERE p2.productLine = p.productLine
        GROUP BY p2.productCode
    ) AS sub
);


-- overall interpreatation:This comprehensive analysis empowers decision-makers in:

-- 1.Inventory management (e.g., stock levels, restocking needs)

-- 2.Product performance tracking (e.g., revenue, customer reach)

-- 3.Strategic planning (e.g., pricing, sales focus)

-- 4.Customer insight (e.g., product popularity and engagement)

-- It supports operations, marketing, and supply chain teams with data-driven insights to optimize product portfolios and boost revenue.

