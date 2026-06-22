-- ===============================
-- Тема 7. Вкладені запити. Повторне використання коду
-- База даних: publishing
-- ===============================
USE publishing;

-- Задача 1. NOT EXISTS — автори без продажів
SELECT a.AuthorID, a.Name
FROM authors a
WHERE NOT EXISTS (
    SELECT 1
    FROM authorbook ab
    JOIN orderitem oi ON oi.BookID = ab.BookID
    WHERE ab.AuthorID = a.AuthorID
);

-- Задача 2. Книги з доходом вище середнього (subquery у HAVING)
SELECT b.Title, SUM(oi.Quantity * oi.UnitPrice) AS Revenue
FROM orderitem oi
JOIN books b ON b.BookID = oi.BookID
GROUP BY b.Title
HAVING Revenue > (
    SELECT AVG(sub.rev)
    FROM (
        SELECT SUM(Quantity * UnitPrice) AS rev
        FROM orderitem
        GROUP BY BookID
    ) sub
)
ORDER BY Revenue DESC;

-- Задача 3. CTE: топ-продажі по жанрах
WITH sales AS (
    SELECT b.Genre,
           SUM(oi.Quantity * oi.UnitPrice) AS Revenue
    FROM orderitem oi
    JOIN books b ON b.BookID = oi.BookID
    GROUP BY b.Genre
)
SELECT Genre, Revenue
FROM sales
ORDER BY Revenue DESC;

-- Задача 4. VIEW для повторного використання
CREATE OR REPLACE VIEW v_book_revenue AS
SELECT b.BookID, b.Title, b.Genre,
       SUM(oi.Quantity * oi.UnitPrice) AS Revenue
FROM orderitem oi
JOIN books b ON b.BookID = oi.BookID
GROUP BY b.BookID, b.Title, b.Genre;

-- Використання VIEW
SELECT * FROM v_book_revenue ORDER BY Revenue DESC;
