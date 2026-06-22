-- ===============================
-- Тема 8. Додаткові вбудовані SQL функції
-- База даних: publishing
-- ===============================
USE publishing;

-- Задача 1. Агрегатні функції (COUNT, SUM, AVG, MIN, MAX)
SELECT COUNT(*) AS TotalBooks,
       MIN(PublishYear) AS OldestYear,
       MAX(PublishYear) AS NewestYear
FROM books;

SELECT SUM(oi.Quantity * oi.UnitPrice) AS TotalRevenue,
       AVG(oi.UnitPrice)               AS AvgPrice,
       MIN(oi.UnitPrice)               AS MinPrice,
       MAX(oi.UnitPrice)               AS MaxPrice
FROM orderitem oi;

-- Задача 2. Рядкові функції (CONCAT, UPPER, LOWER, LENGTH, SUBSTRING)
SELECT AuthorID,
       UPPER(Name)                        AS NameUpper,
       LOWER(Email)                       AS EmailLower,
       LENGTH(Email)                      AS EmailLen,
       CONCAT(Name, ' (', Country, ')')   AS FullInfo,
       SUBSTRING(Name, 1, 5)              AS ShortName
FROM authors;

-- Задача 3. Числові функції (ROUND, FLOOR, CEIL, ABS)
SELECT BookID, Title,
       ROUND(BookID * 1.5, 2)  AS Rounded,
       FLOOR(BookID * 1.5)     AS Floored,
       CEIL(BookID * 1.5)      AS Ceiled,
       ABS(BookID - 5)         AS Distance
FROM books
LIMIT 5;

-- Задача 4. Дата-функції (NOW, YEAR, MONTH, DATEDIFF, DATE_FORMAT)
SELECT OrderID, OrderDate,
       YEAR(OrderDate)                        AS Yr,
       MONTH(OrderDate)                       AS Mo,
       DATEDIFF(CURDATE(), OrderDate)         AS DaysAgo,
       DATE_FORMAT(OrderDate, '%d.%m.%Y')     AS Formatted
FROM orders;

-- Задача 5. Комбінація агрегатних функцій по клієнтах
SELECT o.ClientName,
       COUNT(oi.OrderItemID)              AS ItemsCount,
       SUM(oi.Quantity * oi.UnitPrice)    AS Total,
       AVG(oi.UnitPrice)                  AS AvgPrice,
       ROUND(SUM(oi.Quantity * oi.UnitPrice), 2) AS TotalRounded
FROM orders o
JOIN orderitem oi ON oi.OrderID = o.OrderID
GROUP BY o.ClientName
ORDER BY Total DESC;
