drop table if exists Bookstore;

create table BookStore(
Book_id SERIAL PRIMARY KEY,
Title Text NOT NULL,
Book_category VARCHAR(20),
Star_rating VARCHAR(10),
price NUMERIC(10,2) NOT NULL,
Stock TEXT,
quantity INTEGER NOT NULL	
);

--data exploration
SELECT COUNT(*) FROM BookStore;

--sample data
SELECT * FROM BookStore
LIMIT 5;

--finding no.of categories 
SELECT COUNT(DISTINCT(book_category)) FROM BookStore;

--Finding most expensive and least expensive book
(
  SELECT 'most expensive' AS book_type, title, price FROM BookStore
  ORDER BY price DESC
  LIMIT 1
)
UNION ALL
(
 SELECT 'least expensive' AS book_type, title, price FROM BookStore
 ORDER BY price ASC
 LIMIT 1
);

--Calculating average price using groupby clause
SELECT book_category, ROUND(AVG(price), 2) FROM BookStore
GROUP BY book_category;

--calculating average without groupby clause
SELECT ROUND(AVG(price), 2) AS avg_price FROM BookStore;

--1.5 List books with very low stock (quantity ≤ 3), cheapest first.
SELECT title, quantity FROM BookStore WHERE quantity <=3
ORDER BY quantity ASC;

--Show the 5 most expensive books overall.
SELECT title, price FROM BookStore
ORDER BY price DESC
LIMIT 5;

--How many books fall into each star rating?
SELECT star_rating, COUNT(*) AS books
FROM BookStore
GROUP BY star_rating
ORDER BY books;

--List all books priced between ₹20 and ₹30 (inclusive).
SELECT title, price
FROM BookStore
WHERE price BETWEEN 20 AND 30
ORDER BY price;

-- Show every book with its category name, ordered by category then by price.
SELECT b.title, b.price, c.book_category FROM BookStore b
JOIN category c ON b.book_category = c.book_category
ORDER BY c.book_category, b.price;

--Find any duplicate book titles in the dataset.
SELECT title, COUNT(*) AS OCCURANCES
FROM BookStore 
GROUP BY title
HAVING COUNT(*) > 1;

--Which categories have more than 50 books
--1
SELECT book_category, COUNT(*) AS books
FROM BookStore
GROUP BY book_category
HAVING COUNT(*) > 50
ORDER BY books DESC;
--2
SELECT c.book_category, COUNT(*) AS books
FROM BookStore b
JOIN category c ON b.book_category = c.book_category
GROUP BY c.book_category
HAVING COUNT(*) > 50
ORDER BY books DESC;

--What is the total inventory value (price × quantity) per category?
SELECT c.book_category, SUM(b.price * b.quantity) AS total_inventory FROM BookStore b
JOIN category c ON b.book_category = c.book_category
GROUP BY c.book_category
ORDER BY total_inventory;

--Classify every book into a price tier (Budget < ₹20, Mid ₹20–40, Premium > ₹40) and count books in each tier.
SELECT 
  CASE 
    WHEN price < 20 THEN 'BUDGET'
	WHEN price BETWEEN 20 AND 40 THEN 'MID'
	WHEN price >40 THEN 'PREMIUM'
	END AS TIERS, COUNT(*) AS NUM_BOOKS, ROUND(AVG(price),2) AS AVG_PRICE
FROM BookStore
GROUP BY TIERS
ORDER BY NUM_BOOKS;

--Which categories have an average price above the overall average price of all books?
SELECT ROUND(AVG(b.price), 2) AS avg_category_price, c.book_category FROM BookStore b
JOIN category c ON b.book_category = c.book_category
GROUP BY c.book_category
HAVING AVG(b.price) > (SELECT AVG(price) FROM BookStore)
ORDER BY avg_category_price DESC;

--What percentage of all books does each category represent?
SELECT c.book_category, COUNT(*) AS num_books, ROUND(100.0 * COUNT(*)/ (SELECT COUNT(*) FROM BookStore), 2) AS PCT
FROM BookStore b
JOIN category c ON b.book_category = c.book_category
GROUP BY c.book_category
ORDER BY PCT DESC;

--For each category, show the minimum and maximum price
SELECT c.book_category, MAX(b.price) AS MAX_PRICE, MIN(b.price) AS MIN_PRICE, MAX(b.price) - MIN(b.price) AS price_range
FROM BookStore b
JOIN category c ON b.book_category = c.book_category
GROUP BY c.book_category
ORDER BY price_range DESC;

--2.9 How many books are out of stock vs in stock? (sanity-check question)
SELECT stock, COUNT(*) As stock_
FROM BookStore
GROUP BY stock;

--Find the total number of books and total inventory value, broken down by star rating.
SELECT star_rating, COUNT(*) AS total_books, SUM(price * quantity) AS inventory_value
FROM BookStore
GROUP BY star_rating
ORDER BY inventory_value DESC;

--Find the most expensive book in each category
SELECT b.title, c.book_category, b.price
FROM BookStore b
JOIN category c ON b.book_category = c.book_category
WHERE b.price = (
    SELECT MAX(b2.price)
    FROM BookStore b2
    WHERE b2.book_category = b.book_category
)
ORDER BY c.book_category;

--Find all books priced above the average price of their own category.
SELECT b.title, c.book_category, b.price 
FROM BookStore b
JOIN category c ON b.book_category = c.book_category
WHERE b.price > (SELECT AVG(b2.price) FROM Bookstore b2 WHERE b.book_category = c.book_category)
ORDER BY c.book_category, b.price DESC;

--What is the second most expensive book overall?
SELECT title, price FROM BookStore
WHERE price < (SELECT MAX(price) FROM BookStore)
limit 1;

-- Method 2: subquery (handles ties differently — returns ALL books
-- tied for 2nd-highest distinct price)
SELECT title, price 
FROM BookStore
WHERE price = (SELECT MAX(price) FROM BookStore WHERE price < (SELECT MAX(price) FROM BookStore));

--Find the cheapest book in each category using a subquery (alternative to 3.1).
SELECT c.book_category, b.title, b.price FROM BookStore b
JOIN category c ON b.book_category = c.book_category 
WHERE NOT EXISTS (SELECT 1 FROM BookStore b2 WHERE b2.book_category = b.book_category AND b2.price< b.price)
ORDER BY c.book_category desc;

-- Rank every book by price within its own category.
SELECT c.book_category, b.price, b.title, 
RANK() OVER (PARTITION BY c.book_category ORDER BY b.price DESC) AS price_rank
FROM BookStore b
JOIN category c ON b.book_category = c.book_category
ORDER BY c.book_category, price_rank DESC ;

SELECT b.title,
       c.category_name,
       b.price,
       RANK() OVER (PARTITION BY c.category_name ORDER BY b.price DESC) AS price_rank
FROM books b
JOIN categories c ON b.category_id = c.category_id
ORDER BY c.category_name, price_rank;



