# Retail Sales Analysis (SQL)

Educational project: analysis of orders by country, quarter, and
shipping-based sales channel using PostgreSQL.

## Goal
Identify which regions and sales channels generate the most and the least
revenue, and suggest where the company should focus its attention and budget.

## Questions
- Which region generates the most / least revenue per quarter?
- Which region has the most orders?
- Which channel (online or offline) generates more revenue?

## Data
Table `hbsoe.orders`.
Fields used: `order_id`, `freight`, `order_date`, `ship_country`, `ship_via`.

## Method
- Quarters and sales channels derived with `CASE`
- Countries used as regions (`ship_region` was not used because it contains NULLs)
- Country ranking per quarter with CTEs and `ROW_NUMBER() OVER (PARTITION BY ...)`
- Metrics: number of orders, total revenue, average order value (AOV)

## Key findings
- Top country by total revenue: USA (13,771.29), followed by Germany (11,283.28) and Austria (7,391.50)
- USA and Germany alternate as the top country by quarter (USA in Q1 and Q3, Germany in Q2 and Q4)
- Most orders: Germany and USA (122 each), then Brazil (83), France (77) and UK (56)
- Austria has the highest average order value (184.79) while ranking third by total revenue; the reason requires further investigation
- Lowest quarterly revenue: Poland (Q1), Norway (Q2), Portugal (Q3), Argentina (Q4), most likely countries with very few orders in those quarters
- Channel comparison: offline generates about 68% of total freight value (44,430.18) vs online about 32% (20,512.51); channels are a conditional segmentation based on ship_via
- Seasonality hypothesis: not supported on the available data
- Product popularity hypothesis: partially checked (order counts only)

## Assumptions and limitations
- Revenue is approximated by the `freight` field, as the orders table has
  no order amounts. This is the metric defined in the course task.
- Sales channels are a conditional segmentation: `ship_via` 1, 2 = offline,
  3 = online. It is not verified channel data.
- Short time horizon, no returns data, no product-level data.
- The offline segment combines two `ship_via` values and the online segment one, so totals are not directly comparable without normalising by number of orders.

## Next steps
- Join order details to calculate real sales amounts
- Add returns data
- Repeat the analysis after the next quarter

## Files
- [`queries.sql`](queries.sql): all SQL queries
- [PDF report](report/report_retail-2026.pdf.pdf): full report with conclusions and recommendations
