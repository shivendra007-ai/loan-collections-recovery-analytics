# Power BI Dashboard Plan

## Page 1 — Executive Overview
Cards:
- Total Loans
- Total Disbursed
- Total Amount Due
- Total Recovered
- Recovery Rate %
- Collection Success Rate %

Charts:
1. Monthly recovery trend — line chart
2. Recovery by risk category — column chart
3. Recovery by region — bar chart
4. EMI status — donut: Paid vs Unpaid

## Page 2 — Agent Performance
Cards:
- Total Collection Attempts
- Successful Attempts
- Average Agent Success Rate

Charts:
1. Agent leaderboard — horizontal bar
2. Success rate by region
3. Attempts vs success rate — scatter
4. Outcome distribution

Table:
Agent | Region | Attempts | Successful | Success Rate | Rank

## Page 3 — Customer & Risk Analysis
Charts:
1. Recovery rate by risk category
2. Unpaid amount by city
3. Average payment delay by risk
4. Income segment vs risk category

Table:
Customer | Risk | Income | Loan Amount | Unpaid EMI | Attempts

## Page 4 — Root Cause Analysis
Focus on:
- Why recovery is below target
- Regions with low recovery
- High-risk segments
- Agents with high attempts but low conversion
- Customers with repeated collection attempts

Suggested slicers:
- Month
- Region
- Risk Category
- Agent
- City

## Suggested business KPIs
Recovery Rate = Amount Recovered / Amount Due
Agent Success Rate = Successful Collection Outcomes / Collection Attempts
Payment Delay = Payment Date - EMI Due Date
Unpaid Amount = EMI Amount - Amount Paid