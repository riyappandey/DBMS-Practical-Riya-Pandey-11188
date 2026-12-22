# Q1.1 · Expected results

[SQL script](../Unit_1_Q1_1.sql) · [Explanation](../README.md)

> Worked example based on the supplied data. The SQL has not been run. This file is not execution evidence.

## Administrator directory

| Student ID | Full name | Email | Department |
| --- | --- | --- | --- |
| 1 | Asha Rao | asha@example.org | Computing |
| 2 | Kabir Sen | kabir@example.org | Mathematics |
| 3 | Ira Roy | ira@example.org | Computing |

## Faculty roster for CS101

| Course | Term | Student ID | Name |
| --- | --- | --- | --- |
| CS101 | 2026-S1 | 1 | Asha Rao |
| CS101 | 2026-S1 | 3 | Ira Roy |

## Student 1's results

| Student ID | Term | Course | Title | Grade |
| --- | --- | --- | --- | --- |
| 1 | 2026-S1 | CS101 | Databases | A |
| 1 | 2026-S1 | MA101 | Calculus | B |

## Examination register

| Term | Course | Registered | Graded | Pending |
| --- | --- | ---: | ---: | ---: |
| 2026-S1 | CS101 | 2 | 1 | 1 |
| 2026-S1 | MA101 | 2 | 2 | 0 |

Ira's registration counts toward the roster while her NULL grade counts as pending.
