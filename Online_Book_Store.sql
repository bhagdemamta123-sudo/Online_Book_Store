CREATE DATABASE OnlineBookStore;
DROP TABLE IF EXISTS Books;
-- create Tables
CREATE TABLE Books(
	Book_ID SERIAL PRIMARY KEY,
	Title VARCHAR(100),
	Author VARCHAR(100),
	Genre VARCHAR(50),
	PUblished_Year INT,
	Price NUMERIC(10,2),
	Stock INT
);
SELECT * FROM Books;
DROP TABLE IF EXISTS customers;
CREATE TABLE Customers(
	Customer_ID SERIAL PRIMARY KEY,
	Name VARCHAR(100),
	Email VARCHAR(100),
	Phone VARCHAR(15),
	City VARCHAR(50),
	Country VARCHAR(150)
);
DROP TABLE IF EXISTS orders;
CREATE TABLE orders(
	order_ID SERIAL PRIMARY KEY,
	Customer_ID INT REFERENCES Customers(Customer_ID),
	Book_ID INT REFERENCES Books(Book_ID),
	Order_Date DATE,
	Quantity INT,
	Total_Amount NUMERIC(10,2)
);
SELECT * FROM Books;
SELECT * FROM customers;
SELECT * FROM orders;


--Import Data into Books Table 
COPY Books(Book_ID, Title, Author, Genre, Published_Year, Price, Stock)
FROM 'D:\SQL\30 Day - SQL Practice Files\Books.csv'
CSV HEADER;

--Import Data into Customers Table 
COPY Customers(Customer_ID, Name, Email,Phone, City, Country)
FROM 'D:\SQL\30 Day - SQL Practice Files\Customers.csv'
CSV HEADER;

--Import Data into Orders Table 
COPY orders(order_ID, Customer_ID, Book_ID, Order_Date, Quantity, Total_Amount)
FROM 'D:\SQL\30 Day - SQL Practice Files\Orders.csv'
CSV HEADER;


--Retrive all books in the "Fiction" genre:
SELECT * FROM Books WHERE genre='Fiction';

--Find books published after the year 1950:
SELECT * FROM Books WHERE published_year>1950;

--List all customers from the Canada:
SELECT * FROM Customers WHERE country='Canada';

--Show orders places in November 2023:
SELECT * FROM orders WHERE order_date BETWEEN '2023-11-01' AND '2023-11-30';

--Retrieve the total stock of books available:
SELECT SUM(stock) AS totalstock
FROM Books;

--Find the details of the most expensive book:
SELECT * FROM Books ORDER BY Price DESC LIMIT 1;

--Show all customers who ordered more than 1 quantity of a book:
SELECT * FROM orders WHERE quantity>1;

--Retrive all orders where the total amount exceeds $20:
SELECT * FROM orders WHERE total_amount>20;  

--List all genres available in the Book table:
SELECT DISTINCT genre FROM Books;

--Find the book with the lowest stock:
SELECT * FROM Books ORDER BY stock LIMIT 1;

--Calculate the total revenue generated from all orders:
SELECT SUM(total_amount) AS Revenue FROM orders;

--Advance Queries
--Retrive the total number of books sold for each genre:
SELECT b.genre,SUM(o.quantity) AS Total_Book_Sold
FROM orders o
JOIN Books b ON o.book_id=b.book_id
GROUP BY b.genre;

--Find the average price of the books in the "Fantasy" genre:
SELECT AVG(price) AS AVG_price
FROM Books
WHERE Genre='Fantasy';

--List customers who have placed at least 2 orders:
SELECT customer_id, COUNT(order_id)
AS ORDER_COUNT FROM orders
GROUP BY customer_id
HAVING COUNT(order_id)>=2;

--List customers name who have placed at least 2 orders:
SELECT o.customer_id, c.name, COUNT(o.order_id)
AS ORDER_COUNT FROM orders o
JOIN customers c ON o.customer_id= c.customer_id
GROUP BY o.customer_id, c.name
HAVING COUNT(order_id)>=2;

--Find the most frequently odered book:
SELECT o.Book_id, b.title, COUNT(o.order_id) AS ORDER_COUNT
FROM orders o
JOIN Books b ON o.book_id=b.book_id
GROUP BY o.book_id, b.title
ORDER BY ORDER_COUNT DESC LIMIT 4;

--Show the top 3 most expensive books of 'Fantasy' Genre:
SELECT * FROM Books 
WHERE genre='Fantasy'
ORDER BY price DESC LIMIT 3;

--Retrive the total quantity of books sold by each author:
SELECT b.author, SUM(o.quantity) AS Total_books_sold
FROM orders o
JOIN books b ON o.book_id=b.book_id
GROUP BY b.author;

--List the cities where customers who spent over $30 are located:
SELECT DISTINCT c.city, total_amount
FROM orders o
JOIN customers c ON o.customer_id=c.customer_id
WHERE o.total_amount>30;

--Find the customer who spent the most on orders:
SELECT c.customer_id, c.name, SUM(o.total_amount) AS Spent_Amount
FROM orders o
JOIN customers c ON o.customer_id=c.customer_id
GROUP BY c.customer_id,c.name
ORDER BY Spent_Amount DESC LIMIT 1;

--Calculate the stock remaining after fulfilling all orders:
SELECT b.book_id, b.title, b.stock, COALESCE(SUM(o.quantity),0) AS Order_quantity,
	b.stock - COALESCE(SUM(o.quantity),0) AS Remaining_Quantity
FROM books b
LEFT JOIN orders o ON b.book_id=o.book_id
GROUP BY b.book_id ORDER BY b.book_id;
