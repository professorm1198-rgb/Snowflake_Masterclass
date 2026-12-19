-- =========================================================
-- 1. CREATE DATABASE AND SCHEMAS
-- =========================================================

-- Create the main banking database
CREATE OR REPLACE DATABASE WARNER_BANK_DB;

-- SOURCE schema stores raw/source data
CREATE OR REPLACE SCHEMA WARNER_BANK_DB.SOURCE;

-- TRANSFORM schema stores transformed data
CREATE OR REPLACE SCHEMA WARNER_BANK_DB.TRANSFORM;


-- =========================================================
-- 2. DATA LOADER ROLE - SPIKE
-- Responsibility:
-- Load raw data into the SOURCE schema
-- =========================================================

-- Create a dedicated warehouse for data loading
CREATE OR REPLACE WAREHOUSE DATA_LOADER_WH
WITH WAREHOUSE_SIZE = 'X-SMALL'
AUTO_SUSPEND = 30
AUTO_RESUME = TRUE;

-- Create the custom Data Loader role
CREATE OR REPLACE  ROLE DATA_LOADER;

-- Add DATA_LOADER under SYSADMIN in the role hierarchy
GRANT ROLE DATA_LOADER TO ROLE SYSADMIN;

-- Allow DATA_LOADER to use the data loading warehouse
GRANT USAGE
ON WAREHOUSE DATA_LOADER_WH
TO ROLE DATA_LOADER;

-- Allow DATA_LOADER to access the banking database
GRANT USAGE
ON DATABASE WARNER_BANK_DB
TO ROLE DATA_LOADER;

-- Allow DATA_LOADER to access the SOURCE schema
GRANT USAGE
ON SCHEMA WARNER_BANK_DB.SOURCE
TO ROLE DATA_LOADER;

-- Allow DATA_LOADER to create tables in the SOURCE schema
GRANT CREATE TABLE
ON SCHEMA WARNER_BANK_DB.SOURCE
TO ROLE DATA_LOADER;

-- Allow DATA_LOADER to insert data into existing SOURCE tables
GRANT INSERT
ON ALL TABLES IN SCHEMA WARNER_BANK_DB.SOURCE
TO ROLE DATA_LOADER;

-- Verify DATA_LOADER privileges
SHOW GRANTS TO ROLE DATA_LOADER;


-- Create the SPIKE user
CREATE OR REPLACE USER SPIKE
PASSWORD = 'SP123'
DEFAULT_ROLE = DATA_LOADER
DEFAULT_WAREHOUSE = DATA_LOADER_WH;

-- Assign DATA_LOADER role to SPIKE
GRANT ROLE DATA_LOADER TO USER SPIKE;

-- Verify SPIKE's role assignment
SHOW GRANTS TO USER SPIKE;


-- =========================================================
-- 3. DATA ENGINEER ROLE - TOM
-- Responsibility:
-- Read data from SOURCE
-- Transform data in TRANSFORM
-- Create and modify tables and views in TRANSFORM
-- =========================================================

-- Create a dedicated warehouse for data engineering
CREATE OR REPLACE WAREHOUSE DATA_ENGINEER_WH
WITH WAREHOUSE_SIZE = 'X-SMALL'
AUTO_SUSPEND = 30
AUTO_RESUME = TRUE;

-- Create the custom Data Engineer role
CREATE OR REPLACE ROLE DATA_ENGINEER;

-- Add DATA_ENGINEER under SYSADMIN in the role hierarchy
GRANT ROLE DATA_ENGINEER TO ROLE SYSADMIN;

-- Allow DATA_ENGINEER to use the engineering warehouse
GRANT USAGE
ON WAREHOUSE DATA_ENGINEER_WH
TO ROLE DATA_ENGINEER;

-- Allow DATA_ENGINEER to access the banking database
GRANT USAGE
ON DATABASE WARNER_BANK_DB
TO ROLE DATA_ENGINEER;

-- Allow DATA_ENGINEER to access the SOURCE schema
GRANT USAGE
ON SCHEMA WARNER_BANK_DB.SOURCE
TO ROLE DATA_ENGINEER;

-- Allow DATA_ENGINEER to read existing SOURCE tables
-- TOM can read SOURCE data but cannot modify it
GRANT SELECT
ON ALL TABLES IN SCHEMA WARNER_BANK_DB.SOURCE
TO ROLE DATA_ENGINEER;

-- Allow DATA_ENGINEER to read existing SOURCE views
GRANT SELECT
ON ALL VIEWS IN SCHEMA WARNER_BANK_DB.SOURCE
TO ROLE DATA_ENGINEER;

-- Allow DATA_ENGINEER to access TRANSFORM
-- and create tables and views
GRANT USAGE, CREATE TABLE, CREATE VIEW
ON SCHEMA WARNER_BANK_DB.TRANSFORM
TO ROLE DATA_ENGINEER;

-- Allow DATA_ENGINEER to perform DML operations
-- on existing TRANSFORM tables
GRANT SELECT, INSERT, UPDATE, DELETE, TRUNCATE
ON ALL TABLES IN SCHEMA WARNER_BANK_DB.TRANSFORM
TO ROLE DATA_ENGINEER;

