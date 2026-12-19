USE ECommerce_Optimization;
GO

-- How to see Logical Reads
-- Understand the execution plan
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

SELECT *
FROM Customers
WHERE City = 'Ahmedabad';

-- Check the existing indexes

EXEC sp_helpindex 'Customers';
EXEC sp_helpindex 'Orders';
EXEC sp_helpindex 'Products';
EXEC sp_helpindex 'OrderItems';

-- Check whether a City index already exists
SELECT
    name AS IndexName,
    type_desc AS IndexType
FROM sys.indexes
WHERE object_id = OBJECT_ID('dbo.Customers');
GO

-- If you don't see an index named IX_Customers_City, create it:
CREATE NONCLUSTERED INDEX IX_Customers_City
ON dbo.Customers(City);
GO

-- You Drop and Create again to see the difference in Execution Plan

DROP INDEX IX_Customers_City ON dbo.Customers

-- Now Run The Code 
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

SELECT City
FROM dbo.Customers
WHERE City = 'Ahmedabad';
GO


-- STEP 7 Covering Index Optimization.
SELECT CustomerID, City, CustomerName, Email
FROM dbo.Customers
WHERE City = 'Ahmedabad';

-- Create a covering index
CREATE NONCLUSTERED INDEX IX_Customers_City_Covering
ON dbo.Customers (City)
INCLUDE (CustomerName, Email);
GO

-- Test the query
-- Inspect the execution plan
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

SELECT CustomerID, City, CustomerName, Email
FROM dbo.Customers
WHERE City = 'Ahmedabad';

-- Step 8 Compare index performance
EXEC sp_helpindex 'dbo.Customers';
GO

-- Composite Index Optimization

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

SELECT CustomerID, CustomerName, City
FROM dbo.Customers
WHERE City = 'Ahmedabad'
AND CustomerName LIKE 'Customer_1%';
GO

SELECT COUNT(*) AS MatchingCustomers
FROM dbo.Customers
WHERE City = 'Ahmedabad'
AND CustomerName LIKE 'Customer_1%';
GO

-- Create the composite index
CREATE NONCLUSTERED INDEX IX_Customers_City_CustomerName
ON dbo.Customers (City, CustomerName)
INCLUDE (CustomerID);
GO

-- Record baseline performance
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

SELECT CustomerID, CustomerName, City
FROM dbo.Customers
WHERE City = 'Ahmedabad'
AND CustomerName LIKE 'Customer_1%';
GO

-- SARGable & non-SARGable
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

-- SARGable query
SELECT CustomerID, CustomerName, City
FROM dbo.Customers
WHERE City = 'Ahmedabad';
GO

-- non-SARGable
SELECT CustomerID, CustomerName, City
FROM dbo.Customers
WHERE UPPER(City) = 'AHMEDABAD';
GO

-- STEP 11 JOIN Performance Optimization
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

SELECT
    c.CustomerID,
    c.CustomerName,
    o.OrderID,
    o.OrderDate,
    o.Status
FROM dbo.Customers c
INNER JOIN dbo.Orders o
    ON c.CustomerID = o.CustomerID
WHERE c.City = 'Ahmedabad';
GO

-- STEP 12 Create a nonclustered index on Orders
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID
ON dbo.Orders(CustomerID);
GO

-- Test The Query
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

SELECT
    c.CustomerID,
    c.CustomerName,
    o.OrderID,
    o.OrderDate,
    o.Status
FROM dbo.Customers c
INNER JOIN dbo.Orders o
    ON c.CustomerID = o.CustomerID
WHERE c.City = 'Ahmedabad';
GO

-- Step 12A — Verify the index
EXEC sp_helpindex 'dbo.Orders';
GO

-- Step 12B — Test a more selective query
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

SELECT
    OrderID,
    CustomerID,
    OrderDate,
    Status
FROM dbo.Orders
WHERE CustomerID = 101;
GO

-- STEP 13 Eliminate Key Lookup using a Covering Index
-- 
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID_Covering
ON dbo.Orders(CustomerID)
INCLUDE (OrderDate, Status);
GO

-- Test the same query
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

SELECT
    OrderID,
    CustomerID,
    OrderDate,
    Status
FROM dbo.Orders
WHERE CustomerID = 101;
GO

-- STEP 14 Statistics review
UPDATE STATISTICS dbo.Orders;
GO

DBCC SHOW_STATISTICS
('dbo.Orders', 'IX_Orders_CustomerID_Covering');
GO

-- Step 15 — Verify statistics updates

SELECT
    name AS StatisticsName,
    STATS_DATE(object_id, stats_id) AS LastUpdated
FROM sys.stats
WHERE object_id = OBJECT_ID('dbo.Orders');
GO

SELECT
    OBJECT_NAME(object_id) AS TableName,
    name AS StatisticsName,
    auto_created,
    user_created,
    has_filter
FROM sys.stats
WHERE object_id = OBJECT_ID('dbo.Orders');
GO

-- STEP 16  Analyze index usage
SELECT
    OBJECT_NAME(i.object_id) AS TableName,
    i.name AS IndexName,
    i.type_desc AS IndexType,
    ISNULL(u.user_seeks, 0) AS UserSeeks,
    ISNULL(u.user_scans, 0) AS UserScans,
    ISNULL(u.user_lookups, 0) AS UserLookups,
    ISNULL(u.user_updates, 0) AS UserUpdates
FROM sys.indexes i
LEFT JOIN sys.dm_db_index_usage_stats u
    ON i.object_id = u.object_id
    AND i.index_id = u.index_id
    AND u.database_id = DB_ID()
WHERE i.object_id = OBJECT_ID('dbo.Orders')
ORDER BY i.index_id;
GO

-- STEP 17 Identify redundant indexes
SELECT
    i.name AS IndexName,
    c.name AS ColumnName,
    ic.key_ordinal,
    ic.is_included_column
FROM sys.indexes i
INNER JOIN sys.index_columns ic
    ON i.object_id = ic.object_id
    AND i.index_id = ic.index_id
INNER JOIN sys.columns c
    ON ic.object_id = c.object_id
    AND ic.column_id = c.column_id
WHERE i.object_id = OBJECT_ID('dbo.Orders')
AND i.name IN (
    'IX_Orders_CustomerID',
    'IX_Orders_CustomerID_Covering'
)
ORDER BY i.name, ic.key_ordinal, ic.index_column_id;
GO

-- Step 17A — Remove the redundant index

DROP INDEX IX_Orders_CustomerID
ON dbo.Orders;
GO
-- Step 17B — Verify remaining indexes
EXEC sp_helpindex 'dbo.Orders';
GO

-- STEP 7C Test the query again
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

SELECT
    OrderID,
    CustomerID,
    OrderDate,
    Status
FROM dbo.Orders
WHERE CustomerID = 101;
GO

-- Step 18 — Final performance benchmarking
-- Test A — Customers by City
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

SELECT City
FROM dbo.Customers
WHERE City = 'Ahmedabad';
GO

-- Test B — Composite index

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

SELECT CustomerID, CustomerName, City
FROM dbo.Customers
WHERE City = 'Ahmedabad'
AND CustomerName LIKE 'Customer_1%';
GO

-- Test C — Orders covering index
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

SELECT
    OrderID,
    CustomerID,
    OrderDate,
    Status
FROM dbo.Orders
WHERE CustomerID = 101;
GO

-- Step 19 — Final project documentation