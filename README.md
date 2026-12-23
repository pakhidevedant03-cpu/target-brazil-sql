# target-brazil-sql

Target Brazil E-commerce: SQL Business Case Study

An end-to-end SQL analysis of about 99,000 e-commerce orders from Brazil (Sep 2016 to Oct 2018), written in Google BigQuery. I looked at order growth, when customers buy, how they pay, and where shipping cost and delivery time hurt the most.

Tools: Google BigQuery (SQL) | Type: Business case study on a public dataset

Business problem

Target wanted to understand its Brazilian operations: how fast orders are growing, what customers buy and pay with, and how freight and delivery performance differ across states. The goal was to turn raw order data into findings the business could act on.

Dataset

Eight related tables: customers, orders, order_items, payments, order_reviews, products, sellers, geolocation.

Fact	Value
Orders	99,441
Period	2016-09-04 to 2018-10-17
States covered	27

The data looks like the public Olist Brazilian e-commerce dataset. [Add the source link and citation here before publishing.]

Note: customer_id is generated per order, so unique people are counted with customer_unique_id.



Questions I answered
Area	Question
Exploration	Time range of orders, cities and states of customers
Growth	Order trend by month and year, seasonality, % increase in payments Jan-Aug 2017 vs 2018
Behavior	Time of day customers order (Dawn, Morning, Afternoon, Night), customers per state
Economics	Total and average price and freight per state
Logistics	Delivery time and delivery vs estimated date, highest and lowest freight and delivery states
Payments	Orders by payment type per month, orders by number of installments.


Key findings
Strong growth. Orders went from 329 in 2016 to 45,101 in 2017 and 54,011 in 2018 (through October). Total payments for Jan-Aug rose 136.98%, from 3.67M in 2017 to 8.69M in 2018. The busiest month was Nov 2017, with 7,544 orders.
Afternoons win. 38.3% of orders are placed in the afternoon, then night (28.5%), morning (27.9%) and dawn (5.3%).
Sao Paulo dominates. SP has 40,302 unique customers, followed by RJ (12,384) and MG (11,259).
Freight is much higher in remote states.


Highest average freight	Lowest average freight
RR 42.98	SP 15.15
PB 42.72	PR 20.53
RO 41.07	MG 20.63
AC 40.07	RJ 20.96
PI 39.15	DF 21.04

Roraima pays about 2.8x what Sao Paulo pays.

Delivery is slow in the same states. Orders take 12.6 days on average, but the slowest states are RR (29.4 days), AP (27.2), AM (26.4), AL (24.5) and PA (23.8). Sao Paulo takes about 9 days.
Estimates look padded. Overall, orders arrive about 11 days before the estimated date and only 8.1% arrive late. In AC, RO, AP, AM and RR, orders arrive 17 to 20 days early.
Payments. Credit card leads with 76,505 orders, followed by UPI (19,784). Most orders are paid in a single installment (49,060), then 2 (12,389) and 3 (10,443).
Recommendations (hypotheses to test)
Look at regional fulfilment or carrier options for the northern states, where freight is highest and deliveries slowest.
Review delivery estimates for those states. Orders there arrive far ahead of the promise, so shorter estimates may be possible. This needs testing against late rates before changing anything.
Plan inventory and campaigns around the Nov 2017 peak and the afternoon ordering window.
SQL techniques used

Multi-table joins, CTEs, window functions (LEAD), CASE bucketing, date functions (EXTRACT, DATE_DIFF), COUNT(DISTINCT ...), and aggregation with GROUP BY.

How to run
Create a BigQuery dataset (I used TARGET_SQL) and load the eight CSV files as tables.
Open sql/queries.sql and replace your-project with your own project ID.
Run the queries in order. Each one is labelled with the question it answers.
Repo structure
.
├── README.md
├── sql/
│   └── queries.sql
└── screenshots/       

Limitations
2016 and 2018 are partial years (Sep-Dec 2016, Jan-Oct 2018), so monthly totals across years mix years with different coverage.
Delivery metrics only include orders that were actually delivered.
The payment growth figure includes all order statuses (no cancelled-order filter).
Findings are descriptive. They show patterns but do not prove their causes.
