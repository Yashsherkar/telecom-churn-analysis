-- =====================================================================
-- Telecom Customer Churn Analysis (SQL)
-- Dataset: IBM Telco Customer Churn (Telco-Customer-Churn.csv, 7,043 rows)
-- Works in MySQL, PostgreSQL and SQLite (plain SQL, no special functions)
-- =====================================================================

-- 1. CREATE TABLE ------------------------------------------------------
-- Import the CSV into this table (MySQL Workbench: right-click the table >
-- Table Data Import Wizard; PostgreSQL pgAdmin: Import/Export Data).
-- TotalCharges is TEXT on purpose: 11 rows are blank in the raw file.
CREATE TABLE telco_raw (
    customerID        VARCHAR(20),
    gender            VARCHAR(10),
    SeniorCitizen     INT,
    Partner           VARCHAR(5),
    Dependents        VARCHAR(5),
    tenure            INT,
    PhoneService      VARCHAR(5),
    MultipleLines     VARCHAR(30),
    InternetService   VARCHAR(20),
    OnlineSecurity    VARCHAR(30),
    OnlineBackup      VARCHAR(30),
    DeviceProtection  VARCHAR(30),
    TechSupport       VARCHAR(30),
    StreamingTV       VARCHAR(30),
    StreamingMovies   VARCHAR(30),
    Contract          VARCHAR(20),
    PaperlessBilling  VARCHAR(5),
    PaymentMethod     VARCHAR(40),
    MonthlyCharges    DECIMAL(8,2),
    TotalCharges      VARCHAR(20),
    Churn             VARCHAR(5)
);

-- 2. DATA CHECKS ---------------------------------------------------------
SELECT COUNT(*) AS total_rows FROM telco_raw;                      -- expect 7043
SELECT COUNT(*) AS duplicate_ids FROM
  (SELECT customerID FROM telco_raw GROUP BY customerID HAVING COUNT(*) > 1) d;   -- expect 0
SELECT COUNT(*) AS blank_total_charges FROM telco_raw
WHERE TRIM(TotalCharges) = '';                                      -- expect 11 (all brand-new customers, tenure = 0)

-- 3. CLEAN VIEW ----------------------------------------------------------
-- Blank TotalCharges -> 0 (they are new customers who have not been billed yet).
-- Adds a tenure band and a 0/1 churn flag to make later queries simple.
CREATE VIEW churn_clean AS
SELECT
    customerID,
    Contract,
    tenure,
    CASE WHEN tenure <= 12 THEN '1. 0-12 months'
         WHEN tenure <= 24 THEN '2. 13-24 months'
         WHEN tenure <= 48 THEN '3. 25-48 months'
         ELSE '4. 49-72 months' END AS tenure_band,
    PaymentMethod,
    InternetService,
    TechSupport,
    MonthlyCharges,
    CASE WHEN TRIM(TotalCharges) = '' THEN 0 ELSE CAST(TotalCharges AS DECIMAL(10,2)) END AS TotalCharges,
    Churn,
    CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END AS churn_flag
FROM telco_raw;

-- 4. BUSINESS QUESTIONS --------------------------------------------------

-- Q1. What is the overall churn rate?
SELECT COUNT(*) AS customers,
       SUM(churn_flag) AS churned,
       ROUND(100.0 * SUM(churn_flag) / COUNT(*), 1) AS churn_rate_pct
FROM churn_clean;

-- Q2. How much annual revenue do we lose to churn?
SELECT ROUND(SUM(MonthlyCharges) * 12, 0) AS annual_revenue_lost
FROM churn_clean WHERE churn_flag = 1;

-- Q3. Which contract type churns most?
SELECT Contract,
       COUNT(*) AS customers,
       SUM(churn_flag) AS churned,
       ROUND(100.0 * SUM(churn_flag) / COUNT(*), 1) AS churn_rate_pct
FROM churn_clean GROUP BY Contract ORDER BY churn_rate_pct DESC;

-- Q4. How does churn change with customer tenure?
SELECT tenure_band,
       COUNT(*) AS customers,
       ROUND(100.0 * SUM(churn_flag) / COUNT(*), 1) AS churn_rate_pct
FROM churn_clean GROUP BY tenure_band ORDER BY tenure_band;

-- Q5. Which payment method has the highest churn?
SELECT PaymentMethod,
       COUNT(*) AS customers,
       ROUND(100.0 * SUM(churn_flag) / COUNT(*), 1) AS churn_rate_pct
FROM churn_clean GROUP BY PaymentMethod ORDER BY churn_rate_pct DESC;

-- Q6. Fiber vs DSL vs no internet?
SELECT InternetService,
       COUNT(*) AS customers,
       ROUND(100.0 * SUM(churn_flag) / COUNT(*), 1) AS churn_rate_pct
FROM churn_clean GROUP BY InternetService ORDER BY churn_rate_pct DESC;

-- Q7. Does tech support reduce churn (internet customers only)?
SELECT TechSupport,
       COUNT(*) AS customers,
       ROUND(100.0 * SUM(churn_flag) / COUNT(*), 1) AS churn_rate_pct
FROM churn_clean WHERE InternetService <> 'No'
GROUP BY TechSupport;

-- Q8. Highest-risk combination: contract x tenure band (min 100 customers)
SELECT Contract, tenure_band,
       COUNT(*) AS customers,
       ROUND(100.0 * SUM(churn_flag) / COUNT(*), 1) AS churn_rate_pct
FROM churn_clean
GROUP BY Contract, tenure_band
HAVING COUNT(*) >= 100
ORDER BY churn_rate_pct DESC;

-- Q9. How much revenue is at stake in the riskiest group?
-- (month-to-month customers in their first 12 months who churned)
SELECT COUNT(*) AS churned_customers,
       ROUND(SUM(MonthlyCharges) * 12, 0) AS annual_revenue_lost
FROM churn_clean
WHERE Contract = 'Month-to-month' AND tenure <= 12 AND churn_flag = 1;
