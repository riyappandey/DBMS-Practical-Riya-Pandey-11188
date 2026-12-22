-- Name: Riya Pandey
-- Roll Number: RU-25-11188
-- Unit Number: 1
-- Question Number: 1.1
-- Practical Title: University Database Blueprint

-- See README.md in this unit for the three levels and user responsibilities.
BEGIN;
CREATE SCHEMA u1q1;
SET LOCAL search_path = u1q1, pg_catalog;

CREATE TABLE department (
    dept_id integer PRIMARY KEY,
    dept_name varchar(80) NOT NULL UNIQUE
);
CREATE TABLE student (
    student_id integer PRIMARY KEY,
    full_name varchar(90) NOT NULL,
    email varchar(120) NOT NULL UNIQUE,
    dept_id integer NOT NULL REFERENCES department
);
CREATE TABLE course (
    course_id varchar(8) PRIMARY KEY,
    title varchar(100) NOT NULL,
    credits smallint NOT NULL CHECK (credits BETWEEN 1 AND 6),
    dept_id integer NOT NULL REFERENCES department
);
CREATE TABLE enrollment (
    student_id integer REFERENCES student,
    course_id varchar(8) REFERENCES course,
    term varchar(12) NOT NULL,
    grade varchar(2) CHECK (grade IN ('A','B','C','D','F')),
    PRIMARY KEY (student_id, course_id, term)
);

INSERT INTO department VALUES (10,'Computing'), (20,'Mathematics');
INSERT INTO student VALUES
    (1,'Asha Rao','asha@example.org',10),
    (2,'Kabir Sen','kabir@example.org',20),
    (3,'Ira Roy','ira@example.org',10);
INSERT INTO course VALUES
    ('CS101','Databases',4,10), ('MA101','Calculus',3,20);
INSERT INTO enrollment VALUES
    (1,'CS101','2026-S1','A'), (1,'MA101','2026-S1','B'),
    (2,'MA101','2026-S1','A'), (3,'CS101','2026-S1',NULL);

-- A physical access path can change without changing the user views.
CREATE INDEX enrollment_course_term_idx ON enrollment(course_id, term);

CREATE VIEW admin_directory AS
SELECT s.student_id, s.full_name, s.email, d.dept_name
FROM student s JOIN department d USING (dept_id);

CREATE VIEW faculty_roster AS
SELECT e.course_id, e.term, s.student_id, s.full_name
FROM enrollment e JOIN student s USING (student_id);

CREATE VIEW student_result AS
SELECT e.student_id, e.term, e.course_id, c.title, e.grade
FROM enrollment e JOIN course c USING (course_id);

CREATE VIEW exam_register AS
SELECT term, course_id, count(*) AS registered, count(grade) AS graded,
       count(*) FILTER (WHERE grade IS NULL) AS pending
FROM enrollment GROUP BY term, course_id;

-- Illustrative filters. The application must enforce each user's identity.
SELECT * FROM admin_directory ORDER BY student_id;
SELECT * FROM faculty_roster WHERE course_id = 'CS101' ORDER BY student_id;
SELECT * FROM student_result WHERE student_id = 1 ORDER BY term, course_id;
SELECT * FROM exam_register ORDER BY term, course_id;
COMMIT;
