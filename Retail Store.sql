Use Project;

-- 1. Retrieve customer names and emails for email marketing
-- This helps the marketing team extract basic customer contact details for campaigns.
Select name, email from Customers;

-- 2. View complete product catalog with all available details
-- The product manager may want to review all product listings in one go.
SELECT * from products;

-- 3. List all unique product categories
-- Useful for analyzing the range of departments or for creating filters on the website.
Select distinct category from products;

-- 4. Show all products priced above ₹1,000
-- This helps identify high-value items for premium promotions or pricing strategy reviews.
SELECT * FROM products
WHERE price > 1000;


-- 5. Display products within a mid-range price bracket (₹2,000 to ₹5,000)
-- A merchandising team might need this to create a mid-tier pricing campaign.
SELECT * FROM products
WHERE price >= 2000 and 5000;


-- 6. Fetch data for specific customer IDs (e.g., from loyalty program list)
-- This is used when customer IDs are pre-selected from another system.
SELECT * FROM customers
WHERE customer_id in (2, 12, 20, 22);


-- 7. Identify customers whose names start with the letter ‘A’
-- Used for alphabetical segmentation in outreach or app display.
SELECT * FROM customers
WHERE name like "A%"; 

-- 8. List electronics products priced under ₹3,000
-- Used by merchandising or frontend teams to showcase budget electronics.
SELECT * FROM products
WHERE category = 'Electronics'and price <= 3000;


-- 9. Display product names and prices in descending order of price
-- This helps teams easily view and compare top-priced items.
SELECT name, price FROM products 
ORDER BY price desc ;


-- 10. Display product names and prices, sorted by price and then by name
-- The merchandising or catalog team may want to list products from most expensive to cheapest. If multiple products have the same price, they should be sorted alphabetically for clarity on storefronts or printed catalogs.
SELECT name, price FROM products 
ORDER BY price desc, name asc;


# Level 2: Filtering and Formatting
-- 1. Retrieve orders where customer information is missing (possibly due to data migration or deletion)
-- Used to identify orphaned orders or test data where customer_id is not linked.
SELECT * FROM orders WHERE customer_id is null;

-- 2. Display customer names and emails using column aliases for frontend readability
-- Useful for feeding into frontend displays or report headings that require user-friendly labels.
SELECT name as Customer_Name, email as Email_ID from customers;

-- 3. Calculate total value per item ordered by multiplying quantity and item price
-- This can help generate per-line item bill details or invoice breakdowns.
SELECT order_id, product_id, quantity, item_price, (quantity * item_price) as Total_Value
FROM order_items;

-- 4. Combine customer name and phone number in a single column
-- Used to show brief customer summaries or contact lists.
SELECT concat(name,'_',phone) as Customer_Details FROM Customers;

-- 5. Extract only the date part from order timestamps for date-wise reporting
-- Helps group or filter orders by date without considering time.
SELECT order_id, order_date, DATE(order_date) as Date from orders;

-- 6. List products that do not have any stock left
-- This helps the inventory team identify out-of-stock items.
SELECT category, stock_quantity FROM products WHERE stock_quantity = 0;



###__ Level 3: Aggregations __### 



-- 1. Count the total number of orders placed
-- Used by business managers to track order volume over time.
SELECT count(total_amount) as Count_Orders FROM orders;

-- 2. Calculate the total revenue collected from all orders
-- This gives the overall sales value.
SELECT sum(total_amount) as Total_Revenue from orders;


-- 3. Calculate the average order value
-- Used for understanding customer spending patterns.
SELECT avg(total_amount) as AVG_OrderValue FROM orders;

-- 4. Count the number of customers who have placed at least one order
-- This identifies active customers.
SELECT count(distinct customer_id)as ActiveCust_count from orders; 


-- 5. Find the number of orders placed by each customer
-- Helpful for identifying top or repeat customers.
SELECT customer_id, count(customer_id) as No_orders FROM orders GROUP BY customer_id;


-- 6. Find total sales amount made by each customer
SELECT customer_id, round(sum(total_amount)) as Total_Value FROM orders GROUP BY customer_id;

-- 7. List the number of products sold per category
-- This helps category managers assess performance by department.
Select category, count(name) as product_count from products group by category;

-- 8. Find the average item price per category
-- Useful to compare pricing across departments.
SELECT category, round(avg(price),2) as AVG_Price FROM products GROUP BY category;

