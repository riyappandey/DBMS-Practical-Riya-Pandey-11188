# Q1.2 · Expected results

[SQL script](../Unit_1_Q1_2.sql) · [Explanation](../README.md)

> Worked example based on the supplied data. The SQL has not been run. This file is not execution evidence.

## Visit summary

| Visit | Patient | Doctor | Status | Items | Balance (INR) |
| --- | --- | --- | --- | ---: | ---: |
| 101 | Nila Singh | Dr Sen | Completed | 2 | 300.00 |
| 102 | Dev Roy | Dr Das | Completed | 1 | 0.00 |
| 103 | Nila Singh | Dr Das | Booked | 0 | NULL |

## Bill totals

| Billed (INR) | Collected (INR) | Outstanding (INR) |
| ---: | ---: | ---: |
| 1,400.00 | 1,100.00 | 300.00 |

Visit 101 has two prescription lines and one bill. Counting lines separately prevents the bill from being counted twice. Visit 103 has no invoice yet.
