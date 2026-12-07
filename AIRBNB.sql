CREATE DATABASE airbnb_dw;
USE airbnb_dw;

---Check Total Rows
SELECT COUNT(*) AS Total_rows
FROM Airbnb_raw;

---Check and View Total Columns
SELECT COUNT(*) AS Total_columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Airbnb_raw';
SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Airbnb_raw';

---View First 10 Rows
SELECT TOP 10 *
FROM Airbnb_raw;

---Business Understanding / Dataset Inspection

---Check Room Types
SELECT DISTINCT room_type
FROM Airbnb_raw;

---Check Neighbourhood Groups
SELECT DISTINCT neighbourhood_group
FROM Airbnb_raw;

---Check Host Verification Values
SELECT DISTINCT host_identity_verified
FROM Airbnb_raw;

---Check Price Range
SELECT 
    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price
FROM Airbnb_raw;

---Data Extraction and Processing

---Extract Important Columns
SELECT
    id,
    name,
    host_name,
    neighbourhood_group,
    room_type,
    price,
    service_fee
FROM Airbnb_raw;

---Check Price and Service Fee Data Types
SELECT 
    price,
    service_fee
FROM Airbnb_raw;

---Prepare Data for Analysis
SELECT
    id,
    neighbourhood_group,
    room_type,
    CAST(price AS FLOAT) AS cleaned_price,
    CAST(service_fee AS FLOAT) AS cleaned_service_fee
FROM Airbnb_raw;

---Check Missing Values
SELECT 
    SUM(CASE WHEN id IS NULL THEN 1 ELSE 0 END) AS missing_id,
    SUM(CASE WHEN name IS NULL THEN 1 ELSE 0 END) AS missing_name,
    SUM(CASE WHEN host_id IS NULL THEN 1 ELSE 0 END) AS missing_host_id,
    SUM(CASE WHEN neighbourhood_group IS NULL THEN 1 ELSE 0 END) AS missing_neighbourhood_group,
    SUM(CASE WHEN neighbourhood IS NULL THEN 1 ELSE 0 END) AS missing_neighbourhood,
    SUM(CASE WHEN room_type IS NULL THEN 1 ELSE 0 END) AS missing_room_type,
    SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END) AS missing_price,
    SUM(CASE WHEN service_fee IS NULL THEN 1 ELSE 0 END) AS missing_service_fee,
    SUM(CASE WHEN number_of_reviews IS NULL THEN 1 ELSE 0 END) AS missing_number_of_reviews,
    SUM(CASE WHEN review_rate_number IS NULL THEN 1 ELSE 0 END) AS missing_review_rate_number,
    SUM(CASE WHEN availability_365 IS NULL THEN 1 ELSE 0 END) AS missing_availability_365
FROM Airbnb_raw;

---Check Duplicate IDs
SELECT 
    id,
    COUNT(*) AS duplicate_count
FROM Airbnb_raw
GROUP BY id
HAVING COUNT(*) > 1;

---Create DQLog Table
CREATE TABLE DQLog (
    LogID INT IDENTITY(1,1) PRIMARY KEY,
    RuleNo INT,
    IssueType VARCHAR(100),
    TableName VARCHAR(100),
    ColumnName VARCHAR(100),
    TotalRecords INT,
    Action VARCHAR(20),
    LogDate DATETIME DEFAULT GETDATE()
);
SELECT* FROM DQlog

---DQ Rule No. 1: Duplicate Records Checking
INSERT INTO DQLog(RuleNo, IssueType, TableName, ColumnName, TotalRecords, Action)
SELECT 1, 'Duplicate Records','Airbnb_raw','id',
COUNT(*) - COUNT(DISTINCT id),'reject'
FROM Airbnb_raw;
SELECT* FROM DQlog

---DQ Rule No. 2: Missing Price Checking
INSERT INTO DQLog(RuleNo, IssueType, TableName, ColumnName, TotalRecords, Action)
SELECT 2, 'Missing Values','Airbnb_raw','price',
COUNT(*),'reject'
FROM Airbnb_raw
WHERE price IS NULL;
SELECT * FROM DQLog;

---DQ Rule No. 3: Missing Neighbourhood Group Checking
INSERT INTO DQLog(RuleNo, IssueType, TableName, ColumnName, TotalRecords, Action)
SELECT 3, 'Missing Values','Airbnb_raw','neighbourhood_group',
COUNT(*),'allow'
FROM Airbnb_raw
WHERE neighbourhood_group IS NULL;
SELECT * FROM DQLog;

