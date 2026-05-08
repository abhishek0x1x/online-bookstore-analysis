 -- LINK: https://www.kaggle.com/datasets/komal1111/online-bookstore-analysis

-- Create Database
CREATE DATABASE OnlineBookstore;

-- Create Tables
DROP TABLE IF EXISTS Books;
CREATE TABLE Books (
    Book_ID SERIAL PRIMARY KEY,
    Title VARCHAR(100),
    Author VARCHAR(100),
    Genre VARCHAR(50),
    Published_Year INT,
    Price NUMERIC(10, 2),
    Stock INT
);

DROP TABLE IF EXISTS customers;
CREATE TABLE Customers (
    Customer_ID SERIAL PRIMARY KEY,
    Name VARCHAR(100),
    Email VARCHAR(100),
    Phone VARCHAR(15),
    City VARCHAR(50),
    Country VARCHAR(150)
);

DROP TABLE IF EXISTS orders;
CREATE TABLE Orders (
    Order_ID SERIAL PRIMARY KEY,
    Customer_ID INT REFERENCES Customers(Customer_ID),
    Book_ID INT REFERENCES Books(Book_ID),
    Order_Date DATE,
    Quantity INT,
    Total_Amount NUMERIC(10, 2)
);

SELECT * FROM Books;
SELECT * FROM Customers;
SELECT * FROM Orders;

-- Import Data into Books Table
COPY Books(Book_ID, Title, Author, Genre, Published_Year, Price, Stock) 
FROM 'D:\Course Updates\30 Day Series\SQL\CSV\Books.csv' 
CSV HEADER;

-- Import Data into Customers Table
COPY Customers(Customer_ID, Name, Email, Phone, City, Country) 
FROM 'D:\Course Updates\30 Day Series\SQL\CSV\Customers.csv' 
CSV HEADER;

-- Import Data into Orders Table
COPY Orders(Order_ID, Customer_ID, Book_ID, Order_Date, Quantity, Total_Amount) 
FROM 'D:\Course Updates\30 Day Series\SQL\CSV\Orders.csv' 
CSV HEADER;

-- =========================================================================================
							--- BASIC QUERIES
-- =========================================================================================

-- 1. What is the average price of books avilable?
SELECT ROUND(AVG(price),2) as avg_price 
FROM books;

-- 2. What is the total available stocks?
SELECT SUM(stock) as total_books
FROM books;

-- 3. How many unique books are there?
SELECT COUNT(book_id) AS total_unique_books
FROM books;
				--List of those books
				SELECT title
				FROM books;

-- 4. How many authors are there?
SELECT COUNT(DISTINCT author) as total_authors
FROM books;
				-- List of those Authors
				SELECT DISTINCT author
				FROM books;

-- 5. How many genre are available?
SELECT COUNT(DISTINCT genre) as total_genre
FROM books;
				--List of those genre
				SELECT DISTINCT genre
				FROM books;

-- 6. What time range of books available?
SELECT MIN(published_year) as earliest_book_published , 
	   MAX(published_year) as newest_book_published,
	   (MAX(published_year) - MIN(published_year)) AS total_years
FROM books;

--7. How many unique customers are there?
SELECT COUNT( customer_id)
FROM customers;
				-- Names of those customers
				SELECT customer_id,name
				FROM customers;
				
-- 8. Find the number of countries our customers come from
SELECT COUNT(DISTINCT country)
FROM customers;
				--List of Countries
				SELECT DISTINCT country
				FROM customers;
				
-- 9. Find the total quantity of books ordered?
SELECT SUM(quantity) as total_quantity
FROM orders;

-- 10. What is the total revenue and average order amount ?
SELECT SUM(total_amount) as total_revenue,
	   ROUND(AVG(total_amount)) as avg_o_amount
FROM orders;


-- 11. How many customers ordered the book?
SELECT COUNT(DISTINCT customer_id) as total_customers
FROM orders;
-- Insight: 307 customers are ordering the book,rest aren't
-- Business Impact: Company isn't generating revenue from other registered customers
-- Recommendation: First Offer discounts to registered customers first


-- 12. How many unique books are getiing ordered
SELECT COUNT(DISTINCT book_id) as total_books
FROM orders;
-- Insight: 317 books have been ordered multiple times, showing high customer demand.
-- Business Impact: High-demand books contribute more to overall sales and revenue.
-- Recommendation: Keep sufficient stock of frequently ordered books to avoid stock shortages.


-- 13. When was the first book ordered and when was the last order placed?
SELECT MIN(order_date) AS first_order,
	   MAX(order_date) AS last_order
FROM orders;


-- ==========================================================================================
							-- INTERMEDIATE QUERIES
-- ==========================================================================================

-- 14. Retrieve all books in the "Fiction" genre:
SELECT book_id,title,genre
FROM books
WHERE genre = 'Fiction';


