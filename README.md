# NYC Airbnb Data Warehouse & Power BI Dashboard

End-to-end data warehousing and business intelligence project built with SQL Server and Power BI on NYC Airbnb listing data.

## Dashboard Preview
![Airbnb Data Warehouse Dashboard](Screenshot%202026-12-08%20121028.png)

## Project Highlights
- **Data Quality Logging (`DQLog`):** Logged duplicate IDs, missing prices/neighbourhoods, invalid spellings (`brookln`, `manhatan`), missing host verification, and invalid `availability_365` values.
- **ETL & Data Cleaning:** Created `Airbnb_cleaned` and `Airbnb_processed` tables with data type casting, mean imputation, and invalid record filtering.
- **Star Schema Modeling:** Designed dimension tables (`Dim_Location`, `Dim_RoomType`, `Dim_Host`, `Dim_Date`, `Dim_Property_Tier`) and the `Fact_Airbnb_Listing` fact table.
- **Business Intelligence & EDA:** Analyzed room type distribution, average price, service fees, ratings/reviews, and availability across property tiers (`Budget`, `Mid-Range`, `Premium`).

## Files in Repository
- `AIRBNB.sql` – Complete T-SQL script for database creation, data quality logging, ETL cleaning, star schema modeling, and EDA queries.
- `DW powerbi.pbix` – Interactive Power BI report file.
- `Screenshot 2026-12-08 121028.png` – Overview snapshot of the Power BI dashboard.

## Tools & Technologies
- SQL Server (T-SQL) | Star Schema Data Modeling | ETL & Data Quality | Power BI
