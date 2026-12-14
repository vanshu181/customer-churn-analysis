-- =============================================================
-- Customer Churn Analysis (PostgreSQL)
-- Dataset: Telco Customer Churn (7,043 customers)
-- =============================================================

-- -------------------------------------------------------------
-- Setup: tables
-- Run once, then import the CSV files made by clean_data.py
-- -------------------------------------------------------------
CREATE TABLE IF NOT EXISTS customers (
  customerid text PRIMARY KEY, gender text, seniorcitizen int,
  partner text, dependents text, tenure int, churn_flag int
);

CREATE TABLE IF NOT EXISTS services (
  customerid text PRIMARY KEY, phoneservice text, internetservice text,
  onlinesecurity text, techsupport text, streamingtv text
);

CREATE TABLE IF NOT EXISTS billing (
  customerid text PRIMARY KEY, contract text, paperlessbilling text,
  paymentmethod text, monthlycharges numeric, totalcharges numeric
);

-- -------------------------------------------------------------
-- Combined view (also used by Power BI)
-- -------------------------------------------------------------
CREATE OR REPLACE VIEW churn_view AS
SELECT c.*,
       s.phoneservice, s.internetservice, s.onlinesecurity,
       s.techsupport, s.streamingtv,
       b.contract, b.paperlessbilling, b.paymentmethod,
       b.monthlycharges, b.totalcharges,
       CASE WHEN c.tenure <= 12 THEN '0-1 year'
            WHEN c.tenure <= 24 THEN '1-2 years'
            WHEN c.tenure <= 48 THEN '2-4 years'
            ELSE '4+ years' END AS tenure_group,
       CASE WHEN c.tenure <= 12 THEN 1
            WHEN c.tenure <= 24 THEN 2
            WHEN c.tenure <= 48 THEN 3
            ELSE 4 END AS tenure_order
FROM customers c
JOIN services s USING (customerid)
JOIN billing b USING (customerid);

-- -------------------------------------------------------------
-- Q1. What is the overall churn rate?
-- Result: 1,869 of 7,043 customers left (26.5%)
-- -------------------------------------------------------------
SELECT COUNT(*) AS customers,
       SUM(churn_flag) AS churned,
       ROUND(AVG(churn_flag) * 100, 1) AS churn_pct
FROM churn_view;

-- -------------------------------------------------------------
-- Q2. Which contract type loses the most customers?
-- Result: Month-to-month 42.7%, One year 11.3%, Two year 2.8%
-- -------------------------------------------------------------
SELECT contract, COUNT(*) AS customers,
       ROUND(AVG(churn_flag) * 100, 1) AS churn_pct
FROM churn_view
GROUP BY contract
ORDER BY churn_pct DESC;

-- -------------------------------------------------------------
-- Q3. At what stage do customers leave?
-- Result: 0-1 year 47.4%, 1-2 years 28.7%,
--         2-4 years 20.4%, 4+ years 9.5%
-- -------------------------------------------------------------
SELECT tenure_group,
       ROUND(AVG(churn_flag) * 100, 1) AS churn_pct
FROM churn_view
GROUP BY tenure_group, tenure_order
ORDER BY tenure_order;

-- -------------------------------------------------------------
-- Q4. How much monthly revenue is lost, by internet service?
-- Result: Fiber optic 114,300.05, DSL 22,529.20, No 2,301.60
-- -------------------------------------------------------------
SELECT internetservice,
       ROUND(SUM(monthlycharges), 2) AS monthly_revenue_lost
FROM churn_view
WHERE churn_flag = 1
GROUP BY internetservice
ORDER BY monthly_revenue_lost DESC;

-- -------------------------------------------------------------
-- Q5. Which payment method is riskiest within each contract?
-- Result: Electronic check ranks first
--         (53.7% among month-to-month customers)
-- -------------------------------------------------------------
WITH rates AS (
  SELECT contract, paymentmethod,
         ROUND(AVG(churn_flag) * 100, 1) AS churn_pct
  FROM churn_view
  GROUP BY contract, paymentmethod
)
SELECT *,
       RANK() OVER (PARTITION BY contract ORDER BY churn_pct DESC) AS risk_rank
FROM rates
ORDER BY contract, risk_rank;

-- -------------------------------------------------------------
-- Q6. Which current customers should be contacted first?
-- New, month-to-month, no tech support, highest bills
-- -------------------------------------------------------------
SELECT customerid, tenure, monthlycharges, paymentmethod
FROM churn_view
WHERE churn_flag = 0
  AND contract = 'Month-to-month'
  AND tenure <= 12
  AND techsupport = 'No'
ORDER BY monthlycharges DESC
LIMIT 50;