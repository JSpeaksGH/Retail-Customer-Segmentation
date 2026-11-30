-- CREATE NEW CUSTOMER PROFILE TABLE
CREATE TABLE US_CUSTOMER_PROFILES
	(Customer_id INT PRIMARY KEY NOT NULL,
	Cluster_num INT NOT NULL,
	Cluster_profile VARCHAR(50) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id));
    
 -- LOAD DATA INTO CUSTOMER PROFILE TABLE
 SET FOREIGN_KEY_CHECKS = 0;
 
    LOAD DATA INFILE 'YOUR_FILE_PATH/Customer_Segments.csv' INTO TABLE US_CUSTOMER_PROFILES
   FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'		-- CSV file formatting
   LINES TERMINATED BY '\r\n'    -- Windows Specific Terminator for each line
   IGNORE 1 LINES;

 SET FOREIGN_KEY_CHECKS = 1;
 
 -- CHECK TABLE TO ENSURE DATA WAS LOADED AS EXPECTED
 SELECT *
 FROM US_CUSTOMER_PROFILES;
 
 
-- Calculate Cluster Profile Breakdown by Total & Percentage
WITH total_customers_per_profile AS (
	SELECT Cluster_profile, COUNT(*) AS Total_Customers
    FROM US_CUSTOMER_PROFILES
    GROUP BY Cluster_profile
    )
    SELECT Cluster_profile,  Total_Customers, ROUND(Total_Customers/SUM(Total_Customers) OVER () * 100, 2) AS Percent_of_Total
    FROM total_customers_per_profile
    GROUP BY cluster_profile
    ORDER BY Total_Customers DESC;
