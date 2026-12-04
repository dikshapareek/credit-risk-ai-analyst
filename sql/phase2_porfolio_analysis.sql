
-- Phase 2A: Portfolio risk analysis

-- PORTFOLIO OVERVIEW

-- Portfolio overview
-- Expected: loans 99948 | funded_usd 1458947300.0 | avg_loan_usd 14597.0 | avg_int_rate_pct 13.16 | default_pct 18.64 | default_pct_by_amount 19.9
SELECT COUNT(*) AS loans,
       ROUND(SUM(funded_amnt), 0) AS funded_usd,
       ROUND(AVG(funded_amnt), 0) AS avg_loan_usd,
       ROUND(AVG(int_rate), 2) AS avg_int_rate_pct,
       ROUND(100.0 * AVG(is_default), 2) AS default_pct,
       ROUND(100.0 * SUM(CASE WHEN is_default = 1 THEN funded_amnt END) / SUM(funded_amnt), 2) AS default_pct_by_amount
FROM loans;

-- RISK AND PRICE BY GRADE

-- Default rate and interest rate by grade
-- Expected (grade | loans | pct_of_loans | avg_int_rate | default_pct):
--   A | 17234 | 17.2 |  7.19 |  5.26
--   B | 28772 | 28.8 | 10.73 | 11.74
--   C | 27513 | 27.5 | 13.97 | 20.66
--   D | 15771 | 15.8 | 17.22 | 28.37
--   E |  7544 |  7.5 | 20.04 | 37.09
--   F |  2566 |  2.6 | 23.94 | 43.88
--   G |   548 |  0.5 | 26.23 | 47.26
SELECT grade,
       COUNT(*) AS loans,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_loans,
       ROUND(AVG(int_rate), 2) AS avg_int_rate,
       ROUND(100.0 * AVG(is_default), 2) AS default_pct
FROM loans
GROUP BY grade
ORDER BY grade;

-- Default rate by grade, 36-month loans only (optional)
-- Expected default_pct: A 5.21 | B 10.93 | C 17.99 | D 23.52 | E 29.5 | F 32.49 | G 40.82
SELECT grade,
       COUNT(*) AS loans,
       ROUND(100.0 * AVG(is_default), 2) AS default_pct
FROM loans
WHERE term_months = 36
GROUP BY grade
ORDER BY grade;

-- WHAT DRIVES DEFAULT

-- Default rate by purpose (groups with at least 500 loans)
-- Expected, highest first (purpose | loans | default_pct):
--   small_business 912 24.45 | moving 526 22.43 | medical 950 21.37 | debt_consolidation 59660 19.83
--   other 4638 19.38 | major_purchase 1756 17.65 | home_improvement 5745 16.87
--   vacation 524 16.79 | credit_card 23941 15.76 | car 817 13.1
SELECT purpose, COUNT(*) AS loans, ROUND(100.0 * AVG(is_default), 2) AS default_pct
FROM loans
GROUP BY purpose
HAVING COUNT(*) >= 500
ORDER BY default_pct DESC;

-- Default rate by home ownership
-- Expected: MORTGAGE 49831 16.41 | RENT 39985 21.39 | OWN 10131 18.71 | OTHER 1 0.0 (ignore OTHER, one loan)
SELECT home_ownership, COUNT(*) AS loans, ROUND(100.0 * AVG(is_default), 2) AS default_pct
FROM loans
GROUP BY home_ownership
ORDER BY loans DESC;

--  Default rate by income verification
-- Expected: Not Verified 28316 13.32 | Source Verified 39080 20.27 | Verified 32552 21.29
-- Note: verified borrowers default MORE. Likely selection, the lender verified riskier applications.
SELECT verification_status, COUNT(*) AS loans, ROUND(100.0 * AVG(is_default), 2) AS default_pct
FROM loans
GROUP BY verification_status
ORDER BY default_pct;

--  Default rate by debt-to-income band
-- Expected: 1: under 10 -> 17349 13.26 | 2: 10 to 20 -> 42065 16.7 | 3: 20 to 30 -> 31058 21.49 | 4: 30 and above -> 9476 27.73
SELECT CASE WHEN dti < 10 THEN '1: under 10'
            WHEN dti < 20 THEN '2: 10 to 20'
            WHEN dti < 30 THEN '3: 20 to 30'
            ELSE '4: 30 and above' END AS dti_band,
       COUNT(*) AS loans,
       ROUND(100.0 * AVG(is_default), 2) AS default_pct
FROM loans
GROUP BY dti_band
ORDER BY dti_band;

