-- Name: Riya Pandey
-- Roll Number: RU-25-11188
-- Unit Number: 4
-- Question Number: 4.1
-- Practical Title: Functional Dependency & Candidate-Key Analyzer

-- S = student_id, SN = student_name, D = dept_id, DN = dept_name,
-- C = course_id, CN = course_name, F = faculty_id, FN = faculty_name, G = grade.
-- One department per student, one faculty member per course, one grade per pair.
BEGIN;
CREATE SCHEMA u4q1;
SET LOCAL search_path = u4q1, pg_catalog;

CREATE TABLE university_record (
    student_id integer,
    student_name text NOT NULL,
    dept_id integer NOT NULL,
    dept_name text NOT NULL,
    course_id text,
    course_name text NOT NULL,
    faculty_id integer NOT NULL,
    faculty_name text NOT NULL,
    grade char(1) NOT NULL CHECK (grade IN ('A','B','C','D','F')),
    PRIMARY KEY (student_id, course_id)
);
INSERT INTO university_record VALUES
    (1,'Asha',10,'Computing','C1','Databases',11,'Dr Sen','A'),
    (1,'Asha',10,'Computing','C2','Networks',12,'Dr Roy','B'),
    (2,'Ravi',20,'Electronics','C1','Databases',11,'Dr Sen','B'),
    (3,'Ira',10,'Computing','C2','Networks',12,'Dr Roy','A');

CREATE TABLE fd_rule (
    rule_no smallint PRIMARY KEY,
    lhs text[] NOT NULL,
    rhs text[] NOT NULL
);
INSERT INTO fd_rule VALUES
    (1,'{S}','{SN,D}'), (2,'{D}','{DN}'),
    (3,'{C}','{CN,F}'), (4,'{F}','{FN}'), (5,'{S,C}','{G}');

-- Add the RHS of each applicable dependency until a complete pass adds nothing.
CREATE FUNCTION attribute_closure(seed text[]) RETURNS text[]
LANGUAGE plpgsql STABLE SET search_path = pg_catalog, u4q1
AS $closure$
DECLARE
    known text[] := seed;
    old_count integer;
    rule_row record;
BEGIN
    LOOP
        old_count := cardinality(known);
        FOR rule_row IN SELECT lhs, rhs FROM fd_rule ORDER BY rule_no LOOP
            IF rule_row.lhs <@ known THEN
                SELECT array_agg(DISTINCT a ORDER BY a) INTO known
                FROM unnest(known || rule_row.rhs) AS members(a);
            END IF;
        END LOOP;
        EXIT WHEN cardinality(known) = old_count;
    END LOOP;
    RETURN known;
END;
$closure$;

WITH seeds (n, label, seed) AS (
    VALUES (1,'S',ARRAY['S']), (2,'C',ARRAY['C']), (3,'D',ARRAY['D']),
           (4,'F',ARRAY['F']), (5,'SC',ARRAY['S','C']),
           (6,'SCG',ARRAY['S','C','G'])
), closures AS (
    SELECT n, label, attribute_closure(seed) AS reached FROM seeds
)
SELECT label, reached, cardinality(reached) AS attributes,
       reached @> ARRAY['S','SN','D','DN','C','CN','F','FN','G'] AS superkey
FROM closures ORDER BY n;

-- Counts illustrate why neither component alone identifies each sample row.
SELECT count(*) AS rows, count(DISTINCT student_id) AS students,
       count(DISTINCT course_id) AS courses,
       count(DISTINCT (student_id,course_id)) AS pairs
FROM university_record;
COMMIT;
