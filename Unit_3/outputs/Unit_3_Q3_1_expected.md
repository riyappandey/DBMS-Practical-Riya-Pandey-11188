# Q3.1 · Expected results

[SQL script](../Unit_3_Q3_1.sql) · [Explanation](../README.md)

> Worked example based on the supplied data. The SQL has not been run. This file is not execution evidence.

## Changes

| Action | Expected effect |
| --- | --- |
| Add semester | Nine existing students start with semester 1 |
| Update students 1 and 2 | Both have semester 3 |
| Correct (1, CS1) | Score becomes 86.00 |
| Delete temporary student | Only student 9, Test Record, is removed |
| Drop temporary table | score_preview no longer exists |

## Course means

| Course | Scores | Mean |
| --- | --- | ---: |
| CS1 | 86, 84 | 85.00 |
| CS2 | 78, 91 | 84.50 |
| EC1 | 73, 90 | 81.50 |
| EC2 | 81, 79 | 80.00 |
| MA1 | 75, 95 | 85.00 |
| MA2 | 88, 72 | 80.00 |

## Constraint checks

| Attempt | Expected rejection |
| --- | --- |
| Insert 105 for (8, MA1) | 23514, score range |
| Delete student 1 | 23503, referenced enrolments |
| Give student 2 Asha's email | 23505, duplicate email |

## Final counts

| Departments | Students | Faculty | Courses | Enrolments |
| ---: | ---: | ---: | ---: | ---: |
| 3 | 8 | 4 | 6 | 12 |
