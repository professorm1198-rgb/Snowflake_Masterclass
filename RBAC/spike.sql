-- =========================================================
-- WARNER BANK - DATA LOADER WORKSHEET
-- USER      : SPIKE
-- ROLE      : DATA_LOADER
-- WAREHOUSE : DATA_LOADER_WH
-- PURPOSE   : Load raw banking data into SOURCE schema
-- =========================================================

-- Create CUSTOMER source table
CREATE OR REPLACE transient TABLE CUSTOMER (
    CUSTOMER_ID VARCHAR,
    FULL_NAME VARCHAR,
    DATE_OF_BIRTH DATE,
    GENDER VARCHAR,
    RESIDENTIAL_ADDRESS VARCHAR,
    EMAIL_ADDRESS VARCHAR,
    PHONE_NUMBER VARCHAR
);

-- Create LOAN source table
CREATE OR REPLACE transient TABLE LOAN (
    LOAN_ID VARCHAR,
    CUSTOMER_ID VARCHAR,
    LOAN_TYPE VARCHAR,
    LOAN_AMOUNT NUMBER(12,2),
    INTEREST_RATE NUMBER(5,2),
    LOAN_START_DATE DATE,
    LOAN_END_DATE DATE,
    LOAN_STATUS VARCHAR
);

-- Create FD source table
CREATE OR REPLACE transient TABLE FD (
    FD_ID VARCHAR,
    CUSTOMER_ID VARCHAR,
    FD_AMOUNT NUMBER(12,2),
    INTEREST_RATE NUMBER(5,2),
    FD_START_DATE DATE,
    FD_MATURITY_DATE DATE,
    FD_TENURE_MONTHS NUMBER,
    FD_STATUS VARCHAR
);

-- Insert customer data
INSERT INTO CUSTOMER
(
    CUSTOMER_ID,
    FULL_NAME,
    DATE_OF_BIRTH,
    GENDER,
    RESIDENTIAL_ADDRESS,
    EMAIL_ADDRESS,
    PHONE_NUMBER
)
VALUES
('C001', 'James Anderson', '1995-05-12', 'Male',
 'New York', 'james.anderson@gmail.com', '2025550101'),
('C002', 'Emily Johnson', '1992-08-20', 'Female',
 'London', 'emily.johnson@gmail.com', '2075550102'),
('C003', 'Michael Brown', '1988-02-15', 'Male',
 'Toronto', 'michael.brown@gmail.com', '4165550103'),
('C004', 'Sophia Williams', '1997-11-10', 'Female',
 'Sydney', 'sophia.williams@gmail.com', '2155550104'),
('C005', 'Daniel Miller', '1990-06-25', 'Male',
 'Berlin', 'daniel.miller@gmail.com', '3055550105');

-- Insert loan data
INSERT INTO LOAN
(
    LOAN_ID,
    CUSTOMER_ID,
    LOAN_TYPE,
    LOAN_AMOUNT,
    INTEREST_RATE,
    LOAN_START_DATE,
    LOAN_END_DATE,
    LOAN_STATUS
)
VALUES
('L001', 'C001', 'Home Loan',
 5000000, 8.50, '2025-01-01', '2035-01-01', 'ACTIVE'),
('L002', 'C002', 'Personal Loan',
 500000, 11.00, '2025-03-15', '2030-03-15', 'ACTIVE'),
('L003', 'C003', 'Car Loan',
 800000, 9.00, '2024-06-01', '2029-06-01', 'ACTIVE'),
('L004', 'C004', 'Education Loan',
 700000, 7.50, '2023-07-01', '2028-07-01', 'CLOSED'),
('L005', 'C005', 'Home Loan',
 3500000, 8.25, '2025-02-01', '2035-02-01', 'ACTIVE');
 
-- Insert Fixed Deposit data
INSERT INTO FD
(
    FD_ID,
    CUSTOMER_ID,
    FD_AMOUNT,
    INTEREST_RATE,
    FD_START_DATE,
    FD_MATURITY_DATE,
    FD_TENURE_MONTHS,
    FD_STATUS
)
VALUES
('F001', 'C001',
 200000, 7.00, '2025-01-01', '2027-01-01', 24, 'ACTIVE'),
('F002', 'C002',
 300000, 6.75, '2025-02-15', '2028-02-15', 36, 'ACTIVE'),
('F003', 'C003',
 150000, 7.25, '2024-06-01', '2026-06-01', 24, 'MATURED'),
('F004', 'C004',
 500000, 7.00, '2025-04-01', '2027-04-01', 24, 'ACTIVE'),
('F005', 'C005',
 250000, 6.50, '2025-05-01', '2026-05-01', 12, 'MATURED');
 
-- Verify customer data
SELECT *
FROM CUSTOMER;

-- Verify loan data
SELECT *
FROM LOAN;

-- Verify FD data
SELECT *
FROM FD;



