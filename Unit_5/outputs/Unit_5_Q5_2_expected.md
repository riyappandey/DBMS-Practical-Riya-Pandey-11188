# Q5.2 · Expected results

[SQL script](../Unit_5_Q5_2.sql) · [Explanation](../README.md)

> Worked example based on the supplied data. The SQL has not been run. This file is not execution evidence.

## Permission checks

| Acting role | Operation | Expected result |
| --- | --- | --- |
| Administrator | Insert two products | Allowed, no insert audit |
| Manager | Update stock and price | Allowed, two changes |
| Manager | Assign stock its current value | Allowed, no new audit entry |
| Manager | Delete the lamp | Denied, SQLSTATE 42501 |
| Manager | Edit old stock in the audit table | Denied, SQLSTATE 42501 |
| Administrator | Delete the lamp | Allowed, one deletion entry |
| Auditor | Update stock | Denied, SQLSTATE 42501 |
| Auditor | Read the product and history tables | Allowed |

## Savepoint and history

The trial price change to ₹999 should temporarily raise the audit count to **4**. Rolling back to the savepoint should restore the mouse price to ₹550 and leave **3** audit rows.

| Audit ID | Product | Operation | Old stock | New stock | Old price | New price | Acting role |
| ---: | ---: | --- | ---: | ---: | ---: | ---: | --- |
| 1 | 1 | UPDATE | 10 | 8 | 500.00 | 500.00 | dbms11188_manager |
| 2 | 1 | UPDATE | 8 | 8 | 500.00 | 550.00 | dbms11188_manager |
| 3 | 2 | DELETE | 4 | NULL | 800.00 | NULL | dbms11188_admin |

Each row should also contain the actual login and a database timestamp. These depend on the lab session and are intentionally left out of this example.

Only product 1, Mouse, should remain, with stock 8 and price ₹550. The last comparison should return audit_rows = 3 and exact_match = true. The final ROLLBACK then removes the entire lab demonstration.