---DQ Rule No. 4: Invalid Neighbourhood Group Spelling Checking
INSERT INTO DQLog(RuleNo, IssueType, TableName, ColumnName, TotalRecords, Action)
SELECT 4, 'Invalid Spelling','Airbnb_raw','neighbourhood_group',
COUNT(*),'fix'
FROM Airbnb_raw
WHERE neighbourhood_group IN ('brookln', 'manhatan');
SELECT * FROM DQLog;

---DQ Rule No. 5: Missing Host Verification Checking
INSERT INTO DQLog(RuleNo, IssueType, TableName, ColumnName, TotalRecords, Action)
SELECT 5, 'Missing Values','Airbnb_raw','host_identity_verified',
COUNT(*),'fix'
FROM Airbnb_raw
WHERE host_identity_verified IS NULL;
SELECT * FROM DQLog;

---DQ Rule No. 6: Invalid Availability Checking
INSERT INTO DQLog(RuleNo, IssueType, TableName, ColumnName, TotalRecords, Action)
SELECT 6, 'Invalid Values','Airbnb_raw','availability_365',
COUNT(*),'reject'
FROM Airbnb_raw
WHERE availability_365 < 0 OR availability_365 > 365;
SELECT * FROM DQLog;

---View DQLog Summary
SELECT RuleNo, IssueType, Action, SUM(TotalRecords) AS TotalLoggedRecords
FROM DQLog
GROUP BY RuleNo, IssueType, Action
ORDER BY RuleNo;

---Create Cleaned Table
SELECT DISTINCT *
INTO Airbnb_cleaned
FROM Airbnb_raw;

---Compare Raw and Cleaned Table Rows
SELECT 
    (SELECT COUNT(*) FROM Airbnb_raw) AS raw_rows,
    (SELECT COUNT(*) FROM Airbnb_cleaned) AS cleaned_rows,
    (SELECT COUNT(*) FROM Airbnb_raw) - 
    (SELECT COUNT(*) FROM Airbnb_cleaned) AS duplicate_rows_removed;

---Clean Invalid Neighbourhood Group Names
UPDATE Airbnb_cleaned
SET neighbourhood_group = 'Brooklyn'
WHERE neighbourhood_group = 'brookln';
---Check Corrected Neighbourhood Group
SELECT DISTINCT neighbourhood_group
FROM Airbnb_cleaned
WHERE neighbourhood_group LIKE '%Brook%';

UPDATE Airbnb_cleaned
SET neighbourhood_group = 'Manhattan'
WHERE neighbourhood_group = 'manhatan';
---Check Corrected Neighbourhood Group
SELECT DISTINCT neighbourhood_group
FROM Airbnb_cleaned
WHERE neighbourhood_group LIKE '%Man%';

---Fix Missing Host Verification Values
UPDATE Airbnb_cleaned
SET host_identity_verified = 'unconfirmed'
WHERE host_identity_verified IS NULL;
---View Updated Host Verification Values
SELECT DISTINCT host_identity_verified
FROM Airbnb_cleaned;

---Fix Missing Neighbourhood Group Values
UPDATE Airbnb_cleaned
SET neighbourhood_group = 'Unknown'
WHERE neighbourhood_group IS NULL;
---View Updated Neighbourhood Groups
SELECT DISTINCT neighbourhood_group
FROM Airbnb_cleaned;

---Fix Missing Price Values
UPDATE Airbnb_cleaned
SET price = (SELECT AVG(price) FROM Airbnb_cleaned WHERE price IS NOT NULL)
WHERE price IS NULL;
---Check Updated Price Values
SELECT TOP 10 price
FROM Airbnb_cleaned;

---Fix Missing Service Fee Values
UPDATE Airbnb_cleaned SET service_fee = (SELECT AVG(service_fee)FROM Airbnb_cleaned WHERE service_fee IS NOT NULL)
WHERE service_fee IS NULL;
---Check Updated Service Fee Values
SELECT TOP 10 service_fee
FROM Airbnb_cleaned;

---Remove Rows with Invalid Availability Values
DELETE FROM Airbnb_cleaned WHERE availability_365 < 0
   OR availability_365 > 365;
---Check Availability Range
SELECT 
    MIN(availability_365) AS minimum_availability,
    MAX(availability_365) AS maximum_availability
FROM Airbnb_cleaned;

---Compare Raw and Cleaned Dataset Rows
SELECT 
    (SELECT COUNT(*) FROM Airbnb_raw) AS raw_rows,
    (SELECT COUNT(*) FROM Airbnb_cleaned) AS cleaned_rows,
    (SELECT COUNT(*) FROM Airbnb_raw) - 
    (SELECT COUNT(*) FROM Airbnb_cleaned) AS deleted_rows;