-- 9. Show number of orders placed per day
-- Used to track daily business activity and demand trends.
SELECT Date(order_date) as Date, count(date(order_date)) as Order_Count FROM orders GROUP BY Date(order_date);

-- 10. List total payments received per payment method
-- Helps the finance team understand preferred transaction modes.
SELECT method, sum(amount_paid)as Sum_Amount FROM payments GROUP BY method ORDER BY Sum_Amount desc;



#####-----Level 4: Multi-Table Queries (JOINS)-----#####


-- 1. Retrieve order details along with the customer name (INNER JOIN)
SELECT O.Order_ID, C.Name, O.Total_Amount FROM Orders O JOIN Customers C ON O.Customer_ID = C.Customer_ID;

-- 2. Get list of products that have been sold (INNER JOIN with order_items) 
SELECT distinct P. * FROM Products P JOIN Order_items O ON P.Product_ID = O.Product_ID; 

-- 3. List all orders with their payment method (INNER JOIN)
SELECT O.Order_ID, P.Method FROM Orders O JOIN Payments P ON O.Order_ID = P.Order_ID;

-- 4. Get list of customers and their orders (LEFT JOIN)
SELECT C.Name, O.Order_ID From Customers C LEFT JOIN Orders O ON C.Customer_ID = O.Customer_ID; 

-- 5. List all products along with order item quantity (LEFT JOIN)
SELECT P.Name, SUM(O.Quantity) as Total_Qty FROM Products P LEFT JOIN Order_Items O ON P.Product_ID = O.Product_ID GROUP BY P.Name;

-- 6. List all payments including those with no matching orders (RIGHT JOIN)
SELECT P.Method, O.Order_ID FROM Orders O RIGHT JOIN Payments P ON O.Order_ID = P.Order_ID WHERE O.Order_ID is Null;

-- 7. Combine data from three tables: customer, order, and payment
SELECT C.Name, O.Order_ID, P.Method, P.Amount_Paid FROM Customers C 
JOIN Orders O ON C.Customer_ID = O.Customer_ID 
JOIN Payments P ON O.Order_ID = P.Order_ID;


##### Level 5: Subqueries (Inner Queries) #####

-- 1. List all products priced above the average product price
SELECT Name, Category, Price 
FROM Products 
WHERE Price > (
SELECT Avg(Price) 
FROM Products
);

-- 2. Find customers who have placed at least one order
SELECT Name FROM Customers WHERE Customer_ID IN (SELECT DISTINCT Customer_ID FROM Orders);

-- 3. Show orders whose total amount is above the average for that customer
SELECT * FROM Orders WHERE Total_Amount > (SELECT Avg(Total_Amount) FROM Orders);


-- 4. Display customers who haven’t placed any orders
SELECT Order_id, Customer_id FROM Orders 
Where Customer_id NOT IN (SELECT Customer_id FROM Customers);

-- 5. Show products that were never ordered
SELECT Product_ID, Name FROM Products
WHERE Product_ID NOT IN (SELECT Product_ID FROM Order_Items);

-- 6. Show highest value order per customer
SELECT Customer_ID, MAX(Total_Amount) AS Highest_Value FROM Orders GROUP BY Customer_ID;
-- OR
SELECT Customer_id, Total_Amount FROM Orders O1 
WHERE Total_Amount = (SELECT Max(Total_Amount) FROM Orders O2 
WHERE O1.Customer_id = O2.Customer_id);


-- 7. Highest Order Per Customer (Including Names)
SELECT Name, Total_Amount FROM Customers C, Orders O1
WHERE C.Customer_ID = O1.Customer_ID AND Total_Amount = (SELECT MAX(Total_Amount) 
FROM Orders O2 WHERE O1.Customer_ID = O2.Customer_ID);



#####_____Level 6: Set Operations_____#####

-- 1. List all customers who have either placed an order or written a product review
SELECT C.Customer_ID, C.Name
FROM Customers C
JOIN Orders O 
ON C.Customer_ID = O.Customer_ID
UNION
SELECT C.Customer_ID, C.Name
FROM Customers C
JOIN Product_Reviews R
ON C.Customer_ID = R.Customer_ID;




-- 2. List all customers who have placed an order as well as reviewed a product [intersect not supported]
SELECT Customer_ID, Name FROM Customers C 
WHERE EXISTS (SELECT 1 FROM Orders O 
WHERE O.Customer_ID = C.Customer_ID)
AND EXISTS (SELECT 1 FROM Product_Reviews R 
WHERE R.Customer_ID = C.Customer_ID);

