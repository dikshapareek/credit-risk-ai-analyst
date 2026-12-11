# Model Card: Probability of Default Model

## Purpose
Estimate the probability that a 36-month consumer loan ends in charge-off, to
rank applicants by risk. This is a portfolio project on public data and is
not used for real lending decisions.

## Data
Lending Club accepted loans, finished loans issued 2013 to 2015, random
sample of 100,000, individual applicants only (99,948 loans). Only 36-month
loans are used (74,412), because many later 60-month loans had not finished
and would bias the default rate.

## Target
Default = loan status Charged Off. Fully Paid = not default.

## Split
Time based. Training: loans issued 2013 and 2014 (35,864 loans, 13.28%
default). Test: loans issued 2015 (38,548 loans, 14.60% default).

## Features
Loan amount, annual income, debt-to-income, delinquencies, credit score,
credit enquiries, open accounts, public records, revolving balance and
utilisation, total accounts, credit history length, employment length, loanto-income, home ownership, income verification, loan purpose. Model B also
uses the lender's grade and interest rate.

## Excluded
Post-issue columns (total_pymnt, total_rec_prncp, recoveries) to prevent
leakage; installment (reveals the interest rate); funded_amnt; state;
identifiers.

## Pre-processing
Numeric values capped at the 1st and 99th percentile of the training data.
Missing values replaced by the training median with a missing flag. Numbers
standardised. Categories one-hot encoded.
## Models and results (test set, 2015 loans)
| Model | Test AUC | Gini | KS |
|---|---|---|---|
| Logistic A (no lender grade or rate) | 0.6546 | 0.3091 | 0.2221 |
| Logistic B (with lender grade and rate), selected | 0.6903 | 0.3806 | 0.2760 |
| Boosting B | 0.6924 | 0.3848 | 0.2849 |
| Lender grade only | 0.6704 | 0.3408 | 0.2670 |

Logistic B was selected because its test AUC is almost the same as the
boosting model, it overfits less and it can be explained loan by loan.

## Calibration
Mean predicted default 12.38% against actual 14.60%. The model under-predicts
because 2015 loans defaulted more than the loans it was trained on. Deciles
rank correctly: actual default rises from 2.85% in the safest decile to
30.43% in the riskiest, which holds 20.8% of all defaults.

## Stability
PSI between training and test scores: 0.0188 (stable).

## Explainability
Standardised coefficients and permutation importance. Credit score, interest
rate, loan-to-income, debt-to-income, open accounts and recent enquiries
matter most.

## Limitations
- US data from one platform, 2013 to 2015, finished loans only.
- AUC of about 0.69 is modest, because application data alone predicts
default weakly.
- Under-predicts default for the 2015 vintage; needs recalibration.
- Lender grade and rate already contain the lender's own risk assessment.
- No fairness testing was done, and state was excluded as a possible proxy.
- Not validated for any other lender or country.

## Not intended for
Real credit decisions, or loans outside the population described above.

## Monitoring
Track PSI of the score, calibration by decile, and default rate by vintage
over time.
