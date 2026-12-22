# Q3.2 · Expected results

[SQL script](../Unit_3_Q3_2.sql) · [Explanation](../README.md)

> Worked example based on the supplied data. The SQL has not been run. This file is not execution evidence.

All amounts are in INR. The six order values, from order 101 through 106, are 2,200, 500, 1,700, 700, 3,000 and 500.

## 1. Customer totals

| Customer ID | Name | Orders | Spent |
| --- | --- | ---: | ---: |
| 1 | Asha | 2 | 3,900.00 |
| 2 | Dev | 2 | 1,000.00 |
| 3 | Ira | 1 | 700.00 |
| 4 | Noor | 1 | 3,000.00 |
| 5 | Ravi | 0 | 0.00 |

## 2. Products never ordered

| Product ID | Product |
| --- | --- |
| 16 | Tray |

## 3. Highest-value order

| Order ID | Customer | Amount |
| --- | --- | ---: |
| 105 | Noor | 3,000.00 |

## 4. Monthly revenue

| Month | Revenue |
| --- | ---: |
| 2026-01 | 2,700.00 |
| 2026-02 | 2,400.00 |
| 2026-03 | 3,500.00 |

## 5. Category sales

| Category | Units | Sales |
| --- | ---: | ---: |
| Electronics | 6 | 4,900.00 |
| Home | 3 | 2,400.00 |
| Stationery | 16 | 1,300.00 |

## 6. Customers above the average

| Customer ID | Name | Spent |
| --- | --- | ---: |
| 1 | Asha | 3,900.00 |
| 4 | Noor | 3,000.00 |

**Cross-check.** Customer, month and category totals each add up to ₹8,600. Dividing by all five customers gives ₹1,720. Only Asha and Noor exceed this amount.