-- Default rate by credit score band
-- Expected: 660 to 679 -> 36181 23.15 | 680 to 699 -> 27969 19.64 | 700 to 719 -> 18234 15.81
--           720 to 749 -> 11366 12.64 | 750 and above -> 6198 7.08
SELECT CASE WHEN fico_mid < 680 THEN '1: 660 to 679'
            WHEN fico_mid < 700 THEN '2: 680 to 699'
            WHEN fico_mid < 720 THEN '3: 700 to 719'
            WHEN fico_mid < 750 THEN '4: 720 to 749'
            ELSE '5: 750 and above' END AS fico_band,
       COUNT(*) AS loans,
       ROUND(100.0 * AVG(is_default), 2) AS default_pct
FROM loans
GROUP BY fico_band
ORDER BY fico_band;

-- Default rate by income band
-- Expected: under 40k -> 15572 22.05 | 40k to 60k -> 27111 20.78 | 60k to 90k -> 31242 18.4
--           90k to 150k -> 20104 15.03 | 150k and above -> 5919 13.35
SELECT CASE WHEN annual_inc < 40000 THEN '1: under 40k'
            WHEN annual_inc < 60000 THEN '2: 40k to 60k'
            WHEN annual_inc < 90000 THEN '3: 60k to 90k'
            WHEN annual_inc < 150000 THEN '4: 90k to 150k'
            ELSE '5: 150k and above' END AS income_band,
       COUNT(*) AS loans,
       ROUND(100.0 * AVG(is_default), 2) AS default_pct
FROM loans
GROUP BY income_band
ORDER BY income_band;

-- TERM AND VINTAGE

-- Default rate by term, 2013 loans only (fair comparison)
-- Expected: 36 months -> 13593 loans 12.76 | 60 months -> 4728 loans 25.11
-- Note: across the whole sample the 60-month rate is 32.25, which is inflated.
SELECT term_months, COUNT(*) AS loans, ROUND(100.0 * AVG(is_default), 2) AS default_pct
FROM loans
WHERE issue_year = 2013
GROUP BY term_months
ORDER BY term_months;

-- Default rate by issue year, 36-month loans only
-- Expected: 2013 -> 13593 12.76 | 2014 -> 22271 13.59 | 2015 -> 38548 14.6
SELECT issue_year, COUNT(*) AS loans, ROUND(100.0 * AVG(is_default), 2) AS default_pct
FROM loans
WHERE term_months = 36
GROUP BY issue_year
ORDER BY issue_year;

-- Default rate by issue quarter, 36-month loans only
-- Expected default_pct: 2013Q1 12.02 | 2013Q2 13.5 | 2013Q3 12.21 | 2013Q4 13.09
--   2014Q1 12.99 | 2014Q2 13.19 | 2014Q3 13.14 | 2014Q4 14.65
--   2015Q1 14.37 | 2015Q2 15.19 | 2015Q3 14.69 | 2015Q4 14.26
SELECT issue_quarter, COUNT(*) AS loans, ROUND(100.0 * AVG(is_default), 2) AS default_pct
FROM loans
WHERE term_months = 36
GROUP BY issue_quarter
ORDER BY issue_quarter;

-- Was loan quality getting worse? Grade mix and interest rate by year, 36-month loans
-- Expected (year | pct_grade_AB | pct_grade_DEFG | avg_rate): 2013 56.8 18.9 13.4 | 2014 54.4 18.7 12.47 | 2015 57.5 15.8 11.27
-- Reading: default rates rose from 12.8 to 14.6 although the grade mix did not worsen and rates fell.
SELECT issue_year,
       ROUND(100.0 * AVG(CASE WHEN grade IN ('A', 'B') THEN 1.0 ELSE 0 END), 1) AS pct_grade_AB,
       ROUND(100.0 * AVG(CASE WHEN grade IN ('D', 'E', 'F', 'G') THEN 1.0 ELSE 0 END), 1) AS pct_grade_DEFG,
       ROUND(AVG(int_rate), 2) AS avg_rate
FROM loans
WHERE term_months = 36
GROUP BY issue_year
ORDER BY issue_year;

-- GEOGRAPHY AND CONCENTRATION

-- States with the highest default rate (at least 1,000 loans)
-- Expected: LA 1196 22.66 | AL 1262 22.42 | NV 1396 20.99 | MO 1600 20.69 | IN 1678 20.38
-- Change DESC to ASC for the lowest: OR 12.4 | CO 15.1 | WI 15.6 | CT 16.02 | SC 16.05
SELECT addr_state, COUNT(*) AS loans, ROUND(100.0 * AVG(is_default), 2) AS default_pct
FROM loans
GROUP BY addr_state
HAVING COUNT(*) >= 1000
ORDER BY default_pct DESC
LIMIT 5;