-- 15. Find books published after the year 1950:
SELECT book_id,title,published_year
FROM books
WHERE published_year > 1950
ORDER BY published_year DESC;

-- 16. List all customers from the Canada:
SELECT *
FROM customers
WHERE country='Canada';


-- 17. Show orders placed in November 2023:
SELECT *
FROM orders
WHERE EXTRACT (MONTH FROM order_date) = 11 AND
	  EXTRACT(YEAR FROM order_date) = 2023;
--OR
SELECT *
FROM orders
WHERE DATE_TRUNC('month', order_date) = '2023-11-01';


-- 18. Find the details of the most expensive book:
SELECT *
FROM books
ORDER BY price DESC LIMIT 1;


-- 19. Show all customers who ordered more than 1 quantity of a book:
SELECT c.customer_id,c.name,c.phone,c.city,c.country
FROM orders o
INNER JOIN customers c
ON o.customer_id = c.customer_id
WHERE o.quantity > 1;
-- Insight: Many customers purchase multiple quantities of the same book in a single order.
-- Business Impact: Bulk purchases can increase total sales revenue and indicate strong demand for certain books.
-- Recommendation: Ensure adequate stock availability for books that are frequently purchased in higher quantities. 
				-- Also encourage them to purchase more quantity by giving some discounts on each quantity added..


-- 20. Retrieve all orders where the total amount exceeds $20:
SELECT *
FROM orders
WHERE total_amount > 20;


-- 21. Find the book with the lowest stock:
SELECT *
FROM books
ORDER BY stock;


-- 22. Show the top 3 most expensive books of 'Fantasy' Genre :
SELECT genre, title, price
FROM books
WHERE genre = 'Fantasy'
ORDER BY price DESC
LIMIT 3;


-- =============================================================================================
							-- Advanced Queries
-- =============================================================================================
-- 23. Retrieve the total number of books sold for each genre:
SELECT b.genre, SUM(o.quantity) as total_books
FROM books b
LEFT JOIN orders o
ON b.book_id = o.book_id
GROUP BY b.genre
ORDER BY total_books DESC;
-- Insight: These genres have the highest sales volume. : Mystery, SF, Fantasy ,Romance
-- Business Impact: Mystery, SF, Fantasy ,Romance are top 4 genre from revenue pov
-- Recommendation: Company should focus on marketing this 4 genre and stock more books from these genre


-- 24. List customers who have placed at least 2 orders:
SELECT c.customer_id,c.name,
	   COUNT(o.order_id) as total_orders
FROM orders o
LEFT JOIN customers c
ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.name
HAVING COUNT(o.order_id) >= 2;
-- Insight: Only 139 customers placed more than 2 orders
-- Business Impact: Revenue comes only from few registered customers
-- Recommendation: Provide multiple offers or free delivery for first 3 orders type incentives


-- 25. Find the most frequently ordered book:
SELECT o.book_id, b.title, COUNT(o.book_id) as total_orders
FROM orders o
LEFT JOIN books b
ON b.book_id = o.book_id
GROUP BY o.book_id, b.title
ORDER BY total_orders desc;


-- 26. Retrieve the total quantity of books sold by each author:
SELECT b.author, SUM(o.quantity) as total_books_sold
FROM orders o
LEFT JOIN books b
ON o.book_id = b.book_id
GROUP BY b.author
ORDER by total_books_sold DESC;
-- Insight: There are 15 Authors whose 20 or more than 20 books have been sold
-- Business Impact: High revenue from 15 authors
-- Recommendation: Promote those author's books actively


-- 27. List the cities where customers who spent over $30 are located:
SELECT c.city, 
	   SUM(o.total_amount) as total_amount_sum
FROM orders o
LEFT JOIN customers c
ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.city
HAVING SUM(o.total_amount) > 30
ORDER BY total_amount_sum DESC;



-- 28. Find the customer who spent the most on orders:
SELECT c.customer_id,c.name, SUM(o.total_amount) as total_amount
FROM customers c
RIGHT JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id,c.name
ORDER by total_amount DESC
limit 1;



-- 29. Calculate the stock remaining after fulfilling all orders:
SELECT b.book_id, b.title,b.stock,
	   COALESCE(SUM(o.quantity),0) as ordered_quantity,
	  (b.stock - COALESCE(SUM(o.quantity),0)) as stock_left
FROM books b
LEFT JOIN orders o
ON b.book_id = o.book_id
GROUP BY b.book_id, b.title,b.stock;
-- Insight: I can see stock_left as negative which means ordered occured but there was no stock
-- Business Impact: Delayed delivery 
-- Recommendation: This is a serious problem. Ideally it should show 'Out of stock' but still it's getting ordered
				 -- Ther's a serious problem in backend coding. Fix this first.

