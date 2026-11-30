-- Creating Tables Before Inputting Data

CREATE TABLE Customers
	(Customer_id INT PRIMARY KEY NOT NULL, -- Unique Identifier
	Customer_Name VARCHAR (100) NOT NULL,
    Email VARCHAR (255)  NOT NULL,
    Telephone VARCHAR (100) NOT NULL,
    City VARCHAR (100) NOT NULL,
    Country VARCHAR (100)  NOT NULL,
    Gender VARCHAR (5) NOT NULL,
    DOB VARCHAR (15) NOT NULL,
    Job_title VARCHAR (100) NULL);
    
    
     CREATE TABLE Stores
		(Store_id INT PRIMARY KEY NOT NULL, -- Unique Identifier
        Country VARCHAR (100) NOT NULL,
        City VARCHAR (100) NOT NULL,
        Store_name VARCHAR (50) NOT NULL,
        Number_of_Employees INT NOT NULL,
        Zip_code VARCHAR (12) NOT NULL,
        Latitude VARCHAR (15) NOT NULL,
        Longitude VARCHAR (15) NOT NULL);
        
    
    CREATE TABLE Employees
		(Employee_id INT PRIMARY KEY NOT NULL, -- Unique Identifier
        store_id INT,
        Employee_Name VARCHAR (100) NOT NULL,
        Employee_Role VARCHAR (100) NOT NULL,
		CONSTRAINT fk_employees_store			-- Referencable rule for Foreign Key Constraint
        FOREIGN KEY (store_id)					-- Connects to Stores Many to 1
        REFERENCES Stores(store_id));
        
        CREATE TABLE Products
		(Product_id INT PRIMARY KEY NOT NULL, -- Unique Identifier
        Category VARCHAR (50) NOT NULL,
        Sub_category VARCHAR (50) NOT NULL,
        prod_descr VARCHAR (100) NOT NULL,
        Color VARCHAR (20) NULL,
        Sizes VARCHAR (20) NULL,  
        Prod_cost DECIMAL (10,2) NOT NULL);
        
	CREATE TABLE Transactions
		(Invoice_ID VARCHAR (20) NOT NULL,
        Line INT NOT NULL,
        Customer_id INT NOT NULL,
        Product_id INT NOT NULL,
        Size VARCHAR (10) NULL,
        Color VARCHAR (20)  NULL,
        Unit_Price DECIMAL (10,2) NOT NULL,
        Quantity INT,
        Trans_Date VARCHAR (20) NOT NULL,
        Discount FLOAT NOT NULL,
        Line_total DECIMAL (10,2) NOT NULL,
        store_id INT NOT NULL,
        employee_id INT NOT NULL,
        Currency VARCHAR(10) NOT NULL,
        Curr_Symbol VARCHAR (1),
        SKU VARCHAR(50) NOT NULL,
        Trans_Type VARCHAR (20),
        Pay_method VARCHAR (20),
        Inv_total DECIMAL (10,2),
        CONSTRAINT fk_trans_store			-- Referencable rule for Foreign Key Constraint
        FOREIGN KEY (store_id)					-- Connects to Stores many to 1
        REFERENCES Stores(store_id),
        CONSTRAINT fk_trans_cust			-- Referencable rule for Foreign Key Constraint
        FOREIGN KEY (Customer_id)					-- Connects to Customers many to 1
        REFERENCES Customers(Customer_id), 
        CONSTRAINT fk_trans_employee		-- Referencable rule for Foreign Key Constraint
        FOREIGN KEY (employee_id)					-- Connects to Employees many to 1
        REFERENCES Employees(employee_id),
        CONSTRAINT fk_trans_product			-- Referencable rule for Foreign Key Constraint
        FOREIGN KEY (product_id)					-- Connects to products many to 1
        REFERENCES Products(product_id),
        PRIMARY KEY (Invoice_ID, Line, product_id)); 		-- Composite Primary Key due to multiple lines per invoice id
        
        
-- LOAD DATA INTO EACH TABLE
   LOAD DATA INFILE 'YOUR_FILE_PATH/Customers.csv' INTO TABLE Customers
   FIELDS TERMINATED BY ',' ENCLOSED BY '"'		-- CSV file formatting
   LINES TERMINATED BY '\r\n'    -- Windows Specific Terminator for each line
   IGNORE 1 LINES;
   
   LOAD DATA INFILE 'YOUR_FILE_PATH/Products.csv' INTO TABLE Products
   FIELDS TERMINATED BY ',' ENCLOSED BY '"'		-- CSV file formatting
   LINES TERMINATED BY '\r\n'    -- Windows Specific Terminator for each line
   IGNORE 1 LINES;
   
            LOAD DATA INFILE 'YOUR_FILE_PATH/Stores.csv' INTO TABLE Stores
   FIELDS TERMINATED BY ',' ENCLOSED BY '"'		-- CSV file formatting
   LINES TERMINATED BY '\r\n'    -- Windows Specific Terminator for each line
   IGNORE 1 LINES;
   
      LOAD DATA INFILE 'YOUR_FILE_PATH/Employees.csv' INTO TABLE Employees
   FIELDS TERMINATED BY ',' ENCLOSED BY '"'		-- CSV file formatting
   LINES TERMINATED BY '\r\n'    -- Windows Specific Terminator for each line
   IGNORE 1 LINES;
   
   
   SET FOREIGN_KEY_CHECKS = 0; 	-- Ignore Foreign Key errors causing data load failure
   
         LOAD DATA INFILE 'YOUR_FILE_PATH/Transactions.csv' IGNORE INTO TABLE Transactions   -- Ignore Duplicates primary keys present when loading
   FIELDS TERMINATED BY ',' ENCLOSED BY '"'		-- CSV file formatting
   LINES TERMINATED BY '\r\n'    -- Windows Specific Terminator for each line
   IGNORE 1 LINES;
   
 SET FOREIGN_KEY_CHECKS = 1; 	-- Revert Foreign Key Checks
