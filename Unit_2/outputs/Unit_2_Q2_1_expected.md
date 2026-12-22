# Q2.1 · Expected results

[SQL script](../Unit_2_Q2_1.sql) · [Explanation](../README.md)

> Worked example based on the supplied data. The SQL has not been run. This file is not execution evidence.

## Applications

| Application | Student | Age on application date | Company | Job | Status | Rounds |
| --- | --- | ---: | --- | --- | --- | ---: |
| 101 | Nila Das | 21 | North Labs | Data Analyst | Selected | 2 |
| 102 | Nila Das | 21 | Orbit Systems | Developer | Applied | 0 |
| 103 | Ravi Sen | 21 | North Labs | Data Analyst | Interviewing | 1 |

## Applications per job

| Job ID | Title | Applications |
| --- | --- | ---: |
| 11 | Data Analyst | 2 |
| 12 | Developer | 1 |
| 13 | QA Engineer | 0 |

The left join preserves job 13. Nila's two phone numbers and two interview rounds for job 11 must not multiply the application count.
