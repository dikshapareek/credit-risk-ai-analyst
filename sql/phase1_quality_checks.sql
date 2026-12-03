-- Phase 1: quality checks on the cleaned loan data
-- Table: loans (99,948 individual-applicant loans, finished loans issued 2013 to 2015)
-- Run in DuckDB inside the Phase 1 notebook (python/phase1_data_prep.ipynb)

-- 1. Portfolio overview (expected: 99,948 loans, 18.64% default, 1,458,947,300 dollars funded)
SELECT COUNT(*) AS loans,
       ROUND(100.0 * AVG(is_default), 2) AS default_pct,
       ROUND(SUM(funded_amnt), 0) AS funded_usd
FROM loans;

-- 2. Default rate by grade (expected: A 5.26% rising to G 47.26%)
SELECT grade,
       COUNT(*) AS loans,
       ROUND(100.0 * AVG(is_default), 2) AS default_pct
FROM loans
GROUP BY grade
ORDER BY grade;

-- 3. Default rate by issue year and term (expected: 60-month rates look too high because
--    only finished loans are in the sample; compare vintages on 36-month loans only)
SELECT issue_year, term_months,
       COUNT(*) AS loans,
       ROUND(100.0 * AVG(is_default), 1) AS default_pct
FROM loans
GROUP BY issue_year, term_months
ORDER BY issue_year, term_months;

-- 4. Missing values and quality flags
--    (expected: 5,416 / 39 / 107 / 426 / 42 / 30)
SELECT SUM(CASE WHEN emp_length_years IS NULL THEN 1 ELSE 0 END) AS missing_emp_length,
       SUM(CASE WHEN revol_util IS NULL THEN 1 ELSE 0 END) AS missing_revol_util,
       SUM(income_outlier) AS income_outliers,
       SUM(revol_util_over_100) AS util_over_100,
       SUM(dti_zero) AS dti_zero,
       SUM(rate_anomaly) AS rate_anomalies
FROM loans;
