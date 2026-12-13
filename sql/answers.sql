/* ============================================================
   Bike Store Sales Analysis - SQL answers
   Engine : SQL Server 
   Tables : brands, categories, customers, order_items, orders,
            products, staffs, stocks, stores

   Notes
   - order_status: 1 = Pending, 2 = Processing, 3 = Rejected, 4 = Completed
   - Total sales for a line = quantity * list_price * (1 - discount)
   - "Products sold" means SUM(quantity) unless the question says otherwise
   ============================================================ */


/* ------------------------------------------------------------
   Q1. All customers with their orders, order status and dates
   LEFT JOIN keeps customers who have never ordered.
   ------------------------------------------------------------ */
SELECT c.customer_id,
       c.first_name,
       c.last_name,
       o.order_id,
       o.order_status,
       o.order_date
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.customer_id
ORDER BY c.customer_id, o.order_date;


/* ------------------------------------------------------------
   Q2. Total number of orders placed by each customer
   ------------------------------------------------------------ */
SELECT c.customer_id,
       c.first_name,
       c.last_name,
       COUNT(o.order_id) AS total_orders
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_orders DESC;


/* ------------------------------------------------------------
   Q3. Total sales for each product
   ------------------------------------------------------------ */
SELECT p.product_id,
       p.product_name,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS total_sales
FROM products AS p
JOIN order_items AS oi ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_sales DESC;


/* ------------------------------------------------------------
   Q4. Products that are currently out of stock
   A product counts as out of stock when its quantity across
   all stores is zero, including products with no stock row.
   ------------------------------------------------------------ */
SELECT p.product_id,
       p.product_name,
       ISNULL(SUM(s.quantity), 0) AS total_quantity
FROM products AS p
LEFT JOIN stocks AS s ON s.product_id = p.product_id
GROUP BY p.product_id, p.product_name
HAVING ISNULL(SUM(s.quantity), 0) = 0
ORDER BY p.product_name;


/* ------------------------------------------------------------
   Q5. Most popular product category by number of products sold
   ------------------------------------------------------------ */
SELECT TOP 1
       cat.category_id,
       cat.category_name,
       SUM(oi.quantity) AS units_sold
FROM categories AS cat
JOIN products AS p     ON p.category_id = cat.category_id
JOIN order_items AS oi ON oi.product_id = p.product_id
GROUP BY cat.category_id, cat.category_name
ORDER BY units_sold DESC;


/* ------------------------------------------------------------
   Q6. All completed orders with customer details and total amount
   ------------------------------------------------------------ */
SELECT o.order_id,
       o.order_date,
       c.customer_id,
       c.first_name,
       c.last_name,
       c.email,
       c.city,
       c.state,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS order_total
FROM orders AS o
JOIN customers AS c   ON c.customer_id = o.customer_id
JOIN order_items AS oi ON oi.order_id = o.order_id
WHERE o.order_status = 4
GROUP BY o.order_id, o.order_date, c.customer_id, c.first_name,
         c.last_name, c.email, c.city, c.state
ORDER BY o.order_date;


/* ------------------------------------------------------------
   Q7. All staff members with the store they work for
   ------------------------------------------------------------ */
SELECT st.staff_id,
       st.first_name,
       st.last_name,
       st.email,
       st.active,
       s.store_id,
       s.store_name,
       s.city
FROM staffs AS st
LEFT JOIN stores AS s ON s.store_id = st.store_id
ORDER BY s.store_name, st.first_name;


/* ------------------------------------------------------------
   Q8. Average list price of products for each brand
   ------------------------------------------------------------ */
SELECT b.brand_id,
       b.brand_name,
       AVG(p.list_price) AS average_list_price
FROM brands AS b
JOIN products AS p ON p.brand_id = b.brand_id
GROUP BY b.brand_id, b.brand_name
ORDER BY average_list_price DESC;


/* ------------------------------------------------------------
   Q9. Top 3 customers by total amount spent
   ------------------------------------------------------------ */
SELECT TOP 3
       c.customer_id,
       c.first_name,
       c.last_name,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS total_spent
