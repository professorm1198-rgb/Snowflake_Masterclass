-- =========================================================
-- WARNER BANK - LOAN DATA ANALYST WORKSHEET
-- USER      : JERRY
-- ROLE      : LOAN_DATA_ANALYST
-- WAREHOUSE : DATA_ANALYST_WH
-- PURPOSE   : Analyze loan data from the TRANSFORM layer
-- =========================================================

-- =========================================================
-- ACCESS LOAN DATA
-- JERRY HAS READ-ONLY ACCESS TO LOAN_INFO
-- =========================================================

SELECT *
FROM WARNER_BANK_DB.TRANSFORM.LOAN_INFO;

-- =========================================================
-- TEST: JERRY CANNOT MODIFY LOAN_INFO
-- =========================================================

-- INSERT test
-- Expected result: FAIL

INSERT INTO WARNER_BANK_DB.TRANSFORM.LOAN_INFO
(
    CUSTOMER_ID,
    CUSTOMER_NAME,
    LOAN_ID,
    LOAN_TYPE,
    LOAN_AMOUNT,
    INTEREST_RATE,
    LOAN_START_DATE,
    LOAN_END_DATE,
    LOAN_TENURE_YEARS,
    COMPOUND_INTEREST,
    TOTAL_AMOUNT,
    LOAN_STATUS
)
VALUES
(
    'TEST001',
    'Test Customer',
    'TEST001',
    'Test Loan',
    100000,
    8.00,
    '2026-01-01',
    '2031-01-01',
    5,
    48990.00,
    148990.00,
    'TEST'
);



