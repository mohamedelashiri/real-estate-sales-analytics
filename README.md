# 🏢 Real Estate Sales Analytics

**SAR 48.7bn in revenue and 244K leads. From messy raw tables to decisions.**

End-to-end pipeline: SQL Server → Python → Power BI.

## Scale
- 43,324 transactions, 244,612 leads, 93,918 customers, 24,670 properties
- 425,541 raw rows cleaned to 407,535 analytics-ready rows across 7 tables

## What I built
- **SQL:** about 4,800 lines of T-SQL for profiling, deduplication, city and property-type standardization and date conversion
- **Python:** exploratory validation and IQR outlier checks
- **Model:** 10-table star schema, 97 DAX measures
- **Report:** 15 pages with drill-through, tooltips, decomposition tree and key influencers

## Business questions and actions
- 6.9% of sales are cancelled: review them by agent, branch and property type
- Compare lead conversion by marketing channel and move budget to what converts
- Coach agents using conversion and revenue together, not revenue alone

## Dashboard
![](1_Executive_Overview.jpg)
![](2_Sales_Analysis.jpg)
![](3_Properties%20Analysis.jpg)
![](4_Customers%20&%20Leads.jpg)
![](5_Agents%20&%20Branches.jpg)
![](6_Marketing%20Analysis.jpg)