---ETL / ELT Process - Create Processed Table
SELECT id,name,host_id, host_name,host_identity_verified,neighbourhood_group,neighbourhood, room_type,
    CAST(price AS FLOAT) AS price,CAST(service_fee AS FLOAT) AS service_fee,
    minimum_nights,
    number_of_reviews,
    reviews_per_month,
    review_rate_number,
    availability_365
INTO Airbnb_processed
FROM Airbnb_cleaned;

--- CREATE DIMENSION TABLE - DIM_LOCATION (UPDATED WITH CITY & COUNTRY)
IF OBJECT_ID('Dim_Location', 'U') IS NOT NULL 
    DROP TABLE Dim_Location;
CREATE TABLE Dim_Location (LocationID INT IDENTITY(1,1) PRIMARY KEY,neighbourhood_group VARCHAR(100),neighbourhood VARCHAR(100),
                           City VARCHAR(50),Country VARCHAR(50));
INSERT INTO Dim_Location (neighbourhood_group, neighbourhood, City, Country)
SELECT DISTINCT neighbourhood_group,neighbourhood,'New York', 'USA'               
FROM Airbnb_processed;
--- VIEW DIM_LOCATION
SELECT TOP 10 * FROM Dim_Location;

---Create Dimension Table - Dim_RoomType
CREATE TABLE Dim_RoomType (RoomTypeID INT IDENTITY(1,1) PRIMARY KEY,room_type VARCHAR(100));
INSERT INTO Dim_RoomType (room_type)
SELECT DISTINCT room_type
FROM Airbnb_processed;
---View Dim_RoomType Table
SELECT * FROM Dim_RoomType;

--- Dimension Table - Dim_Host
IF OBJECT_ID('Dim_Host', 'U') IS NOT NULL DROP TABLE Dim_Host;
GO
CREATE TABLE Dim_Host (
    HostID_Key INT IDENTITY(1,1) PRIMARY KEY,
    host_id BIGINT,
    host_name VARCHAR(100),
    host_identity_verified VARCHAR(50),
    Total_Host_Listings INT);
  
INSERT INTO Dim_Host (host_id, host_name, host_identity_verified, Total_Host_Listings)
SELECT DISTINCT 
    host_id, 
    host_name, 
    host_identity_verified,
    CAST(calculated_host_listings_count AS INT)
FROM Airbnb_cleaned;
GO
---View Dim_Host Table
SELECT * FROM Dim_Host;

---Create Dimension Table - Dim_Date
CREATE TABLE Dim_Date (DateID INT IDENTITY(1,1) PRIMARY KEY,last_review DATE,Review_Year INT,Review_Quarter VARCHAR(10),    
    Review_Month_Num INT,          
    Review_Month_Name VARCHAR(20), 
    Day_Of_Week VARCHAR(20));

INSERT INTO Dim_Date (last_review, Review_Year, Review_Quarter, Review_Month_Num, Review_Month_Name, Day_Of_Week)
SELECT DISTINCT CAST(last_review AS DATE),YEAR(last_review),'Q' + CAST(DATEPART(QUARTER, last_review) AS VARCHAR),MONTH(last_review),
    DATENAME(MONTH, last_review),
    DATENAME(WEEKDAY, last_review)
FROM Airbnb_cleaned
WHERE last_review IS NOT NULL;
---View Dim_Data Table
Select* From Dim_Date;

---Create Dimension Table - Dim_Property_Tier
CREATE TABLE Dim_Property_Tier (TierID INT IDENTITY(1,1) PRIMARY KEY,price_tier VARCHAR(50));
INSERT INTO Dim_Property_Tier (price_tier)
SELECT DISTINCT
CASE
    WHEN price < 100 THEN 'Budget'
    WHEN price BETWEEN 100 AND 300 THEN 'Mid-Range'
    ELSE 'Premium'
END
FROM Airbnb_cleaned;
---View Dim_Property_Tier Table
SELECT *FROM Dim_Property_Tier;

---Create Fact Table - Fact_Airbnb_Listing
CREATE TABLE Fact_Airbnb_Listing (
    ListingID INT,
    HostID_Key INT,
    LocationID INT,
    RoomTypeID INT,
    DateID INT,
    TierID INT,
    price FLOAT,
    service_fee FLOAT,
    minimum_nights INT,
    number_of_reviews INT,
    reviews_per_month FLOAT,
    review_rate_number INT,
    availability_365 INT
);
SELECT * FROM Fact_Airbnb_Listing;

---Insert Data into Fact_Airbnb_Listing
--- 1. EMPTY THE FACT TABLE
TRUNCATE TABLE Fact_Airbnb_Listing;