FROM customers AS c
JOIN orders AS o      ON o.customer_id = c.customer_id
JOIN order_items AS oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_spent DESC;


/* ------------------------------------------------------------
   Q10. Count of orders for each order status
   ------------------------------------------------------------ */
SELECT o.order_status,
       CASE o.order_status
            WHEN 1 THEN 'Pending'
            WHEN 2 THEN 'Processing'
            WHEN 3 THEN 'Rejected'
            WHEN 4 THEN 'Completed'
       END AS status_name,
       COUNT(*) AS order_count
FROM orders AS o
GROUP BY o.order_status
ORDER BY o.order_status;


/* ------------------------------------------------------------
   Q11. Customers who have placed more than 2 orders
   ------------------------------------------------------------ */
SELECT c.customer_id,
       c.first_name,
       c.last_name,
       COUNT(o.order_id) AS total_orders
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(o.order_id) > 2
ORDER BY total_orders DESC;


/* ------------------------------------------------------------
   Q12. Total number of products sold by each store
   ------------------------------------------------------------ */
SELECT s.store_id,
       s.store_name,
       SUM(oi.quantity) AS units_sold
FROM stores AS s
JOIN orders AS o      ON o.store_id = s.store_id
JOIN order_items AS oi ON oi.order_id = o.order_id
GROUP BY s.store_id, s.store_name
ORDER BY units_sold DESC;


/* ------------------------------------------------------------
   Q13. Top 5 best-selling products
   ------------------------------------------------------------ */
SELECT TOP 5
       p.product_id,
       p.product_name,
       SUM(oi.quantity) AS units_sold
FROM products AS p
JOIN order_items AS oi ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY units_sold DESC;


/* ------------------------------------------------------------
   Q14. All orders with the total discount applied to each order
   Gross is before discount, net is what the customer pays.
   ------------------------------------------------------------ */
SELECT o.order_id,
       SUM(oi.quantity * oi.list_price * oi.discount)              AS total_discount,
       SUM(oi.quantity * oi.list_price)                            AS gross_amount,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount))        AS net_amount
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.order_id
GROUP BY o.order_id
ORDER BY total_discount DESC;


/* ------------------------------------------------------------
   Q15. Products that have never been sold
   ------------------------------------------------------------ */
SELECT p.product_id,
       p.product_name
FROM products AS p
LEFT JOIN order_items AS oi ON oi.product_id = p.product_id
WHERE oi.product_id IS NULL
ORDER BY p.product_name;


/* ------------------------------------------------------------
   Q16. Function: total sales for a given product ID
   ------------------------------------------------------------ */
CREATE OR ALTER FUNCTION dbo.fn_ProductTotalSales (@ProductID INT)
RETURNS DECIMAL(18, 2)
AS
BEGIN
    DECLARE @total DECIMAL(18, 2);

    SELECT @total = SUM(oi.quantity * oi.list_price * (1 - oi.discount))
    FROM order_items AS oi
    WHERE oi.product_id = @ProductID;

    RETURN ISNULL(@total, 0);
END;
GO

-- Example
-- SELECT dbo.fn_ProductTotalSales(20) AS total_sales;


/* ------------------------------------------------------------
   Q17. Procedure: update the stock quantity of a product in a store
   Inserts a new stock row when the product is not stocked there yet.
   ------------------------------------------------------------ */
CREATE OR ALTER PROCEDURE dbo.usp_UpdateStock
    @ProductID INT,
    @StoreID   INT,
    @Quantity  INT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM stocks WHERE product_id = @ProductID AND store_id = @StoreID)
    BEGIN
        UPDATE stocks
        SET quantity = @Quantity
        WHERE product_id = @ProductID AND store_id = @StoreID;
    END
    ELSE
    BEGIN
        INSERT INTO stocks (store_id, product_id, quantity)
        VALUES (@StoreID, @ProductID, @Quantity);
    END
END;
GO

-- Example
-- EXEC dbo.usp_UpdateStock @ProductID = 20, @StoreID = 1, @Quantity = 30;


