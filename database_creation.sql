---------------------------------------------
-- PROJECT: SQL SERVER QUERY OPTIMIZATION
-- STEP 1: DATABASE CREATION
---------------------------------------------

CREATE DATABASE ECommerce_Optimization;
GO

USE ECommerce_Optimization;
GO

-- Verify current database
SELECT DB_NAME() AS CurrentDatabase;
GO


CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY,
    CustomerName VARCHAR(100) NOT NULL,
    City VARCHAR(50),
    Email VARCHAR(100) UNIQUE
);

CREATE TABLE Products (
    ProductID INT PRIMARY KEY,
    ProductName VARCHAR(100) NOT NULL,
    Category VARCHAR(50),
    Price DECIMAL(10,2) CHECK (Price >= 0)
);


CREATE TABLE Orders (
    OrderID INT PRIMARY KEY,
    CustomerID INT NOT NULL,
    OrderDate DATE NOT NULL,
    Status VARCHAR(30) NOT NULL,

    CONSTRAINT FK_Orders_Customers
    FOREIGN KEY (CustomerID)
    REFERENCES Customers(CustomerID)
);


CREATE TABLE OrderItems (
    ItemID INT PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    UnitPrice DECIMAL(10,2) NOT NULL CHECK (UnitPrice >= 0),

    CONSTRAINT FK_OrderItems_Orders
    FOREIGN KEY (OrderID)
    REFERENCES Orders(OrderID),

    CONSTRAINT FK_OrderItems_Products
    FOREIGN KEY (ProductID)
    REFERENCES Products(ProductID)
);

SELECT
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;


USE ECommerce_Optimization;
GO

WITH CustomerData AS
(
    SELECT 1 AS ID

    UNION ALL

    SELECT ID + 1
    FROM CustomerData
    WHERE ID < 10000
)
INSERT INTO Customers
(
    CustomerID,
    CustomerName,
    City,
    Email
)
SELECT
    ID,
    'Customer_' + CAST(ID AS VARCHAR(10)),

    CASE
        WHEN ID % 5 = 0 THEN 'Ahmedabad'
        WHEN ID % 5 = 1 THEN 'Mumbai'
        WHEN ID % 5 = 2 THEN 'Delhi'
        WHEN ID % 5 = 3 THEN 'Pune'
        ELSE 'Bangalore'
    END,

    'customer' + CAST(ID AS VARCHAR(10))
    + '@gmail.com'

FROM CustomerData
OPTION (MAXRECURSION 0);
GO





WITH ProductData AS
(
    SELECT 1 AS ID

    UNION ALL

    SELECT ID + 1
    FROM ProductData
    WHERE ID < 1000
)
INSERT INTO Products
(
    ProductID,
    ProductName,
    Category,
    Price
)
SELECT
    ID,
    'Product_' + CAST(ID AS VARCHAR(10)),

    CASE
        WHEN ID % 5 = 0 THEN 'Electronics'
        WHEN ID % 5 = 1 THEN 'Clothing'
        WHEN ID % 5 = 2 THEN 'Furniture'
        WHEN ID % 5 = 3 THEN 'Books'
        ELSE 'Sports'
    END,

    CAST((ID % 500) + 50 AS DECIMAL(10,2))

FROM ProductData
OPTION (MAXRECURSION 0);
GO


WITH OrderData AS
(
    SELECT 1 AS ID

    UNION ALL

    SELECT ID + 1
    FROM OrderData
    WHERE ID < 100000
)
INSERT INTO Orders
(
    OrderID,
    CustomerID,
    OrderDate,
    Status
)
SELECT
    ID,

    (ID % 10000) + 1,

    DATEADD(
        DAY,
        -(ID % 1825),
        CAST('2026-12-16' AS DATE)
    ),

    CASE
        WHEN ID % 4 = 0 THEN 'Completed'
        WHEN ID % 4 = 1 THEN 'Pending'
        WHEN ID % 4 = 2 THEN 'Cancelled'
        ELSE 'Processing'
    END

FROM OrderData
OPTION (MAXRECURSION 0);
GO



WITH ItemData AS
(
    SELECT 1 AS ID

    UNION ALL

    SELECT ID + 1
    FROM ItemData
    WHERE ID < 300000
)
INSERT INTO OrderItems
(
    ItemID,
    OrderID,
    ProductID,
    Quantity,
    UnitPrice
)
SELECT
    ID,

    ((ID - 1) / 3) + 1,

    ((ID * 7) % 1000) + 1,

    (ID % 5) + 1,

    P.Price

FROM ItemData I
INNER JOIN Products P
    ON P.ProductID = ((I.ID * 7) % 1000) + 1

OPTION (MAXRECURSION 0);
GO


SELECT 'Customers' AS TableName,
       COUNT(*) AS TotalRecords
FROM Customers

UNION ALL

SELECT 'Products',
       COUNT(*)
FROM Products

UNION ALL

SELECT 'Orders',
       COUNT(*)
FROM Orders

UNION ALL

SELECT 'OrderItems',
       COUNT(*)
FROM OrderItems;

--------------------------------------
SELECT TOP 10 * FROM Customers;

SELECT TOP 10 * FROM Products;

SELECT TOP 10 * FROM Orders;

SELECT TOP 10 * FROM OrderItems;
--------------------------------------