---INSERT UNIQUE ROWS BY GROUPING THE HOST KEYS
INSERT INTO Fact_Airbnb_Listing (
    ListingID, HostID_Key, LocationID, RoomTypeID, DateID, TierID,
    price, service_fee, minimum_nights, number_of_reviews,
    reviews_per_month, review_rate_number, availability_365
)
SELECT 
    p.id AS ListingID,
    MAX(h.HostID_Key) AS HostID_Key, --- Pick only one unique Host Key per listing
    MIN(l.LocationID) AS LocationID,  --- Pick one unique Location ID
    MIN(r.RoomTypeID) AS RoomTypeID,
    MIN(d.DateID) AS DateID,
    MIN(t.TierID) AS TierID,
    MAX(p.price) AS price,
    MAX(p.service_fee) AS service_fee,
    MAX(p.minimum_nights) AS minimum_nights,
    MAX(p.number_of_reviews) AS number_of_reviews,
    MAX(p.reviews_per_month) AS reviews_per_month,
    MAX(p.review_rate_number) AS review_rate_number,
    MAX(p.availability_365) AS availability_365
FROM Airbnb_processed p
INNER JOIN Airbnb_cleaned c ON p.id = c.id
INNER JOIN Dim_Host h ON p.host_id = h.host_id
INNER JOIN Dim_Location l ON p.neighbourhood_group = l.neighbourhood_group AND p.neighbourhood = l.neighbourhood
INNER JOIN Dim_RoomType r ON p.room_type = r.room_type
LEFT JOIN Dim_Date d ON CAST(c.last_review AS DATE) = d.last_review
INNER JOIN Dim_Property_Tier t ON t.price_tier = 
    CASE
        WHEN p.price < 100 THEN 'Budget'
        WHEN p.price BETWEEN 100 AND 300 THEN 'Mid-Range'
        ELSE 'Premium'
    END
GROUP BY p.id; --- This guarantees absolutely 1 unique row per ListingID

--- Top 10 Fact Table list
SELECT TOP 10 * FROM Fact_Airbnb_Listing;

---EDA 1: Room Type Distribution
SELECT  r.room_type, COUNT(*) AS total_listings
FROM Fact_Airbnb_Listing f JOIN Dim_RoomType r
ON f.RoomTypeID = r.RoomTypeID
GROUP BY r.room_type
ORDER BY total_listings DESC;

---EDA 2: Average Price by Room Type
SELECT r.room_type,AVG(f.price) AS average_price
FROM Fact_Airbnb_Listing f JOIN Dim_RoomType r
ON f.RoomTypeID = r.RoomTypeID
GROUP BY r.room_type
ORDER BY average_price DESC;

---EDA 3: Review and Rating Analysis by Property Tier
SELECT t.price_tier,AVG(f.review_rate_number) AS average_rating,AVG(f.number_of_reviews) AS average_reviews
FROM Fact_Airbnb_Listing f JOIN Dim_Property_Tier t
ON f.TierID = t.TierID
GROUP BY t.price_tier
ORDER BY average_rating DESC;

---EDA 4: Average Availability Days by Location
SELECT TOP 5 l.neighbourhood,AVG(f.availability_365) AS average_availability_days
FROM Fact_Airbnb_Listing f JOIN 
    Dim_Location l ON f.LocationID = l.LocationID 
GROUP BY l.neighbourhood
ORDER BY average_availability_days DESC;

---EDA 5: Top 5 Hosts with Most Listings
SELECT TOP 5 h.host_name, COUNT(f.ListingID) AS total_listings
FROM Fact_Airbnb_Listing f JOIN 
    Dim_Host h ON f.HostID_Key = h.HostID_key
WHERE h.host_name IS NOT NULL  
GROUP BY h.host_name
ORDER BY total_listings DESC;

---EDA 6: Total Listings by Property Tier
SELECT t.price_tier,COUNT(*) AS total_listings
FROM Fact_Airbnb_Listing f JOIN Dim_Property_Tier t
ON f.TierID = t.TierID
GROUP BY t.price_tier
ORDER BY total_listings DESC;

---Multi-Dimensional Analysis of Price Tiers by Room Type
SELECT t.price_tier, r.room_type, COUNT(*) AS total_listings, AVG(f.price) AS average_price
FROM Fact_Airbnb_Listing f
JOIN Dim_Property_Tier t ON f.TierID = t.TierID
JOIN Dim_RoomType r ON f.RoomTypeID = r.RoomTypeID
GROUP BY t.price_tier, r.room_type
ORDER BY t.price_tier, average_price DESC;
