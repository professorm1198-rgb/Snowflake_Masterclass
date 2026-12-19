-- =========================================================
-- WARNER BANK - DATA ENGINEER WORKSHEET
-- USER      : TOM
-- ROLE      : DATA_ENGINEER
-- WAREHOUSE : DATA_ENGINEER_WH
-- PURPOSE   : Transform SOURCE data into business-ready data
-- =========================================================

-- =========================================================
-- READ SOURCE DATA
-- TOM CAN READ SOURCE DATA
-- TOM CANNOT CHANGE SOURCE DATA
-- =========================================================

SELECT *
FROM WARNER_BANK_DB.SOURCE.CUSTOMER;

SELECT *
FROM WARNER_BANK_DB.SOURCE.LOAN;

SELECT *
FROM WARNER_BANK_DB.SOURCE.FD;

-- =========================================================
-- SOURCE ACCESS TEST
-- TOM CAN READ SOURCE
-- TOM CANNOT INSERT, UPDATE, DELETE OR DROP
-- =========================================================

-- TOM cannot INSERT into SOURCE
-- Expected result: FAIL

INSERT INTO WARNER_BANK_DB.SOURCE.CUSTOMER
VALUES (
    'TEST001',
    'Test Customer',
    '1995-01-01',
    'Male',
    'Test City',
    'test@gmail.com',
    '0000000000'
);


-- TOM cannot UPDATE SOURCE
-- Expected result: FAIL

UPDATE WARNER_BANK_DB.SOURCE.CUSTOMER
SET FULL_NAME = 'Changed Name'
WHERE CUSTOMER_ID = 'C001';


-- TOM cannot DELETE from SOURCE
-- Expected result: FAIL

DELETE FROM WARNER_BANK_DB.SOURCE.CUSTOMER
WHERE CUSTOMER_ID = 'C001';


-- TOM cannot DROP SOURCE table
-- Expected result: FAIL

DROP TABLE WARNER_BANK_DB.SOURCE.CUSTOMER;


-- =========================================================
-- CREATE LOAN TRANSFORMED TABLE
-- =========================================================

CREATE OR REPLACE TRANSIENT TABLE LOAN_INFO AS
SELECT
    c.CUSTOMER_ID,
    c.FULL_NAME AS CUSTOMER_NAME,
    l.LOAN_ID,
    l.LOAN_TYPE,
    l.LOAN_AMOUNT,
    l.INTEREST_RATE,
    l.LOAN_START_DATE,
    l.LOAN_END_DATE,
    DATEDIFF(
        MONTH,
        l.LOAN_START_DATE,
        l.LOAN_END_DATE
    ) / 12.0 AS LOAN_TENURE_YEARS,
    l.LOAN_AMOUNT *
    (
        POWER(
            1 + (l.INTEREST_RATE / 100) / 12,
            12 * (
                DATEDIFF(
                    MONTH,
                    l.LOAN_START_DATE,
                    l.LOAN_END_DATE
                ) / 12.0
            )
        ) - 1
    ) AS COMPOUND_INTEREST,
    l.LOAN_AMOUNT +
    (
        l.LOAN_AMOUNT *
        (
            POWER(
                1 + (l.INTEREST_RATE / 100) / 12,
                12 * (
                    DATEDIFF(
                        MONTH,
                        l.LOAN_START_DATE,
                        l.LOAN_END_DATE
                    ) / 12.0
                )
            ) - 1
        )
    ) AS TOTAL_AMOUNT,
    l.LOAN_STATUS
FROM WARNER_BANK_DB.SOURCE.CUSTOMER c
JOIN WARNER_BANK_DB.SOURCE.LOAN l
ON c.CUSTOMER_ID = l.CUSTOMER_ID;


-- =========================================================
-- CREATE FD TRANSFORMED TABLE
-- =========================================================

CREATE OR REPLACE TRANSIENT TABLE FD_INFO AS
SELECT
    c.CUSTOMER_ID,
    c.FULL_NAME AS CUSTOMER_NAME,
    f.FD_ID,
    f.FD_AMOUNT,
    f.INTEREST_RATE,
    f.FD_START_DATE,
    f.FD_MATURITY_DATE,
    f.FD_TENURE_MONTHS,
    f.FD_AMOUNT *
    (
        POWER(
            1 + (f.INTEREST_RATE / 100) / 4,
            4 * (f.FD_TENURE_MONTHS / 12.0)
        ) - 1
    ) AS COMPOUND_INTEREST,
    f.FD_AMOUNT +
    (
        f.FD_AMOUNT *
        (
            POWER(
                1 + (f.INTEREST_RATE / 100) / 4,
                4 * (f.FD_TENURE_MONTHS / 12.0)
            ) - 1
        )
    ) AS MATURITY_AMOUNT,
    f.FD_STATUS
FROM WARNER_BANK_DB.SOURCE.CUSTOMER c
JOIN WARNER_BANK_DB.SOURCE.FD f
ON c.CUSTOMER_ID = f.CUSTOMER_ID;


-- =========================================================
-- VERIFY TRANSFORMED DATA
-- =========================================================

SELECT *
FROM LOAN_INFO;

SELECT *
FROM FD_INFO;


-- =========================================================
-- VERIFY IMPORTANT COLUMNS
-- =========================================================

SELECT
    CUSTOMER_ID,
    CUSTOMER_NAME,
    LOAN_ID,
    LOAN_TYPE,
    LOAN_AMOUNT,
    INTEREST_RATE,
    LOAN_TENURE_YEARS,
    COMPOUND_INTEREST,
    TOTAL_AMOUNT,
    LOAN_STATUS
FROM LOAN_INFO;

SELECT
    CUSTOMER_ID,
    CUSTOMER_NAME,
    FD_ID,
    FD_AMOUNT,
    INTEREST_RATE,
    FD_TENURE_MONTHS,
    COMPOUND_INTEREST,
    MATURITY_AMOUNT,
    FD_STATUS
FROM FD_INFO;

