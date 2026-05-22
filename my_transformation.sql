CREATE OR REFRESH STREAMING TABLE sales_gb_bronze
COMMENT "New sales data incrementally ingested from cloud object storage landing zone";

CREATE FLOW sales_gb_bronze_ingest_flow AS
INSERT INTO sales_gb_bronze BY NAME
SELECT 
    *
FROM STREAM read_files(
    -- replace with the catalog/schema you are using:
    "/Volumes/pikapika/default/sales_data_gb/",
    format => "parquet",
    header => true
);


CREATE OR REFRESH MATERIALIZED VIEW sales_gb_silver(
CONSTRAINT valid_price EXPECT (price IS NOT NULL) ON VIOLATION DROP ROW,
CONSTRAINT valid_pname EXPECT (product_name IS NOT NULL) ON VIOLATION DROP ROW
)
COMMENT "Formatted and filtered data for analysis."
AS
SELECT
    *
FROM sales_gb_bronze;


CREATE OR REFRESH MATERIALIZED VIEW gb_sales_gold
COMMENT "Aggregated daily data for the total counts."
AS
SELECT    
    transaction_timestamp,
    SUM(price) AS Total_Sales
FROM sales_gb_silver
GROUP BY transaction_timestamp;