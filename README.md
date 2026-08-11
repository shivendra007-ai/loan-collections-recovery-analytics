# Loan Collections & Recovery Analytics

## Portfolio Project for Data Analyst Intern — Pallav Technologies

This project simulates a fintech loan-collections operation. It analyzes loan,
EMI, payment, customer and collection-agent data using SQL and prepares outputs
for a Power BI dashboard.

The project is designed around the job description's emphasis on:
- large collections/business datasets
- recovery-rate analysis
- agent productivity
- customer behavior
- operational performance
- SQL + Python/R
- dashboards and reporting
- root-cause analysis and recommendations

## Dataset

Generated synthetic dataset:

- Customers: 8,000
- Loans: 10,000
- EMI records: 60,000
- Payments: 46,893
- Collection attempts: 130,463
- Agents: 100

All data is synthetic and contains no real customer information.

## Tech Stack

- MySQL
- SQL
- Python / Pandas
- Power BI
- Excel/Google Sheets can be used for quick validation

## Project Workflow

CSV files
    ↓
MySQL database
    ↓
SQL cleaning + joins + aggregations
    ↓
CTEs + window functions
    ↓
KPI tables/views
    ↓
Power BI dashboard
    ↓
Business recommendations

## How to run

1. Create a MySQL database.
2. Run `schema.sql`.
3. Import the CSV files from `data/`.
4. Run queries from `analysis_queries.sql`.
5. Build the Power BI pages using `dashboard_plan.md`.

## Interview Story

Problem:
The fintech company wants to improve collections and recovery.

Analysis:
Measure recovery, identify delinquency, compare risk segments,
rank agents, and investigate operational bottlenecks.

Insight:
Use SQL to identify which segment/region/agent is driving poor recovery.

Recommendation:
Prioritize high-risk delinquent accounts, improve early collection attempts,
and replicate practices from high-performing agents.

## Important SQL Topics Demonstrated

JOIN, LEFT JOIN, GROUP BY, HAVING, CASE WHEN, CTEs, subqueries,
RANK, DENSE_RANK, LAG, date functions, aggregate functions,
views and indexing.

## Resume Project Title

Loan Collections & Recovery Analytics | SQL, Python, Power BI

Suggested resume bullets:
- Designed a relational fintech analytics dataset containing 8K+ customers,
  10K loans and 100K+ collection/payment records for end-to-end recovery analysis.
- Used SQL joins, CTEs, window functions and aggregations to analyze recovery
  rates, delinquency, agent productivity and customer repayment behavior.
- Performed root-cause analysis across regions, risk segments and agents and
  designed a Power BI dashboard for operational KPI monitoring.
- Converted analytical findings into business recommendations for improving
  collection efficiency and prioritizing delinquent accounts.