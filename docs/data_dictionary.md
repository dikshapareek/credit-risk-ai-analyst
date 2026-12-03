| Column | Meaning | Use |
|---|---|---|
| id | Loan identifier | ID only |
| loan_amnt | Amount requested, in dollars | Feature | 
| funded_amnt | Amount funded, in dollars | Exposure |
| term | 36 or 60 months | Feature |
| int_rate | Interest rate, percent | Feature, see note below |
| installment | Monthly payment, in dollars | Feature |
| grade, sub_grade | The lender's risk grade | Analysis. See note below |
| emp_length | Years in current job (text) | Replaced by emp_length_years |
| home_ownership | Rent, mortgage, own or other | Feature |
| annual_inc | Self-reported yearly income | Feature |
| verification_status | Whether income was verified | Feature |
| issue_d | Month the loan was issued | Date |
| loan_status | Fully Paid or Charged Off | Outcome |
| purpose | Reason for the loan | Feature |
| addr_state | Borrower state | Segment | 
| dti | Monthly debt payments divided by income, percent | Feature |
| delinq_2yrs | Late payments in the past 2 years | Feature |
| earliest_cr_line | Month the first credit line opened | Date |
| fico_range_low, fico_range_high | Credit score range at issue | Feature (use fico_mid) |
| inq_last_6mths | Credit enquiries in the past 6 months | Feature |
| open_acc | Open credit lines | Feature |
| pub_rec | Derogatory public records | Feature |
| revol_bal | Revolving credit balance, in dollars | Feature |
| revol_util | Share of revolving credit used, percent | Feature |
| total_acc | Total credit lines | Feature |
| total_pymnt | Total payments received so far | Leakage. Never use to predict default |
| total_rec_prncp | Principal repaid so far | Leakage |
| recoveries | Money recovered after charge-off | Leakage. Use only to measure losses |
| application_type | Individual or joint | Scope filter |
