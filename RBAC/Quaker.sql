-- =========================================================
-- WARNER BANK - FD DATA ANALYST WORKSHEET
-- USER      : QUAKER
-- ROLE      : FD_DATA_ANALYST
-- WAREHOUSE : DATA_ANALYST_WH
-- PURPOSE   : Analyze FD data from the TRANSFORM layer
-- =========================================================

-- =========================================================
-- ACCESS FD DATA
-- QUAKER HAS READ-ONLY ACCESS TO FD_INFO
-- =========================================================

SELECT *
FROM WARNER_BANK_DB.TRANSFORM.FD_INFO;

-- =========================================================
-- TEST: QUAKER CANNOT MODIFY FD_INFO
-- =========================================================

-- INSERT test
-- Expected result: FAIL

INSERT INTO WARNER_BANK_DB.TRANSFORM.FD_INFO
(
    CUSTOMER_ID,
    CUSTOMER_NAME,
    FD_ID,
    FD_AMOUNT,
    INTEREST_RATE,
    FD_START_DATE,
    FD_MATURITY_DATE,
    FD_TENURE_MONTHS,
    COMPOUND_INTEREST,
    MATURITY_AMOUNT,
    FD_STATUS
)
VALUES
(
    'TEST001',
    'Test Customer',
    'TEST001',
    100000,
    7.00,
    '2026-01-01',
    '2028-01-01',
    24,
    14997.00,
    114997.00,
    'TEST'
);
