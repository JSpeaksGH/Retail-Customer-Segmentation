-- DUPLICATE CHECKS - 0 rows should be returned
SELECT customer_id, 
		COUNT(customer_id), 
        customer_name, 
        COUNT(customer_name)
FROM customers
GROUP BY customer_id
HAVING COUNT(customer_id) > 1 OR COUNT(customer_name) > 1; 

SELECT product_id, prod_descr, COUNT(product_id), COUNT(prod_descr)
FROM products
GROUP BY product_id, prod_descr
HAVING COUNT(product_id) > 1 OR COUNT(prod_descr) > 1;

SELECT invoice_id, COUNT(invoice_id)
FROM transactions
GROUP BY invoice_id
HAVING COUNT(*) > 1
ORDER BY COUNT(invoice_id) DESC;


-- CHECK IF A NEW UNIQUE IDENTIFIER CAN BE CREATED USING VALUES FROM TRANSACTIONS TABLE
SELECT invoice_id, 
		line, 
        product_id
FROM transactions
GROUP by invoice_id, line, product_id
HAVING invoice_id > 1;

-- CALCULATE RECENCY, FREQUENCY, & MONETARY METRICS

-- RECENCY
SELECT
-- CALCULATE REFERENCE DATE FOR RECENCY METRIC (1st OF FOLLOWING MONTH)
		MAX(str_to_date(trans_date, '%m/%d/%Y %H:%i' )) AS mst_recent_purchase         
FROM transactions
WHERE trans_type = 'Sale';

-- CALCULATE DAYS SINCE MOST RECENT PURCHASE WAS MADE
SELECT t.customer_id, 
		c.customer_name,
        -- CALCULATE DIFFERENCE IN REFERENCE AND TRANSACTION DATE
        DATEDIFF('2025-04-01', MAX(str_to_date(trans_date, '%m/%d/%Y %H:%i'))) AS Days_since_last_purch
FROM transactions t
LEFT JOIN customers c
ON t.customer_id = c.customer_id
-- REMOVE RETURNS & FILTER TO US ONLY
WHERE trans_type = 'SALE' AND store_id  IN (SELECT store_id 
											FROM stores
											WHERE country = 'United States')
GROUP BY t.customer_id
ORDER BY Days_since_last_purch DESC;


-- FREQUENCY
-- COUNT TOTAL NUMBER OF INVOICES PER CUSTOMER
SELECT t.customer_id, c.customer_name, COUNT(DISTINCT invoice_id) AS Total_Purch
FROM transactions t
LEFT JOIN customers c
ON t.customer_id = c.customer_id
-- REMOVE RETURNS & FILTER TO US ONLY
WHERE trans_type = 'SALE' AND store_id  IN (SELECT store_id 
											FROM stores
											WHERE country = 'United States')
GROUP BY t.customer_id
ORDER BY COUNT(DISTINCT invoice_id) DESC;


-- MONETARY
SELECT t.customer_id, 
		c.customer_name, 
-- SUM TOTAL MONETARY SPEND PER INVOICE 
		SUM(line_total) AS Total_Spend
FROM transactions t
LEFT JOIN customers c
ON c.customer_id = t.customer_id
-- REMOVE RETURNS & FILTER TO US ONLY
WHERE Trans_Type = 'Sale' AND store_id  IN (SELECT store_id 
					FROM stores
					WHERE country = 'United States')
GROUP BY t.customer_id
ORDER BY Total_Spend DESC;

-- COMBINE ALL TO CREATE THE RMF TABLE (REMOVING PII FOR ANALYSIS)
CREATE VIEW RFM_US AS  (
SELECT t.customer_id, 
        DATEDIFF('2025-04-01', MAX(str_to_date(trans_date, '%m/%d/%Y %H:%i'))) AS Days_since_last_purch,
        SUM(line_total) AS Total_Spend,
        COUNT(DISTINCT invoice_id) AS Total_Purch
FROM transactions t
LEFT JOIN customers c
ON t.customer_id = c.customer_id
-- REMOVE RETURNS & FILTER TO US ONLY
WHERE trans_type = 'SALE' 
		AND store_id  IN (SELECT store_id 
							FROM stores
							WHERE country = 'United States')
GROUP BY t.customer_id
ORDER BY Total_spend DESC);

-- Export the view into CSV for Tableau
SELECT 'customer id', 'Recency', 'Frequency', 'Monetary Value'
UNION ALL
SELECT *
FROM RFM_US
INTO OUTFILE 'YOUR_FILE_PATH/rfm_us.txt'
FIELDS TERMINATED BY '\t'
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n';
