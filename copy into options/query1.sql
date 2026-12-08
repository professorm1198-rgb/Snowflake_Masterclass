-- ============================================================
-- DATABASE AND TABLE SETUP
-- ============================================================

CREATE OR REPLACE DATABASE company;
CREATE OR REPLACE SCHEMA company.MGMT;

-- internal stage
CREATE OR REPLACE STAGE MGMT_STAGE;

-- Transient table 
CREATE OR REPLACE TRANSIENT TABLE EMPLOYEES (
    EMP_ID      INT,
    EMP_NAME    VARCHAR(15), 
    DEPARTMENT  VARCHAR(30),
    HIRE_DATE   DATE,  
    COUNTRY     VARCHAR(50)
);

-- FILE FORMAT
CREATE OR REPLACE FILE FORMAT CSV_FF
    TYPE = CSV
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1;

-- Upload files into MGMT_STAGE
    --employees_jan.csv -- with 76 bad records (hire_Date(date) have non date records)
    --employees_feb.csv -- with 62 bad records (emp_name(varchar(15)) have more than 15 characters)
    --employees_mar.csv -- clean and no bad records 
    --employees_apr.csv -- all bad record
LIST @MGMT_STAGE;


-- ============================================================
-- NORMAL COPY INTO
-- ============================================================

COPY INTO EMPLOYEES
FROM @MGMT_STAGE
PATTERN = 'employees_.*[.]csv'
--FILES = ('employees_jan.csv', 'employees_feb.csv', 'employees_mar.csv')
FILE_FORMAT = (FORMAT_NAME = CSV_FF);


-- ============================================================
-- ERROR HANDLING
-- ============================================================


-- ============================================================
-- 1) ON_ERROR
-- ============================================================

-- ABORT_STATEMENT (Default) - Abort the COPY operation when an error occurs.
-- CONTINUE                  - Skip error rows and load remaining valid rows.
-- SKIP_FILE                 - Skip the entire file if any row has an error.
-- SKIP_FILE_5              - Skip file if n or more rows have errors.
-- SKIP_FILE_n%              - Skip file if n% or more rows have errors.

TRUNCATE TABLE EMPLOYEES;

COPY INTO EMPLOYEES
FROM @MGMT_STAGE
PATTERN = '.*employees_.*[.]csv'
FILE_FORMAT = (FORMAT_NAME = CSV_FF)
ON_ERROR = 'ABORT_STATEMENT'
--ON_ERROR = 'CONTINUE'
--ON_ERROR = 'SKIP_FILE'
--ON_ERROR = 'SKIP_FILE_65'
--ON_ERROR = 'SKIP_FILE_0.65%'--100000 ->0.65% =65

SELECT count(*) FROM EMPLOYEES;



-- ============================================================
-- 2) TRUNCATECOLUMNS
-- ============================================================

-- TRUE  - Truncate oversized strings to fit target VARCHAR length.
-- FALSE (Default) - Generate an error for oversized strings.

TRUNCATE TABLE EMPLOYEES;

COPY INTO EMPLOYEES
FROM @MGMT_STAGE
PATTERN = '.*employees_.*[.]csv'
FILE_FORMAT = (FORMAT_NAME = CSV_FF)
ON_ERROR = 'CONTINUE'
TRUNCATECOLUMNS = TRUE

SELECT count(*) FROM EMPLOYEES;


-- ============================================================
-- 3) RETURN_FAILED_ONLY
-- ============================================================

-- TRUE  - Return only files that failed to load.
-- FALSE (Default) - Return results for all processed files.

-- RETURN_FAILED_ONLY = FALSE

TRUNCATE TABLE EMPLOYEES;

COPY INTO EMPLOYEES
FROM @MGMT_STAGE
PATTERN = '.*employees_.*[.]csv'
ON_ERROR = CONTINUE
FILE_FORMAT = (FORMAT_NAME = CSV_FF)
RETURN_FAILED_ONLY = TRUE;

-- ============================================================
    -- 4) VALIDATION_MODE
-- ============================================================

-- RETURN_ERRORS - Validate files and return encountered errors without loading data.
-- RETURN_ALL_ERRORS - Return all errors, including errors from previously loaded files.
-- RETURN_n_ROWS - Validate the first n rows without loading data.

LIST @MGMT_STAGE;

TRUNCATE TABLE EMPLOYEES;


COPY INTO EMPLOYEES
FROM @MGMT_STAGE
PATTERN = '.*employees_.*[.]csv'
ON_ERROR = CONTINUE
FILE_FORMAT = (FORMAT_NAME = CSV_FF)

COPY INTO EMPLOYEES
FROM @MGMT_STAGE
PATTERN = '.*employees_.*[.]csv'
FILE_FORMAT = (FORMAT_NAME = CSV_FF)
VALIDATION_MODE = RETURN_ERRORS;
--VALIDATION_MODE = RETURN_ALL_ERRORS;
--VALIDATION_MODE = 'RETURN_10_ROWS'

--store bad data for audit purpose
create schema audit;
CREATE OR REPLACE transient TABLE audit.audit_rejected_files AS
SELECT 
    FILE AS file_name,
    REJECTED_RECORD AS rejected_record
FROM TABLE(RESULT_SCAN('01c86f0a-0304-0d78-001e-1de7008270e6'));

select * from audit.audit_rejected_files


============================================
-- FILE LOAD CONTROL
-- ============================================================


-- ============================================================
-- 1) FORCE
-- ============================================================

-- TRUE  - Reload files even if they were previously loaded.
-- FALSE (Default) - Skip files already successfully loaded.

use schema mgmt;

TRUNCATE TABLE EMPLOYEES;

COPY INTO EMPLOYEES
FROM @MGMT_STAGE
PATTERN = '.*employees_.*[.]csv'
FILE_FORMAT = (FORMAT_NAME = CSV_FF)
ON_ERROR = 'CONTINUE'
FORCE = TRUE;

select count (*) from employees
-- ============================================================
-- 2) PURGE
-- ============================================================

-- TRUE  - Remove successfully loaded source files from the stage.
-- FALSE (Default) - Keep source files in the stage.

TRUNCATE TABLE EMPLOYEES;

COPY INTO EMPLOYEES
FROM @MGMT_STAGE
PATTERN = '.*employees_.*[.]csv'
FILE_FORMAT = (FORMAT_NAME = CSV_FF)
ON_ERROR = 'CONTINUE'
PURGE = TRUE;


-- ============================================================
-- 3) SIZE LIMIT
-- ============================================================

-- SIZE_LIMIT - Specifies the maximum number of byte

LIST @MGMT_STAGE;

truncate table employees ;

COPY INTO EMPLOYEES
FROM @MGMT_STAGE
PATTERN = '.*employees_.*[.]csv'
FILE_FORMAT = (FORMAT_NAME = CSV_FF)
ON_ERROR = CONTINUE
SIZE_LIMIT = 442159;
