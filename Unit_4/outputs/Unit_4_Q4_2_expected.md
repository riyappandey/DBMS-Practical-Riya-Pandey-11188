# Q4.2 · Expected results

[SQL script](../Unit_4_Q4_2.sql) · [Explanation](../README.md)

> Worked example based on the supplied data. The SQL has not been run. This file is not execution evidence.

## Final decomposition

| Customers | Orders | Products | Order lines |
| ---: | ---: | ---: | ---: |
| 2 | 3 | 3 | 4 |

## Reconstruction check

| Difference | Rows |
| --- | ---: |
| extra | 0 |
| missing | 0 |

The reconstructed relation should contain all four original lines exactly once.

## Order totals

| Order ID | Calculation in INR | Total in INR |
| --- | --- | ---: |
| 101 | 3 × 20 + 2 × 100 | 260.00 |
| 102 | 5 × 20 | 100.00 |
| 103 | 1 × 500 | 500.00 |

The three orders total ₹860. The calculation uses the normalized relations through the rebuilt view.
