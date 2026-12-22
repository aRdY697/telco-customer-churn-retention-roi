# Telco Customer Churn & Retention ROI Analysis

This project analyzes customer churn for a California telecom provider using the IBM Telco Customer Churn dataset (7,043 customers). Rather than stopping at descriptive churn rates, the analysis isolates the specific group of active customers most likely to leave and models the financial return of a targeted retention offer.

**Interactive Dashboard:** [View on Tableau Public](https://public.tableau.com/views/telco_churn_extract/Dashboard1)

![Telco Customer Churn Dashboard](images/telco_churn_dashboard_preview.png)

## Business Problem

The company is losing **26.54% of its customers** (1,869 of 7,043) and **\$139,131 in monthly revenue** (\$1.67M annualized). Because churned customers were paying more on average (**\$74.44/month**) than active customers (**\$61.27/month**), **revenue churn (30.50%)** is running four percentage points higher than customer churn.

The goal of this project was to answer four practical questions:

1. Which contract, tenure, and service segments account for most of the lost revenue?
2. What are the top reasons customers leave, and which ones can the business address?
3. Where in California is the most active revenue still at risk?
4. Which active customers should be targeted first so a retention campaign pays for itself?

## Key Findings

* **Month-to-month contracts drive most churn:** 88.55% of all churned customers were on month-to-month plans. Churn peaks at **55.20%** during the first 6 months of a month-to-month plan and drops to 3.12% or lower on two-year contracts.
* **Fiber optic customers without Tech Support leave at double the rate:** Fiber subscribers without Tech Support churn at **49.37%**, compared to **22.63%** for Fiber subscribers who have Tech Support.
* **Competitor offers and support quality lead exit reasons:** The top churn reasons by lost monthly revenue are faster competitor download speeds (\$14,145/mo), support staff attitude (\$13,981/mo), more competitor data (\$12,352/mo), unknown/no reason given (\$11,099/mo), and better competitor offers (\$10,672/mo).
* **Billing and demographic signals:** Electronic check users churn at **45.29%** (\$84.3K/mo lost) compared to 15.2%–16.7% for automatic payments. Senior citizens churn at 41.68% (vs. 23.61% non-seniors), and customers without dependents churn at 32.55% (vs. 6.52% with dependents).
* **Statewide churn with metro concentration:** Churn rates are consistent across Northern (26.42%), Southern (26.88%), and Central California (25.64%), with Los Angeles, San Diego, and San Francisco carrying the largest revenue exposure.

## Targeted Retention Plan & ROI

Using SQL Server, I isolated the highest-risk customer profile (**71.63% historical churn**):

> **Month-to-month contract + Fiber optic internet + under 12 months tenure + no Tech Support**

Filtering for currently active subscribers yields **227 high-risk customers** representing **\$17,945/month (\$215.3K/year)** in revenue at risk.

In `excel/telco_churn_roi.xlsx`, I modeled offering these 227 customers a **\$10/month loyalty credit for 6 months** (\$13,620 total campaign cost) tied to moving onto a 1-year contract, paired with Tech Support onboarding:

| Metric | Realistic Scenario (25% Save Rate) |
| :--- | :--- |
| Target Active Customers | 227 |
| Campaign Cost (\$10/mo × 6 months) | \$13,620 |
| Projected Customers Saved | 57 |
| Annual Revenue Retained | \$54,070 |
| Projected Net Profit | \$40,450 |
| Projected ROI | **297%** |

*Recommended next step:* Run a small 60-day pilot with a subset of the 227 customers to measure actual save rates before expanding the offer.

## Tools & Workflow

* **Python (`pandas`):** Cleaned the raw Excel file, fixed data types, handled missing values, created tenure and monthly charge buckets, and exported `telco_clean.csv`.
* **Microsoft SQL Server (SSMS / T-SQL):** Loaded `telco_clean.csv` into `telcochurndb`, validated row counts and nulls, ran 18 analytical queries (aggregations, window functions, `DENSE_RANK` CTEs), and generated the prioritized 227-customer outreach list.
* **Excel:** Built a dynamic 3-scenario retention ROI model (Conservative, Realistic, Optimistic) tied directly to the SQL target cohort.
* **Tableau:** Built an interactive executive dashboard covering headline KPIs, contract/tenure risk, service support gaps, churn reasons, and California regional revenue exposure.

## Repository Structure

```text
telco-customer-churn-retention-roi/
├── data/
│   ├── Telco_customer_churn.xlsx           # Raw IBM Telco dataset (7,043 rows)
│   └── telco_clean.csv                     # Cleaned dataset used for SQL & Tableau
├── python/
│   └── telco.ipynb                         # Data cleaning and feature engineering notebook
├── sql/
│   ├── telco_churn_analysis.sql            # Full T-SQL analysis script (telcochurndb)
│   └── sql_queries_and_outputs.pdf         # All 18 queries with SSMS execution screenshots
├── excel/
│   └── telco_churn_roi.xlsx                # 3-scenario retention ROI model
├── tableau/
│   └── telco_churn.twbx                    # Packaged Tableau workbook
├── report/
│   └── telco_churn_executive_report.pdf    # 2-page project report & recommendations
├── images/
│   └── telco_churn_dashboard_preview.png   # Dashboard screenshot
└── README.md
```

## Quick Links

* **Project Report:** [telco_churn_executive_report.pdf](report/telco_churn_executive_report.pdf)
* **SQL Script:** [telco_churn_analysis.sql](sql/telco_churn_analysis.sql)
* **SQL Queries & SSMS Outputs:** [sql_queries_and_outputs.pdf](sql/sql_queries_and_outputs.pdf)
* **Data Cleaning Notebook:** [telco.ipynb](python/telco.ipynb)
* **Retention ROI Model:** [telco_churn_roi.xlsx](excel/telco_churn_roi.xlsx)
* **Live Dashboard:** [Tableau Public](https://public.tableau.com/views/telco_churn_extract/Dashboard1)

## Author

**Rohan Debnath**