/* ------------------------------------------------------------
   Q18. Procedure: all orders for a customer, with details and total
   ------------------------------------------------------------ */
CREATE OR ALTER PROCEDURE dbo.usp_CustomerOrders
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT o.order_id,
           o.order_date,
           o.order_status,
           p.product_name,
           oi.quantity,
           oi.list_price,
           oi.discount,
           oi.quantity * oi.list_price * (1 - oi.discount) AS line_total,
           SUM(oi.quantity * oi.list_price * (1 - oi.discount))
               OVER (PARTITION BY o.order_id) AS order_total
    FROM orders AS o
    JOIN order_items AS oi ON oi.order_id = o.order_id
    JOIN products AS p     ON p.product_id = oi.product_id
    WHERE o.customer_id = @CustomerID
    ORDER BY o.order_date, o.order_id;
END;
GO

-- Example
-- EXEC dbo.usp_CustomerOrders @CustomerID = 259;


/* ------------------------------------------------------------
   Q19. Total sales per product with a cumulative total,
        ordered by total sales descending
   ------------------------------------------------------------ */
WITH product_sales AS
(
    SELECT p.product_id,
           p.product_name,
           SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS total_sales
    FROM products AS p
    JOIN order_items AS oi ON oi.product_id = p.product_id
    GROUP BY p.product_id, p.product_name
)
SELECT product_id,
       product_name,
       total_sales,
       SUM(total_sales) OVER (ORDER BY total_sales DESC
                              ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_sales
FROM product_sales
ORDER BY total_sales DESC;


/* ------------------------------------------------------------
   Q20. Running total of orders placed by each customer,
        ordered by order date
   ------------------------------------------------------------ */
SELECT c.customer_id,
       c.first_name,
       c.last_name,
       o.order_id,
       o.order_date,
       COUNT(*) OVER (PARTITION BY o.customer_id
                      ORDER BY o.order_date, o.order_id
                      ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_orders
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
ORDER BY c.customer_id, o.order_date;


/* ------------------------------------------------------------
   Q21. Rolling 7-day sales total for each product
   Done with a date-range self join so the window is 7 calendar
   days, not 7 rows. A ROWS-based window would drift whenever a
   product had no sales on a given day.
   ------------------------------------------------------------ */
WITH daily AS
(
    SELECT oi.product_id,
           o.order_date,
           SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS daily_sales
    FROM order_items AS oi
    JOIN orders AS o ON o.order_id = oi.order_id
    GROUP BY oi.product_id, o.order_date
)
SELECT d1.product_id,
       p.product_name,
       d1.order_date,
       d1.daily_sales,
       SUM(d2.daily_sales) AS rolling_7_day_sales
FROM daily AS d1
JOIN daily AS d2
     ON d2.product_id = d1.product_id
    AND d2.order_date BETWEEN DATEADD(DAY, -6, d1.order_date) AND d1.order_date
JOIN products AS p ON p.product_id = d1.product_id
GROUP BY d1.product_id, p.product_name, d1.order_date, d1.daily_sales
ORDER BY d1.product_id, d1.order_date;


/* ------------------------------------------------------------
   Q22. Year-to-date sales for each product
   Cumulative within the calendar year of each order date.
   ------------------------------------------------------------ */
WITH daily AS
(
    SELECT oi.product_id,
           o.order_date,
           SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS daily_sales
    FROM order_items AS oi
    JOIN orders AS o ON o.order_id = oi.order_id
    GROUP BY oi.product_id, o.order_date
)
SELECT d1.product_id,
       p.product_name,
       d1.order_date,
       d1.daily_sales,
       SUM(d2.daily_sales) AS ytd_sales
FROM daily AS d1
JOIN daily AS d2
     ON d2.product_id = d1.product_id
    AND YEAR(d2.order_date) = YEAR(d1.order_date)
    AND d2.order_date <= d1.order_date
JOIN products AS p ON p.product_id = d1.product_id
GROUP BY d1.product_id, p.product_name, d1.order_date, d1.daily_sales
ORDER BY d1.product_id, d1.order_date;
