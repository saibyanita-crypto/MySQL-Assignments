
CREATE DATABASE IF NOT EXISTS ecomm;
USE ecomm;

-- Data Cleaning
-- Handling Missing Values and Outliers

SET SQL_SAFE_UPDATES = 0;

-- WarehouseToHome
SHOW TABLES;
DESCRIBE customer_churn;
SELECT ROUND(AVG(WarehouseToHome)) INTO @avg_wth FROM customer_churn;
UPDATE customer_churn
SET WarehouseToHome = @avg_wth
WHERE WarehouseToHome IS NULL;

-- HourSpendOnApp
SELECT ROUND(AVG(HourSpendOnApp)) INTO @avg_hsa FROM customer_churn;
UPDATE customer_churn
SET HourSpendOnApp = @avg_hsa
WHERE HourSpendOnApp IS NULL;

-- OrderAmountHikeFromlastYear
SELECT ROUND(AVG(OrderAmountHikeFromlastYear)) INTO @avg_oah FROM customer_churn;
UPDATE customer_churn
SET OrderAmountHikeFromlastYear = @avg_oah
WHERE OrderAmountHikeFromlastYear IS NULL;

-- DaySinceLastOrder
SELECT ROUND(AVG(DaySinceLastOrder)) INTO @avg_dslo FROM customer_churn;
UPDATE customer_churn
SET DaySinceLastOrder = @avg_dslo
WHERE DaySinceLastOrder IS NULL;

-- Tenure
SELECT Tenure INTO @mode_tenure
FROM customer_churn
WHERE Tenure IS NOT NULL
GROUP BY Tenure
ORDER BY COUNT(*) DESC
LIMIT 1;
UPDATE customer_churn
SET Tenure = @mode_tenure
WHERE Tenure IS NULL;

-- CouponUsed
SELECT CouponUsed INTO @mode_coupon
FROM customer_churn
WHERE CouponUsed IS NOT NULL
GROUP BY CouponUsed
ORDER BY COUNT(*) DESC
LIMIT 1;
UPDATE customer_churn
SET CouponUsed = @mode_coupon
WHERE CouponUsed IS NULL;

-- OrderCount
SELECT OrderCount INTO @mode_order
FROM customer_churn
WHERE OrderCount IS NOT NULL
GROUP BY OrderCount
ORDER BY COUNT(*) DESC
LIMIT 1;
UPDATE customer_churn
SET OrderCount = @mode_order
WHERE OrderCount IS NULL;

DELETE FROM customer_churn
WHERE WarehouseToHome > 100;

-- Replace "Phone" with "Mobile Phone" in PreferredLoginDevice
UPDATE customer_churn
SET PreferredLoginDevice = 'Mobile Phone'
WHERE PreferredLoginDevice = 'Phone';

-- Replace "Mobile" with "Mobile Phone" in PreferedOrderCat
UPDATE customer_churn
SET PreferedOrderCat = 'Mobile Phone'
WHERE PreferedOrderCat = 'Mobile';

-- Standardize PreferredPaymentMode values
UPDATE customer_churn
SET PreferredPaymentMode = 'Cash on Delivery'
WHERE PreferredPaymentMode = 'COD';

UPDATE customer_churn
SET PreferredPaymentMode = 'Credit Card'
WHERE PreferredPaymentMode = 'CC';

-- . Data Transformation
-- Column Renaming

ALTER TABLE customer_churn
RENAME COLUMN PreferedOrderCat TO PreferredOrderCat,
RENAME COLUMN HourSpendOnApp TO HoursSpentOnApp;

ALTER TABLE customer_churn
ADD COLUMN ComplaintReceived VARCHAR(3),
ADD COLUMN ChurnStatus VARCHAR(10);

UPDATE customer_churn
SET ComplaintReceived = IF(Complain = 1, 'Yes', 'No'),
    ChurnStatus = IF(Churn = 1, 'Churned', 'Active');
    
    ALTER TABLE customer_churn
DROP COLUMN Churn,
DROP COLUMN Complain;

-- 3. Data Exploration and Analysis
-- Count of churned and active customers:

SELECT ChurnStatus, COUNT(*) AS CustomerCount
FROM customer_churn
GROUP BY ChurnStatus;

SELECT 
    ROUND(AVG(Tenure), 2) AS AvgTenure,
    ROUND(SUM(CashbackAmount), 2) AS TotalCashback
FROM customer_churn
WHERE ChurnStatus = 'Churned';

