# SQL-Server-Query-Performance-Optimization

## 1. Project Overview

This project focuses on analyzing and improving SQL query performance using **Microsoft SQL Server**.

The goal was to understand how SQL Server executes queries, identify performance bottlenecks, and apply optimization techniques such as indexing, covering indexes, composite indexes, and SARGable queries.

I created an e-commerce database with sample data and performed multiple experiments to compare query execution plans and logical reads before and after optimization.

## 2. Project Objectives

The main objectives of this project were:

- Understand how SQL Server processes and executes SQL queries.
- Analyze execution plans to identify expensive operations such as Table Scans, Index Scans, and Key Lookups.
- Measure query performance using `SET STATISTICS IO` and `SET STATISTICS TIME`.
- Improve query performance using nonclustered, covering, and composite indexes.
- Understand the difference between SARGable and non-SARGable queries.
- Optimize queries involving multiple tables and JOIN operations.
- Understand SQL Server statistics and how they help the query optimizer.
- Analyze index usage and identify redundant indexes.

## 3. Database Design

Created an e-commerce database named `ECommerce_Optimization` with four related tables.

| Table | Description | Records |
|---|---|---:|
| Customers | Stores customer information | 10,000 |
| Products | Stores product details | 1,000 |
| Orders | Stores customer order information | 100,000 |
| OrderItems | Stores individual products in each order | 300,000 |
| **Total** | | **411,000** |

### Database Relationships

- One customer can place multiple orders.
- One order can contain multiple order items.
- Each order item references a product.

Primary keys, foreign keys, unique constraints, and check constraints were used to maintain data integrity.

## 4. Tools and Technologies

- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- T-SQL
- SQL Server Execution Plans
- SQL Server Dynamic Management Views (DMVs)

## 5. What I Implemented

### 1. Database Creation and Data Generation

- Created the `ECommerce_Optimization` database.
- Designed four related tables.
- Added primary keys, foreign keys, and constraints.
- Generated 411,000 sample records for performance testing.

### 2. Baseline Performance Analysis

- Executed queries before applying optimization techniques.
- Used `SET STATISTICS IO ON` to measure logical and physical reads.
- Used `SET STATISTICS TIME ON` to measure CPU and elapsed time.
- Examined execution plans to understand how SQL Server accessed the data.

### 3. Nonclustered Index Optimization

Created a nonclustered index on the `Customers.City` column to improve filtering by city.

```sql
CREATE NONCLUSTERED INDEX IX_Customers_City
ON dbo.Customers(City);
```

Observed an Index Seek for the tested city-filter query.

### 4. Covering Index Optimization

Created a covering index to include additional columns required by a query.

```sql
CREATE NONCLUSTERED INDEX IX_Customers_City_Covering
ON dbo.Customers(City)
INCLUDE (CustomerName, Email);
```

This allowed SQL Server to retrieve the required columns from the index without performing a Key Lookup for the tested query.

### 5. Composite Index Optimization

Created a composite index on `City` and `CustomerName` to support queries filtering on both columns.

```sql
CREATE NONCLUSTERED INDEX IX_Customers_City_CustomerName
ON dbo.Customers(City, CustomerName)
INCLUDE (CustomerID);
```

The tested query used an Index Seek and required fewer logical reads than its earlier measurement.

### 6. SARGable vs. Non-SARGable Queries

Compared filtering with a function applied to an indexed column against a direct column comparison.

**Non-SARGable query:**

```sql
SELECT CustomerID, CustomerName, City
FROM dbo.Customers
WHERE UPPER(City) = 'AHMEDABAD';
```

**SARGable query:**

```sql
SELECT CustomerID, CustomerName, City
FROM dbo.Customers
WHERE City = 'Ahmedabad';
```

The direct comparison allowed an Index Seek in the tested query, while the function-based condition resulted in a Scan.

### 7. JOIN Optimization

