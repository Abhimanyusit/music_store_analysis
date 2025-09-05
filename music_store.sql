-- 1. Who is the senior most employee based on job title?
SELECT first_name, last_name, title, hire_date
FROM employee
ORDER BY hire_date ASC
LIMIT 1;

-- 2. Which countries have the most Invoices?
select billing_country, count(*) as total_invoices from invoice group by billing_country order by total_invoices desc limit 1;

-- 3. What are top 3 values of total invoice?
select total from invoice order by total desc limit 3;

-- 4. Which city has the best customers? We would like to throw a promotional Music
-- Festival in the city we made the most money. Write a query that returns one city that
-- has the highest sum of invoice totals. Return both the city name & sum of all invoice
-- totals
SELECT billing_city, SUM(total) AS total_revenue
FROM invoice
GROUP BY billing_city
ORDER BY total_revenue DESC
LIMIT 1;

-- 5. Who is the best customer? The customer who has spent the most money will be
-- declared the best customer. Write a query that returns the person who has spent the
-- most money
SELECT c.customer_id,
       c.first_name,
       c.last_name,
       SUM(i.total) AS total_spent
FROM customer c
JOIN invoice i 
  ON c.customer_id = i.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY total_spent DESC
LIMIT 1;

-- 6. Write query to return the email, first name, last name, & Genre of all Rock Music
-- listeners. Return your list ordered alphabetically by email starting with A
SELECT DISTINCT c.email,
       c.first_name,
       c.last_name,
       g.name AS Genre
FROM customer c
JOIN invoice i 
  ON c.customer_id = i.customer_id
JOIN invoice_line il 
  ON i.invoice_id = il.invoice_id
JOIN track t 
  ON il.track_id = t.track_id
JOIN genre g 
  ON t.genre_id = g.genre_id
WHERE g.name = 'Rock'
ORDER BY c.email ASC;

-- 7. Let's invite the artists who have written the most rock music in our dataset. Write a
-- query that returns the Artist name and total track count of the top 10 rock bands

select a.artist_id, a.name, count(a.artist_id) as total_track_count from artist a join album al on a.artist_id = al.artist_id 
join track t on al.album_id = t.album_id join genre g on t.genre_id = g.genre_id where g.name like 'Rock' group by a.artist_id order by total_track_count desc limit 10;

-- 8. Return all the track names that have a song length longer than the average song length.
-- Return the Name and Milliseconds for each track. Order by the song length with the
-- longest songs listed first
SELECT Name, Milliseconds
FROM track
WHERE Milliseconds > (
    SELECT AVG(Milliseconds) 
    FROM track
)
ORDER BY Milliseconds DESC;

-- 9. Find how much amount spent by each customer on artists? Write a query to return
-- customer name, artist name and total spent
SELECT c.first_name || ' ' || c.last_name AS CustomerName,
       ar.name AS ArtistName,
       SUM(il.unit_price * il.quantity) AS TotalSpent
FROM customer c
JOIN invoice i 
  ON c.customer_id = i.customer_id
JOIN invoice_line il 
  ON i.invoice_id = il.invoice_id
JOIN track t 
  ON il.track_id = t.track_id
JOIN album al 
  ON t.album_id = al.album_id
JOIN artist ar 
  ON al.artist_id = ar.artist_id
GROUP BY c.customer_id, CustomerName, ar.artist_id, ArtistName
ORDER BY TotalSpent DESC;

-- 10. We want to find out the most popular music Genre for each country. We determine the
-- most popular genre as the genre with the highest amount of purchases. Write a query
-- that returns each country along with the top Genre. For countries where the maximum
-- number of purchases is shared return all Genres

WITH GenrePurchases AS (
    SELECT c.country,
           g.name AS GenreName,
           COUNT(il.quantity) AS Purchases
    FROM customer c
    JOIN invoice i 
      ON c.customer_id = i.customer_id
    JOIN invoice_line il 
      ON i.invoice_id = il.invoice_id
    JOIN track t 
      ON il.track_id = t.track_id
    JOIN genre g 
      ON t.genre_id = g.genre_id
    GROUP BY c.country, g.genre_id, g.name
),
RankedGenres AS (
    SELECT country,
           GenreName,
           Purchases,
           RANK() OVER (PARTITION BY Country ORDER BY Purchases DESC) AS rnk
    FROM GenrePurchases
)
SELECT Country, GenreName, Purchases
FROM RankedGenres
WHERE rnk = 1
ORDER BY Country;

-- 11. Write a query that determines the customer that has spent the most on music for each
-- country. Write a query that returns the country along with the top customer and how
-- much they spent. For countries where the top amount spent is shared, provide all
-- customers who spent this amount
WITH CustomerSpend AS (
    SELECT c.customer_id,
           c.first_name || ' ' || c.last_name AS CustomerName,
           c.country,
           SUM(i.total) AS TotalSpent
    FROM customer c
    JOIN invoice i 
      ON c.customer_id = i.customer_id
    GROUP BY c.customer_id, CustomerName, c.country
),
RankedSpend AS (
    SELECT country,
           CustomerName,
           TotalSpent,
           RANK() OVER (PARTITION BY Country ORDER BY TotalSpent DESC) AS rnk
    FROM CustomerSpend
)
SELECT country, CustomerName, TotalSpent
FROM RankedSpend
WHERE rnk = 1
ORDER BY country, CustomerName;
