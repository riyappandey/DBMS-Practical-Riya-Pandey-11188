-- Name: Riya Pandey
-- Roll Number: RU-25-11188
-- Unit Number: 2
-- Question Number: 2.2
-- Practical Title: Relational Model, Keys & Integrity Constraints

-- Key choices and the rules exercised below are in this unit's README.
BEGIN;
CREATE SCHEMA u2q2;
SET LOCAL search_path = u2q2, pg_catalog;

CREATE TABLE student (
    student_id integer PRIMARY KEY,
    roll_no varchar(20) NOT NULL UNIQUE,
    full_name varchar(80) NOT NULL
);
CREATE TABLE subject (
    subject_id integer PRIMARY KEY,
    subject_code varchar(12) NOT NULL UNIQUE,
    title varchar(80) NOT NULL
);
CREATE TABLE exam (
    exam_id integer PRIMARY KEY,
    subject_id integer NOT NULL REFERENCES subject,
    starts_at timestamp NOT NULL,
    duration_min smallint NOT NULL CHECK (duration_min BETWEEN 1 AND 300),
    UNIQUE (subject_id, starts_at)
);
CREATE TABLE question (
    question_id integer PRIMARY KEY,
    exam_id integer NOT NULL REFERENCES exam,
    question_no smallint NOT NULL CHECK (question_no > 0),
    prompt text NOT NULL CHECK (btrim(prompt) <> ''),
    correct_option char(1) NOT NULL CHECK (correct_option IN ('A','B','C','D')),
    marks smallint NOT NULL CHECK (marks BETWEEN 1 AND 20),
    UNIQUE (exam_id, question_no)
);
CREATE TABLE student_response (
    student_id integer REFERENCES student,
    question_id integer REFERENCES question,
    chosen_option char(1) NOT NULL CHECK (chosen_option IN ('A','B','C','D')),
    PRIMARY KEY (student_id, question_id)
);

INSERT INTO student VALUES (1,'R001','Meera Roy'), (2,'R002','Arjun Das');
INSERT INTO subject VALUES (10,'DB101','Database Systems');
INSERT INTO exam VALUES (101,10,'2026-05-08 10:00',60);
INSERT INTO question VALUES
    (1001,101,1,'Which key uniquely identifies a row? A FK, B PK, C index, D view','B',2),
    (1002,101,2,'Which statement reads rows? A SELECT, B DROP, C INSERT, D DELETE','A',3);
INSERT INTO student_response VALUES (1,1001,'B'), (1,1002,'A'), (2,1001,'B');

-- Catch only the intended SQLSTATE. Unexpected success aborts the practical.
DO $tests$
BEGIN
    BEGIN
        INSERT INTO student_response VALUES (99,1002,'A');
        RAISE EXCEPTION 'Unknown student was accepted';
    EXCEPTION WHEN foreign_key_violation THEN
        RAISE NOTICE '23503: unknown student rejected';
    END;
    BEGIN
        UPDATE student_response SET chosen_option = 'X'
        WHERE student_id = 1 AND question_id = 1001;
        RAISE EXCEPTION 'Invalid option was accepted';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE '23514: option outside A-D rejected';
    END;
    BEGIN
        INSERT INTO student_response VALUES (1,1001,'C');
        RAISE EXCEPTION 'Duplicate response was accepted';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE '23505: duplicate response rejected';
    END;
END;
$tests$;

-- Cross join gives each student every question, even if the answer is missing.
SELECT s.roll_no, count(r.question_id) AS answered,
       sum(CASE WHEN r.chosen_option = q.correct_option THEN q.marks ELSE 0 END) AS score,
       sum(q.marks) AS possible
FROM student s CROSS JOIN question q
LEFT JOIN student_response r
       ON r.student_id = s.student_id AND r.question_id = q.question_id
WHERE q.exam_id = 101
GROUP BY s.roll_no ORDER BY s.roll_no;
COMMIT;
