-- Name: Riya Pandey
-- Roll Number: RU-25-11188
-- Unit Number: 3
-- Question Number: 3.1
-- Practical Title: Academic Records: DDL, DML & Constraints

BEGIN;
CREATE SCHEMA u3q1;
SET LOCAL search_path = u3q1, pg_catalog;

CREATE TABLE department (
    dept_id integer PRIMARY KEY,
    dept_name varchar(60) UNIQUE NOT NULL
);
CREATE TABLE student (
    student_id integer PRIMARY KEY,
    full_name varchar(80) NOT NULL,
    email varchar(120) NOT NULL UNIQUE,
    dept_id integer NOT NULL REFERENCES department
);
CREATE TABLE faculty (
    faculty_id integer PRIMARY KEY,
    full_name varchar(80) NOT NULL,
    email varchar(120) NOT NULL UNIQUE,
    dept_id integer NOT NULL REFERENCES department
);
CREATE TABLE course (
    course_id varchar(8) PRIMARY KEY,
    title varchar(80) NOT NULL UNIQUE,
    dept_id integer NOT NULL REFERENCES department,
    faculty_id integer NOT NULL REFERENCES faculty,
    credits smallint NOT NULL CHECK (credits BETWEEN 1 AND 6)
);
CREATE TABLE enrollment (
    student_id integer REFERENCES student,
    course_id varchar(8) REFERENCES course,
    score numeric(5,2) NOT NULL CHECK (score BETWEEN 0 AND 100),
    PRIMARY KEY (student_id, course_id)
);

INSERT INTO department VALUES (10,'Computing'), (20,'Electronics'), (30,'Mathematics');
INSERT INTO student VALUES
    (1,'Asha Rao','asha@example.org',10), (2,'Dev Jain','dev@example.org',10),
    (3,'Tara Singh','tara@example.org',20), (4,'Kabir Das','kabir@example.org',20),
    (5,'Maya Sen','maya@example.org',30), (6,'Neil Roy','neil@example.org',30),
    (7,'Ira Bose','ira@example.org',10), (8,'Veer Ali','veer@example.org',20),
    (9,'Test Record','test-record@example.org',30);
INSERT INTO faculty VALUES
    (11,'Dr Lal','lal@example.org',10), (12,'Dr Roy','roy@example.org',10),
    (13,'Dr Jain','jain@example.org',20), (14,'Dr Rao','rao@example.org',30);
INSERT INTO course VALUES
    ('CS1','Databases',10,11,4), ('CS2','Algorithms',10,12,4),
    ('EC1','Circuits',20,13,3), ('EC2','Signals',20,13,4),
    ('MA1','Calculus',30,14,4), ('MA2','Statistics',30,14,3);
INSERT INTO enrollment VALUES
    (1,'CS1',80), (1,'MA1',75), (2,'CS1',84), (2,'CS2',78),
    (3,'EC1',73), (3,'EC2',81), (4,'EC1',90), (5,'MA1',95),
    (5,'MA2',88), (6,'MA2',72), (7,'CS2',91), (8,'EC2',79);

ALTER TABLE student ADD COLUMN semester smallint NOT NULL DEFAULT 1;
ALTER TABLE student ADD CONSTRAINT valid_semester CHECK (semester BETWEEN 1 AND 8);
UPDATE student SET semester = 3 WHERE student_id IN (1,2) RETURNING student_id, semester;
UPDATE enrollment SET score = 86 WHERE student_id = 1 AND course_id = 'CS1'
RETURNING student_id, course_id, score;

-- Delete only the temporary, unreferenced student. No cascading delete.
DELETE FROM student s
WHERE s.student_id = 9 AND s.email = 'test-record@example.org'
  AND NOT EXISTS (SELECT 1 FROM enrollment e WHERE e.student_id = s.student_id)
RETURNING student_id, full_name;

-- Demonstrate DROP on a temporary object, keeping the real records intact.
CREATE TEMP TABLE score_preview AS
SELECT course_id, round(avg(score),2) AS mean_score
FROM enrollment GROUP BY course_id;
SELECT * FROM pg_temp.score_preview ORDER BY course_id;
DROP TABLE pg_temp.score_preview;

DO $constraints$
BEGIN
    BEGIN
        INSERT INTO enrollment VALUES (8,'MA1',105);
        RAISE EXCEPTION 'Out-of-range score was accepted';
    EXCEPTION WHEN check_violation THEN
        RAISE NOTICE '23514: score above 100 rejected';
    END;
    BEGIN
        DELETE FROM student WHERE student_id = 1;
        RAISE EXCEPTION 'Referenced student was deleted';
    EXCEPTION WHEN foreign_key_violation THEN
        RAISE NOTICE '23503: referenced student protected';
    END;
    BEGIN
        UPDATE student SET email = 'asha@example.org' WHERE student_id = 2;
        RAISE EXCEPTION 'Duplicate email was accepted';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE '23505: duplicate email rejected';
    END;
END;
$constraints$;
SELECT (SELECT count(*) FROM department) AS departments,
       (SELECT count(*) FROM student) AS students,
       (SELECT count(*) FROM faculty) AS faculty,
       (SELECT count(*) FROM course) AS courses,
       (SELECT count(*) FROM enrollment) AS enrollments;
COMMIT;
