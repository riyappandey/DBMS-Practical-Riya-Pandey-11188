# DBMS Practical Assignment

**Name:** Riya Pandey<br>
**Roll Number:** RU-25-11188<br>
**Database:** PostgreSQL 18 with PL/pgSQL<br>
**Repository:** `DBMS-Practical-Riya-Pandey-RU-25-11188`

This collection covers **10 practicals across five units**. Each SQL file includes its schema, sample data and demonstration queries. Open a unit link for its design notes, assumptions and explanations.

| Unit and notes | First practical | Second practical |
| --- | --- | --- |
| [1 · Database environment](Unit_1/README.md) | [Q1.1 University database blueprint](Unit_1/Unit_1_Q1_1.sql) | [Q1.2 Clinic database design](Unit_1/Unit_1_Q1_2.sql) |
| [2 · ER and relational models](Unit_2/README.md) | [Q2.1 Campus placement ER model](Unit_2/Unit_2_Q2_1.sql) | [Q2.2 Exam keys and integrity](Unit_2/Unit_2_Q2_2.sql) |
| [3 · SQL programming](Unit_3/README.md) | [Q3.1 Academic records](Unit_3/Unit_3_Q3_1.sql) | [Q3.2 Retail analytics](Unit_3/Unit_3_Q3_2.sql) |
| [4 · Normalization](Unit_4/README.md) | [Q4.1 Dependencies and candidate keys](Unit_4/Unit_4_Q4_1.sql) | [Q4.2 Order normalization to BCNF](Unit_4/Unit_4_Q4_2.sql) |
| [5 · Programming and security](Unit_5/README.md) | [Q5.1 Payroll function and procedure](Unit_5/Unit_5_Q5_1.sql) | [Q5.2 Audit trigger and permissions](Unit_5/Unit_5_Q5_2.sql) |

**Diagrams** · [Three-schema architecture](Unit_1/university_architecture.svg) · [Placement ER model](Unit_2/placement_er.svg)

## Execution status

The SQL scripts have not been run. The `*_expected.md` files in each unit's `outputs/` folder contain worked examples calculated from the sample data. Actual execution logs or screenshots are still required for evaluation.

## Running the practicals in a lab

Use an isolated, local PostgreSQL 18 installation. Open Terminal in the directory containing this README. The example assumes the local lab login is `postgres`. Substitute the lab login if it differs. The programs use separate schemas such as `u1q1` and `u1q2` in one database.

1. Start with a new, empty database. The scripts create their own schemas and deliberately do not overwrite existing ones.
2. Run each complete SQL file once. The first nine scripts commit their examples. Q5.2 needs a lab superuser to create and switch roles. Its final rollback removes the test roles and schema. Use a lab instance where the three names listed in [Unit 5](Unit_5/README.md) are unused.
3. Save the full output, including notices from invalid-input tests, and compare it against the worked example for that question.

### Option A · Terminal on macOS

If the PostgreSQL tools are outside your shell's search path, add the installation's bin directory first.

```bash
export PATH="/Library/PostgreSQL/18/bin:$PATH"
```

Create the lab database once.

```bash
createdb -h localhost -U postgres dbms_practical_11188
```

The following loop runs the files in unit order and captures one text log per question. It stops if a log already exists or if PostgreSQL reports an unhandled error.

```bash
for file in Unit_*/Unit_*_Q*.sql; do
    stem=${file##*/}
    log="${file%/*}/outputs/${stem%.sql}_actual.txt"
    if [ -e "$log" ]; then
        printf 'Log already exists  %s\n' "$log"
        break
    fi
    if ! psql -X -h localhost -U postgres -d dbms_practical_11188 \
        -v ON_ERROR_STOP=1 -P pager=off -P null=NULL -a -f "$file" >"$log" 2>&1; then
        cat "$log"
        break
    fi
    printf 'Saved  %s\n' "$log"
done
```

### Option B · pgAdmin

Create an empty database named `dbms_practical_11188`. Open its Query Tool and load one SQL file at a time. Preserve each script's transaction boundaries. To see several result sets, run its statements in order in the same session, keeping each procedure, function or DO block intact. For Q5.2, capture the audit rows and final comparison before the last ROLLBACK. Save result grids and messages in the corresponding `outputs/` directory.

## Submission checklist

- Keep the two numbered scripts and their supporting notes in each unit.
- Include genuine output logs or screenshots for all ten questions. Check the invalid-input notices, payroll totals and audit history.
- Review the logs for private information before publishing. Keep passwords and connection credentials out of the repository.
- Use the public repository name shown above and put this README at its root.