SELECT 
    ROUND(
        (SUM(CASE WHEN ComplaintReceived = 'Yes' THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2
    ) AS ChurnedComplaintPercentage
FROM customer_churn
WHERE ChurnStatus = 'Churned';

SELECT CityTier, COUNT(*) AS ChurnedCount
FROM customer_churn
WHERE ChurnStatus = 'Churned'
  AND PreferredOrderCat = 'Laptop & Accessory'
GROUP BY CityTier
ORDER BY ChurnedCount DESC
LIMIT 1;

SELECT PreferredPaymentMode, COUNT(*) AS CustomerCount
FROM customer_churn
WHERE ChurnStatus = 'Active'
GROUP BY PreferredPaymentMode
ORDER BY CustomerCount DESC
LIMIT 1;

SELECT SUM(OrderAmountHikeFromlastYear) AS TotalOrderAmountHike
FROM customer_churn
WHERE MaritalStatus = 'Single'
  AND PreferredOrderCat = 'Mobile Phone';
  
  SELECT ROUND(AVG(NumberOfDeviceRegistered), 2) AS AvgDevicesRegistered
FROM customer_churn
WHERE PreferredPaymentMode = 'UPI';

SELECT CityTier, COUNT(*) AS CustomerCount
FROM customer_churn
GROUP BY CityTier
ORDER BY CustomerCount DESC
LIMIT 1;

SELECT Gender, SUM(CouponUsed) AS TotalCouponsUsed
FROM customer_churn
GROUP BY Gender
ORDER BY TotalCouponsUsed DESC
LIMIT 1;

SELECT 
    PreferredOrderCat,
    COUNT(*) AS CustomerCount,
    MAX(HoursSpentOnApp) AS MaxHoursSpentOnApp
FROM customer_churn
GROUP BY PreferredOrderCat;

SELECT SUM(OrderCount) AS TotalOrderCount
FROM customer_churn
WHERE PreferredPaymentMode = 'Credit Card'
  AND SatisfactionScore = (SELECT MAX(SatisfactionScore) FROM customer_churn);
  
  SELECT ROUND(AVG(SatisfactionScore), 2) AS AvgSatisfactionScore
FROM customer_churn
WHERE ComplaintReceived = 'Yes';

SELECT PreferredOrderCat, COUNT(*) AS CustomerCount
FROM customer_churn
WHERE CouponUsed > 5
GROUP BY PreferredOrderCat
ORDER BY CustomerCount DESC;

SELECT 
    PreferredOrderCat,
    ROUND(AVG(CashbackAmount), 2) AS AvgCashbackAmount
FROM customer_churn
GROUP BY PreferredOrderCat
ORDER BY AvgCashbackAmount DESC
LIMIT 3;

SELECT 
    PreferredPaymentMode,
    ROUND(AVG(Tenure), 2) AS AvgTenure,
    SUM(OrderCount) AS TotalOrders
FROM customer_churn
GROUP BY PreferredPaymentMode
HAVING ROUND(AVG(Tenure)) = 10 AND SUM(OrderCount) > 500;

SELECT 
    CASE 
        WHEN WarehouseToHome <= 5 THEN 'Very Close Distance'
        WHEN WarehouseToHome <= 10 THEN 'Close Distance'
        WHEN WarehouseToHome <= 15 THEN 'Moderate Distance'
        ELSE 'Far Distance'
    END AS DistanceCategory,
    ChurnStatus,
    COUNT(*) AS CustomerCount
FROM customer_churn
GROUP BY DistanceCategory, ChurnStatus
ORDER BY DistanceCategory, ChurnStatus;

SELECT *
FROM customer_churn
WHERE MaritalStatus = 'Married'
  AND CityTier = 1
  AND OrderCount > (SELECT AVG(OrderCount) FROM customer_churn);
  
  CREATE TABLE customer_returns (
    ReturnID INT PRIMARY KEY,
    CustomerID INT,
    ReturnDate DATE,
    RefundAmount INT
);

INSERT INTO customer_returns (ReturnID, CustomerID, ReturnDate, RefundAmount)
VALUES
    (1001, 50022, '2023-01-01', 2130),
    (1002, 50316, '2023-01-23', 2000),
    (1003, 51099, '2023-02-14', 2290),
    (1004, 52321, '2023-03-08', 2510),
    (1005, 52928, '2023-03-20', 3000),
    (1006, 53749, '2023-04-17', 1740),
    (1007, 54206, '2023-04-21', 3250),
    (1008, 54838, '2023-04-30', 1990);
    
    SELECT 
    cr.ReturnID,
    cr.CustomerID,
    cr.ReturnDate,
    cr.RefundAmount,
    cc.*
FROM customer_returns cr
INNER JOIN customer_churn cc
    ON cr.CustomerID = cc.CustomerID
WHERE cc.ChurnStatus = 'Churned'
  AND cc.ComplaintReceived = 'Yes';