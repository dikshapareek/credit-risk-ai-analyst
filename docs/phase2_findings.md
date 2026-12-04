# Phase 2 Findings: Portfolio Risk Analysis

Analysis of 99,948 finished loans issued 2013 to 2015 (Lending Club accepted loans, random sample, individual applicants only). Amounts are in US dollars. A loan is counted as a default when its status is Charged Off. Queries are in [sql/phase2_portfolio_analysis.sql](../sql/phase2_portfolio_analysis.sql).

## Portfolio at a glance

| Measure | Value |
|---|---|
| Loans | 99,948 |
| Amount funded | 1,458,947,300 USD |
| Average loan | 14,597 USD |
| Average interest rate | 13.16% |
| Default rate (share of loans) | 18.64% |
| Default rate (share of dollars) | 19.90% |

Defaulted loans were slightly larger than average, so a bigger share of the money was at risk than the share of loans suggests.

## Key findings

### 1. The lender's grading ranks risk correctly
Default rates rise at every step from grade A to G, and interest rates rise with them.

| Grade | Loans | Average interest rate | Default rate |
|---|---|---|---|
| A | 17,234 | 7.19% | 5.26% |
| B | 28,772 | 10.73% | 11.74% |
| C | 27,513 | 13.97% | 20.66% |
| D | 15,771 | 17.22% | 28.37% |
| E | 7,544 | 20.04% | 37.09% |
| F | 2,566 | 23.94% | 43.88% |
| G | 548 | 26.23% | 47.26% |

Grades A to C make up 73.5% of loans.

### 2. Borrower strength drives default
- **Credit score:** the default rate falls from 23.15% (score 660 to 679) to 7.08% (750 and above).
- **Debt-to-income:** it rises from 13.26% (under 10) to 27.73% (30 and above).
- **Income:** it falls from 22.05% (under 40,000) to 13.35% (150,000 and above).
- **Purpose:** small business loans default most (24.45%) and car loans least (13.10%). Debt consolidation, the largest group at 59,660 loans, is at 19.83%.
- **Home ownership:** renters default more (21.39%) than borrowers with a mortgage (16.41%).

### 3. Income verification is a warning sign, not a safeguard
Verified borrowers default more (21.29%) than unverified ones (13.32%). The most likely reason is selection: the lender probably verified the riskier or larger applications. Verification here marks risk; it does not cause it.

### 4. Losses are about 11.7% of the amount lent
| Measure | Value |
|---|---|
| Probability of default (by dollars) | 19.90% |
| Exposure at default (EAD), share of defaulted loan amounts | 66.91% |
| Loss given default (LGD) | 87.57% |
| Net loss rate (share of all dollars lent) | 11.66% |
| EAD | 194,276,629 USD |
| Recoveries | 24,148,374 USD |
| Net loss | 170,128,255 USD |

The three drivers reconcile with the directly measured loss: 0.199 x 0.6691 x 0.8757 = 0.1166. When a loan defaulted, about two thirds of its original amount was still owed, and the lender recovered only about 12 cents on each dollar.

### 5. Riskier grades lose more because they default more often and earlier, not because recoveries are worse
LGD is almost the same in every grade (86.8% to 88.3%). The net loss rate rises from 2.26% (grade A) to 33.90% (grade G) because the default rate and the exposure at default both rise with the grade (EAD from 50.9% to 82.7%).

| Grade | Default rate | EAD share | LGD | Net loss rate |
|---|---|---|---|---|
| A | 5.26% | 50.9% | 86.8% | 2.26% |
| B | 11.74% | 57.5% | 87.4% | 6.00% |
| C | 20.66% | 63.8% | 87.5% | 11.89% |
| D | 28.37% | 68.9% | 87.5% | 18.08% |
| E | 37.09% | 74.8% | 88.3% | 25.10% |
| F | 43.88% | 79.7% | 86.9% | 31.34% |
| G | 47.26% | 82.7% | 86.9% | 33.90% |

### 6. Default rates rose across loan vintages while the grade mix did not worsen
For 36-month loans the default rate rose from 12.76% (2013) to 13.59% (2014) and 14.60% (2015). Over the same years the share of grades D to G fell from 18.9% to 15.8%, and the average interest rate fell from 13.40% to 11.27%. Something other than the grade mix pushed defaults up, and the lender was charging less. This is a finding to investigate, not a proven cause: three years of one lender's data cannot show why.

### 7. The book is concentrated
Debt consolidation (62.0%) and credit card refinancing (24.8%) together are 86.8% of the money lent. California alone is 14.6%, followed by Texas (8.6%), New York (8.0%) and Florida (6.5%).

## What I would look at next (hypotheses, not conclusions)
1. Review limits or pricing for the weakest segments, such as debt-to-income of 30 and above (27.73% default) and credit scores under 680 (19.64% to 23.15%).
2. Investigate why default rates rose in newer vintages when the grade mix improved.
3. Check how the lender chooses which applications to verify, since verified loans perform worse.
4. Track concentration in debt consolidation, credit card refinancing and California.
5. Use an LGD of about 87% when forecasting losses, because recoveries are low.

## Limitations
- **Finished loans only.** Loans still being repaid are not in the sample.
- **Maturity bias.** Many 60-month loans from 2014 and 2015 had not finished, so their default rate looks too high (32.25% in the full sample). Term was compared on 2013 loans only (12.76% for 36 months against 25.11% for 60 months), and vintage trends use 36-month loans only. 60-month loans also went to riskier grades, so part of that gap is the grade mix.
- **Grade and interest rate are set by the lender** after its own risk assessment, so they already contain its opinion of the borrower.
- **Loss rates cover the whole life of a loan.** They should not be compared directly with annual interest rates, and I did not calculate profitability, which needs cash flows over time.
- **US data from one platform, 2013 to 2015 issues.** The concepts carry over to other lenders, but the numbers do not.
- **Self-reported income** is not always checked.
- **85 defaulted loans** have recoveries above their exposure, so their individual LGD is negative. I measured LGD for the whole portfolio, so these do not distort the totals.

## Files
- Queries: [sql/phase2_portfolio_analysis.sql](sql/phase2_portfolio_analysis.sql)
- Notebook: [python/phase2_risk_analysis.ipynb](python/phase2_risk_analysis.ipynb)
- Data dictionary: [docs/data_dictionary.md](data_dictionary.md)

![Default rate by grade](images/phase2_grade_table.png)
![Loss by grade](images/phase2_loss_by_grade.png)
![Default rate by issue quarter](images/phase2_vintage.png)