-- Allow DATA_ENGINEER to read existing TRANSFORM views
GRANT SELECT
ON ALL VIEWS IN SCHEMA WARNER_BANK_DB.TRANSFORM
TO ROLE DATA_ENGINEER;

-- Verify DATA_ENGINEER privileges
SHOW GRANTS TO ROLE DATA_ENGINEER;


-- Create the TOM user
CREATE OR REPLACE USER TOM
PASSWORD = 'TOM123'
DEFAULT_ROLE = DATA_ENGINEER
DEFAULT_WAREHOUSE = DATA_ENGINEER_WH;

-- Assign DATA_ENGINEER role to TOM
GRANT ROLE DATA_ENGINEER TO USER TOM;

-- Verify TOM's role assignment
SHOW GRANTS TO USER TOM;


-- =========================================================
-- 4. DATA ANALYST WAREHOUSE
-- Shared warehouse for analyst roles
-- =========================================================

-- Create a dedicated warehouse for data analysts
CREATE OR REPLACE WAREHOUSE DATA_ANALYST_WH
WITH WAREHOUSE_SIZE = 'X-SMALL'
AUTO_SUSPEND = 30
AUTO_RESUME = TRUE;


-- =========================================================
-- 5. LOAN DATA ANALYST ROLE - JERRY
-- Responsibility:
-- Analyze loan-related transformed data
-- Read-only access to LOAN_INFO
-- =========================================================

-- Create the custom Loan Data Analyst role
CREATE OR REPLACE  ROLE LOAN_DATA_ANALYST;

-- Add LOAN_DATA_ANALYST under SYSADMIN in the role hierarchy
GRANT ROLE LOAN_DATA_ANALYST TO ROLE SYSADMIN;

-- Allow the role to use the analyst warehouse
GRANT USAGE
ON WAREHOUSE DATA_ANALYST_WH
TO ROLE LOAN_DATA_ANALYST;

-- Allow the role to access the banking database
GRANT USAGE
ON DATABASE WARNER_BANK_DB
TO ROLE LOAN_DATA_ANALYST;

-- Allow the role to access the TRANSFORM schema
GRANT USAGE
ON SCHEMA WARNER_BANK_DB.TRANSFORM
TO ROLE LOAN_DATA_ANALYST;

-- Give read-only access ONLY to the LOAN_INFO table
GRANT SELECT
ON TABLE WARNER_BANK_DB.TRANSFORM.LOAN_INFO
TO ROLE LOAN_DATA_ANALYST;

-- Verify LOAN_DATA_ANALYST privileges
SHOW GRANTS TO ROLE LOAN_DATA_ANALYST;


-- Create the JERRY user
CREATE OR REPLACE USER JERRY
PASSWORD = 'JERRY123'
DEFAULT_ROLE = LOAN_DATA_ANALYST
DEFAULT_WAREHOUSE = DATA_ANALYST_WH;

-- Assign LOAN_DATA_ANALYST role to JERRY
GRANT ROLE LOAN_DATA_ANALYST TO USER JERRY;

-- Verify JERRY's role assignment
SHOW GRANTS TO USER JERRY;


-- =========================================================
-- 6. FD DATA ANALYST ROLE - QUAKER
-- Responsibility:
-- Analyze fixed deposit-related transformed data
-- Read-only access to FD_INFO
-- =========================================================

-- Create the custom FD Data Analyst role
CREATE OR REPLACE  ROLE FD_DATA_ANALYST;

-- Add FD_DATA_ANALYST under SYSADMIN in the role hierarchy
GRANT ROLE FD_DATA_ANALYST TO ROLE SYSADMIN;

-- Allow the role to use the analyst warehouse
GRANT USAGE
ON WAREHOUSE DATA_ANALYST_WH
TO ROLE FD_DATA_ANALYST;

-- Allow the role to access the banking database
GRANT USAGE
ON DATABASE WARNER_BANK_DB
TO ROLE FD_DATA_ANALYST;

-- Allow the role to access the TRANSFORM schema
GRANT USAGE
ON SCHEMA WARNER_BANK_DB.TRANSFORM
TO ROLE FD_DATA_ANALYST;

-- Give read-only access ONLY to the FD_INFO table
GRANT SELECT
ON TABLE WARNER_BANK_DB.TRANSFORM.FD_INFO
TO ROLE FD_DATA_ANALYST;

-- Verify FD_DATA_ANALYST privileges
SHOW GRANTS TO ROLE FD_DATA_ANALYST;


-- Create the QUAKER user
CREATE OR REPLACE USER QUAKER
PASSWORD = 'QUAKER123'
DEFAULT_ROLE = FD_DATA_ANALYST
DEFAULT_WAREHOUSE = DATA_ANALYST_WH;

-- Assign FD_DATA_ANALYST role to QUAKER
GRANT ROLE FD_DATA_ANALYST TO USER QUAKER;

-- Verify QUAKER's role assignment
SHOW GRANTS TO USER QUAKER;


-- =========================================================
-- 7. FINAL VERIFICATION
-- =========================================================

-- View all roles in the account
SHOW ROLES;

-- View all users in the account
SHOW USERS;
