# Customer Churn Analysis: Why Are We Losing Customers?

An analysis of 7,043 telecom customers using **Python, PostgreSQL and Power BI** to find who leaves and what to do about it.

![Dashboard](dashboard.png)

## Key findings

| Area | Finding |
|---|---|
| Overall | 1,869 of 7,043 customers left (26.5%) |
| Contract | Month-to-month churn is 42.7%, one year 11.3%, two year 2.8% |
| Tenure | First-year churn is 47.4%, falling to 9.5% after four years |
| Payment | Electronic check users churn the most |
| Revenue | Churned customers paid about 139K a month, 82% of it from Fiber optic users |

## Recommendations

1. Improve support and check-ins during the first year.
2. Offer a discount for moving from monthly to yearly contracts.
3. Encourage automatic payment.
4. Investigate Fiber optic pricing and service quality.

Test these on a small group first (A/B test) to measure their effect.

## How it works

1. **Python (pandas):** `clean_data.py` cleans the data and splits it into customers, services and billing files.
2. **PostgreSQL:** the files are imported with pgAdmin. `analysis.sql` creates the tables and a combined view, then answers six business questions using joins, a CTE and a window function.
3. **Power BI:** `dashboard.pbix` uses DAX measures to present the results.

## Run it yourself

1. Download the [Telco Customer Churn dataset](https://www.kaggle.com/datasets/blastchar/telco-customer-churn) and save it as `data/telco.csv`.
2. Run `pip install pandas`, then `python clean_data.py`.
3. Create a database called `churn_db` and run the table setup part of `analysis.sql`.
4. Import the three CSV files into their tables with pgAdmin.
5. Run the rest of `analysis.sql`, then open `dashboard.pbix`.

## Limitations

This is sample data showing one point in time. It has no dates or reasons for leaving, so the findings show associations, not causes.