-- Top 5 states by amount funded
-- Expected: CA 213557925.0 (14.6%) | TX 124869275.0 (8.6%) | NY 116172400.0 (8.0%) | FL 94734425.0 (6.5%) | IL 58817500.0 (4.0%)
SELECT addr_state,
       ROUND(SUM(funded_amnt), 0) AS funded_usd,
       ROUND(100.0 * SUM(funded_amnt) / (SELECT SUM(funded_amnt) FROM loans), 1) AS pct_of_funded
FROM loans
GROUP BY addr_state
ORDER BY funded_usd DESC
LIMIT 5;

-- Top 3 purposes by amount funded
-- Expected: debt_consolidation 62.0 | credit_card 24.8 | home_improvement 5.6
-- Reading: debt consolidation and credit card loans are 86.8% of the money lent.
SELECT purpose,
       ROUND(100.0 * SUM(funded_amnt) / (SELECT SUM(funded_amnt) FROM loans), 1) AS pct_of_funded
FROM loans
GROUP BY purpose
ORDER BY pct_of_funded DESC
LIMIT 3;

-- LOSSES: PD, EAD, LGD, NET LOSS
-- PD  = share of loan dollars that defaulted
-- EAD = principal still owed at default = funded_amnt - total_rec_prncp
-- LGD = 1 - recoveries / EAD
-- Net loss = EAD - recoveries. Identity: net loss rate = PD x EAD share x LGD

-- Loss summary for the whole portfolio
-- Expected: pd_amount_pct 19.9 | ead_pct_of_defaulted 66.91 | lgd_pct 87.57 | net_loss_rate_pct 11.661
--           ead_usd 194276629.0 | recoveries_usd 24148374.0 | net_loss_usd 170128255.0
-- Identity check: 0.199 x 0.6691 x 0.8757 = 0.1166
SELECT ROUND(100.0 * SUM(CASE WHEN is_default = 1 THEN funded_amnt END) / SUM(funded_amnt), 2) AS pd_amount_pct,
       ROUND(100.0 * SUM(CASE WHEN is_default = 1 THEN funded_amnt - total_rec_prncp END)
             / SUM(CASE WHEN is_default = 1 THEN funded_amnt END), 2) AS ead_pct_of_defaulted,
       ROUND(100.0 * (1 - SUM(CASE WHEN is_default = 1 THEN recoveries END)
             / SUM(CASE WHEN is_default = 1 THEN funded_amnt - total_rec_prncp END)), 2) AS lgd_pct,
       ROUND(100.0 * SUM(CASE WHEN is_default = 1 THEN funded_amnt - total_rec_prncp - recoveries END)
             / SUM(funded_amnt), 3) AS net_loss_rate_pct,
       ROUND(SUM(CASE WHEN is_default = 1 THEN funded_amnt - total_rec_prncp END), 0) AS ead_usd,
       ROUND(SUM(CASE WHEN is_default = 1 THEN recoveries END), 0) AS recoveries_usd,
       ROUND(SUM(CASE WHEN is_default = 1 THEN funded_amnt - total_rec_prncp - recoveries END), 0) AS net_loss_usd
FROM loans;

-- Loss measures by grade
-- Expected (grade | pd_count_pct | pd_amount_pct | ead_pct | lgd_pct | net_loss_rate_pct):
--   A |  5.26 |  5.11 | 50.9 | 86.8 |  2.26
--   B | 11.74 | 11.94 | 57.5 | 87.4 |  6.0
--   C | 20.66 | 21.29 | 63.8 | 87.5 | 11.89
--   D | 28.37 | 29.97 | 68.9 | 87.5 | 18.08
--   E | 37.09 | 37.98 | 74.8 | 88.3 | 25.1
--   F | 43.88 | 45.29 | 79.7 | 86.9 | 31.34
--   G | 47.26 | 47.18 | 82.7 | 86.9 | 33.9
-- Reading: LGD is almost the same for every grade; riskier grades lose more because PD and EAD are higher.
SELECT grade,
       ROUND(100.0 * AVG(is_default), 2) AS pd_count_pct,
       ROUND(100.0 * SUM(CASE WHEN is_default = 1 THEN funded_amnt END) / SUM(funded_amnt), 2) AS pd_amount_pct,
       ROUND(100.0 * SUM(CASE WHEN is_default = 1 THEN funded_amnt - total_rec_prncp END)
             / SUM(CASE WHEN is_default = 1 THEN funded_amnt END), 1) AS ead_pct,
       ROUND(100.0 * (1 - SUM(CASE WHEN is_default = 1 THEN recoveries END)
             / SUM(CASE WHEN is_default = 1 THEN funded_amnt - total_rec_prncp END)), 1) AS lgd_pct,
       ROUND(100.0 * SUM(CASE WHEN is_default = 1 THEN funded_amnt - total_rec_prncp - recoveries END)
             / SUM(funded_amnt), 2) AS net_loss_rate_pct
FROM loans
GROUP BY grade
ORDER BY grade;
