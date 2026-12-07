# Telecom Customer Churn Analysis

An end-to-end analysis of customer churn for a telecom company using **SQL, Excel (PivotTables) and Power BI**.

## Business question
Which customers leave, why, and how much revenue is at risk?

## Dataset
IBM Telco Customer Churn (public sample dataset): 7,043 customers, 21 columns.

## Tools used
- **SQL:** data checks, a cleaning view, and 9 business queries (`CASE WHEN`, `GROUP BY`, `HAVING`, subquery)
- **Excel:** data cleaning, formulas, PivotTables and PivotCharts
- **Power BI:** Power Query cleaning, DAX measures, interactive dashboard with slicers

## Key findings
| Finding | Result |
|---|---|
| Overall churn rate | 26.5% (1,869 of 7,043 customers) |
| Annual revenue lost to churn | $1,669,570 |
| Month-to-month contracts | 42.7% churn, against 2.8% on two-year contracts |
| First-year customers (0-12 months) | 47.4% churn |
| Electronic check payers | 45.3% churn |
| Riskiest group: month-to-month, first 12 months | 51.4% churn, 1,024 customers, about $820K lost a year |

## Recommendations
1. Offer new customers an incentive to move from month-to-month to a 1-year contract.
2. Encourage electronic-check payers to switch to automatic payment.
3. Run an onboarding program for customers in their first 12 months.
4. Offer free tech support to new fiber optic customers.

## Dashboard
![Dashboard](screenshots/dashboard.png)

## Repository contents
| File | Description |
|---|---|
| `Telco-Customer-Churn.csv` | Raw dataset |
| `churn_sql_analysis.sql` | SQL checks, clean view and 9 queries |
| `Telecom_Churn_Analysis.xlsx` | Excel analysis with PivotTables |
| `Telecom_Churn_Dashboard.pbix` | Power BI dashboard |
| `screenshots/` | Dashboard, SQL results and PivotTable charts |

## Data cleaning
11 rows had a blank `TotalCharges` value. All belong to brand-new customers with zero tenure, so the blanks were set to 0.

## Limitations
- The data is a single snapshot, so it shows association, not cause.
- The savings estimate in the Excel file uses an assumed 20% retention rate, not a value from the data.
