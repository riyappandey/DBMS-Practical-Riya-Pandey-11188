# Q2.2 · Expected results

[SQL script](../Unit_2_Q2_2.sql) · [Explanation](../README.md)

> Worked example based on the supplied data. The SQL has not been run. This file is not execution evidence.

## Invalid operations

| Test | Expected SQLSTATE | Reason |
| --- | --- | --- |
| Insert (99, 1002, A) | 23503 | Student 99 does not exist |
| Update (1, 1001) to X | 23514 | X is outside A–D |
| Insert (1, 1001, C) | 23505 | Student 1 has already answered question 1001 |

## Scores after the rejected attempts

| Roll number | Answered | Score | Possible |
| --- | ---: | ---: | ---: |
| R001 | 2 | 5 | 5 |
| R002 | 1 | 2 | 5 |

The two questions carry 2 and 3 marks. R002 has no response for the second question. The three valid response rows should remain unchanged.
