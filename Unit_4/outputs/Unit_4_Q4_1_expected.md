# Q4.1 · Expected results

[SQL script](../Unit_4_Q4_1.sql) · [Explanation](../README.md)

> Worked example based on the supplied data. The SQL has not been run. This file is not execution evidence.

## Attribute closures

Order within a set has no meaning. The SQL function displays the members in sorted order according to the database collation.

| Seed | Closure | Size | Superkey? |
| --- | --- | ---: | --- |
| S | {S, SN, D, DN} | 4 | No |
| C | {C, CN, F, FN} | 4 | No |
| D | {D, DN} | 2 | No |
| F | {F, FN} | 2 | No |
| SC | {S, SN, D, DN, C, CN, F, FN, G} | 9 | Yes |
| SCG | {S, SN, D, DN, C, CN, F, FN, G} | 9 | Yes |

## Sample uniqueness

| Rows | Students | Courses | Distinct student/course pairs |
| ---: | ---: | ---: | ---: |
| 4 | 3 | 2 | 4 |

SC is minimal. SCG contains the redundant attribute G. The dependencies establish the key for every valid instance. The sample counts illustrate it for these four rows.