- Analyzed a JOIN between `Customers` and `Orders`.
- Examined the Hash Match (Inner Join) operator.
- Created an index on `Orders.CustomerID`.
- Compared the execution plan before and after adding the index.
- Observed that SQL Server continued choosing a Hash Match and Orders Scan for the tested JOIN.

This demonstrated that adding an index does not automatically improve every query. SQL Server chooses an execution plan based on estimated cost and data distribution.

### 8. Covering Index on Orders

Created a covering index for queries filtering orders by customer.

```sql
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID_Covering
ON dbo.Orders(CustomerID)
INCLUDE (OrderDate, Status);
```

The clustered key `OrderID` was also available through the nonclustered index.

For the tested query, the Key Lookup was eliminated and logical reads decreased from 22 to 2.

### 9. Statistics Analysis

Used SQL Server statistics commands to understand how the query optimizer estimates the number of rows.

```sql
UPDATE STATISTICS dbo.Orders;

DBCC SHOW_STATISTICS
('dbo.Orders', 'IX_Orders_CustomerID_Covering');
```

Reviewed:
- Last statistics update
- Number of rows sampled
- Histogram
- Density information

### 10. Index Usage Analysis

Used `sys.dm_db_index_usage_stats` to inspect index activity, including:

- User seeks
- User scans
- User lookups
- User updates

This helped evaluate how indexes were being used.

### 11. Redundant Index Identification

Compared index key columns and included columns to identify overlapping indexes.

Removed the standalone `IX_Orders_CustomerID` index after confirming that the covering index supported the tested customer-order query without requiring a Key Lookup.

## 6. Performance Results

The following results were recorded during testing.

| Optimization | Before | After | Result |
|---|---:|---:|---|
| SARGable filtering | 48 logical reads | 12 logical reads | 75% fewer reads |
| Orders covering index | 22 logical reads | 2 logical reads | 90.9% fewer reads |
| Customers composite index | 18 logical reads | 12 logical reads | 33.3% fewer reads |

**Important:** These comparisons use the same tested query in each before-and-after pair. Results are specific to this sample database and SQL Server environment; performance may vary with different data volumes, hardware, and workloads.

## 7. Final Benchmark Queries

After implementing the optimization techniques, I tested the following queries.

| Test | Query purpose | Rows returned | Logical reads | Execution operator |
|---|---|---:|---:|---|
| Test A | Filter customers by city | 2,000 | 8 | Index Seek |
| Test B | Filter customers by city and name | 223 | 12 | Index Seek |
| Test C | Retrieve orders for CustomerID 101 | 10 | 2 | Index Seek |

These are final benchmark measurements, not separate before-and-after comparisons.

## 8. Key Learnings

Through this project, I learned:

- How SQL Server executes queries using execution plans.
- How to interpret Index Seek, Index Scan, Table Scan, Key Lookup, Hash Match, and Nested Loops operators.
- How logical reads help measure data access.
- How nonclustered, covering, and composite indexes work.
- Why SARGable query conditions are important.
- Why indexes should be designed according to query patterns.
- How SQL Server statistics influence execution plan decisions.
- How to inspect index usage and identify potentially redundant indexes.
- Why an index does not guarantee that SQL Server will choose an Index Seek.

## 9. Project Structure

The project scripts can be organized as follows:

```text
SQL-Server-Query-Optimization/
│
├── SQL/
│   ├── 
│   ├── 
│   ├──
│   ├── 
│   ├── 
│   ├──
│   ├──
│   ├──
│   ├──
│   ├──
│   └──
│
├── 
│
├── 
│
└── README.md
```

## 10. Conclusion

This project provided hands-on experience with SQL Server query performance analysis and optimization.

Instead of focusing only on writing SQL queries, I explored how SQL Server executes them, how indexes affect data retrieval, and how performance can be measured using execution plans and logical reads.

The project also demonstrated that effective optimization requires understanding the query, data distribution, indexes, and execution plan rather than blindly creating indexes.

**The overall objective was to develop practical skills in writing efficient SQL queries, analyzing database performance, and making evidence-based optimization decisions.**
