# Q5.1 · Expected results

[SQL script](../Unit_5_Q5_1.sql) · [Explanation](../README.md)

> Worked example based on the supplied data. The SQL has not been run. This file is not execution evidence.

## Valid calls

The standalone function should return ₹54,500.00. The IT call covers two employees for April 2026. Tara is in HR and receives no IT payslip.

| ID | Employee | Pay month | Calculation in INR | Net in INR |
| --- | --- | --- | --- | ---: |
| 1 | Asha | 2026-04-01 | 50,000 + 8,000 − 3,500 | 54,500.00 |
| 2 | Dev | 2026-04-01 | 42,000 + 5,000 − 2,000 | 45,000.00 |

## Invalid calls

| Input | Expected SQLSTATE | Reason |
| --- | --- | --- |
| Basic 5,000, allowances 500, deductions 6,000 | 22023 | Deductions exceed gross pay |
| IT, 2026-04-15 | 22023 | Pay month must start on day 1 |
| Unknown, 2026-04-01 | 22023 | No employees match |
| Repeat IT, 2026-04-01 | 23505 | The employee/month key already exists |

After the rejected calls there should still be exactly **2 payslips** with a combined net salary of **₹99,500.00**.
