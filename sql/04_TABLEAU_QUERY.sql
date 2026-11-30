-- DUPLICATE CHECKS - 0 rows should be returned

-- CUSTOMERS
SELECT customer_id, 
		COUNT(customer_id), 
        customer_name, 
        COUNT(customer_name)
FROM customers
GROUP BY customer_id
HAVING COUNT(customer_id) > 1 OR COUNT(customer_name) > 1; 

-- PRODUCTS
SELECT product_id, 
		prod_descr, 
		COUNT(product_id), 
        COUNT(prod_descr)
FROM products
GROUP BY product_id, prod_descr
HAVING COUNT(product_id) > 1 OR COUNT(prod_descr) > 1;

-- EMPLOYEES
SELECT employee_id, 
		employee_name, 
        COUNT(employee_id), 
        COUNT(employee_name)
FROM employees
GROUP BY employee_id, employee_name
HAVING COUNT(employee_id) > 1 OR COUNT(employee_name) > 1;

-- TRANSACTIONS
SELECT invoice_id, 
		COUNT(invoice_id)
FROM transactions
GROUP BY invoice_id
HAVING COUNT(invoice_id) > 1
ORDER BY COUNT(invoice_id) DESC;


-- CHECK IF A NEW UNIQUE IDENTIFIER CAN BE CREATED USING VALUES FROM TRANSACTIONS TABLE
SELECT invoice_id, 
		line,
        product_id
FROM transactions
GROUP BY invoice_id, line, product_id
HAVING COUNT(*) > 1;


-- CLEAN VALUES IN PRODUCTS TABLE (STANDARDIZE FORMAT AND REMOVE EXTRA SPACES)
SELECT product_id, 
		-- Remove all leading & trailing space and format all characters in upper case
		TRIM(UPPER(prod_descr)) as new_prod_des, 
        prod_cost
FROM products;

-- CLEAN NAMES IN CUSTOMERS TABLE

-- IDENTIFY UNIQUE PREFIXES IN RECORDS
SELECT DISTINCT SUBSTRING_INDEX(customer_name, '.', 1) AS Surnames
FROM customers
WHERE CHAR_LENGTH(SUBSTRING_INDEX(customer_name, '.', 1)) <= 3 AND country = 'United States'; 

-- IDENTIFY UNIQUE SUFFIXES
SELECT DISTINCT SUBSTRING_INDEX(TRIM(REGEXP_REPLACE(customer_name, 'Dr.|Mr.|Mrs.|Ms.', '')), ' ', -1) AS title, 
LENGTH(TRIM(REGEXP_REPLACE(customer_name, '^Dr\.|^Mr\.|^Mrs\.|Ms.', ''))) - LENGTH(REPLACE(TRIM(REGEXP_REPLACE(customer_name, 'Dr.|Mr.|Mrs.|Ms.', '')), ' ', '')) + 1 AS wrd_cnt
FROM customers
WHERE (LENGTH(TRIM(REGEXP_REPLACE(customer_name, 'Dr.|Mr.|Mrs.|Ms.', ''))) - LENGTH(REPLACE(TRIM(REGEXP_REPLACE(customer_name, 'Dr.|Mr.|Mrs.|Ms.', '')), ' ', '')) + 1) >= 4 
		AND country = 'United States';

-- CHECK NEW CUSTOMER NAMES
SELECT customer_name, country,
-- FIND AND REMOVE SURNAMES & TITLES 
		TRIM(REGEXP_REPLACE(customer_name, '^Dr\.|^Miss|^Mrs\.|^Mr\.|^Ms\.|DVM$|DDS$|MD$|PHD$', '')) AS new_customer_name
FROM customers
WHERE 
	(customer_name LIKE '%. %' -- ID any surnames
    OR customer_name LIKE ' %D_%' -- ID titles
    OR customer_name LIKE '% % %') AND country = 'United States' -- Filter to population of interest U.S.
ORDER BY (LENGTH(TRIM(REGEXP_REPLACE(customer_name, 'Dr.|Mr.|Mrs.|Ms.', ''))) - LENGTH(REPLACE(TRIM(REGEXP_REPLACE(customer_name, 'Dr.|Mr.|Mrs.|Ms.', '')), ' ', '')) + 1) DESC;



-- CREATE UNITED STATES TRANSACTIONS VIEW FOR TABLEAU DASHBOARD
CREATE VIEW US_TRANSACTIONS AS
SELECT t.invoice_id, 
			CONCAT(invoice_id, ' - ', line, ' - ', t.product_id) AS Inv_Line_ID, 
			t.customer_id,
            cluster_num AS cluster_number,
            cluster_profile,
            c.country AS cust_country_of_residence,
            s.country AS country_of_purchase,
            -- FORMAT CLEAN CUSTOMER AND EMPLOYEE NAMES
            TRIM(REGEXP_REPLACE(customer_name, '^Dr\.|^Miss|^Mrs\.|^Mr\.|^Ms\.|DVM$|DDS$|MD$|PHD$', '')) AS customer,
            t.employee_id,
            TRIM(REGEXP_REPLACE(employee_name, '^Dr\.|^Miss|^Mrs\.|^Mr\.|^Ms\.|DVM$|DDS$|MD$|PHD$', '')) AS employee,
            t.store_id,
            store_name AS Store,
            -- USE CLEANED PRODUCT NAMES AND FORMAT DATES PROPERLY
            t.product_id,
            TRIM(UPPER(prod_descr)) AS product,
            str_to_date(trans_date, '%m/%d/%Y %H:%i') AS date_of_transaction,
            trans_type AS transaction_type,
            pay_method AS Payment_Method,
            unit_price,
            discount,
            -- CALCULATE TOTAL DISCOUNT IN DOLLARS
            ROUND(discount * (quantity*unit_price),2) AS discount_amount,
            quantity,
            t.color,
            t.size,
            prod_cost,
            prod_cost * quantity AS line_costs,
            line_total
            FROM transactions t
            LEFT JOIN customers c ON t.customer_id = c.customer_id
            LEFT JOIN employees e ON t.employee_id = e.employee_id
            INNER JOIN stores s ON t.store_id = s.store_id
            LEFT JOIN products p ON t.product_id = p.product_id
            LEFT JOIN us_customer_profiles cs on t.customer_id = cs.customer_id
            -- FILTER TO COUNTRY OF INTEREST
            WHERE s.country = 'United States';
            
-- Export the view into CSV for Tableau
SELECT 'Invoice Id', 'Invoice Line Id', 'Customer Id', 'Cluster Number', 'Cluster Profile', 'Customer Country of Residence', 
		'Country of Purchase', 'Customer Name', 'Employee Id', 'Employee Name', 'Store Id', 'Store Name', 'Product Id', 'Product Description',
        'Transaction Date', 'Transaction Type', 'Payment Method', 'Unit Price', 'Discount Rate', 'Discount Amount', 'Quantity',
        'Color', 'Size', 'Product Cost', 'Total Line Costs', 'Line Total'
UNION ALL
SELECT *
FROM US_TRANSACTIONS
INTO OUTFILE 'YOUR_FILE_PATH/US_TRANSACTIONS2.txt'
FIELDS TERMINATED BY '\t'
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n';
