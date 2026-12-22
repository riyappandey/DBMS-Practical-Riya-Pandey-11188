-- Name: Riya Pandey
-- Roll Number: RU-25-11188
-- Unit Number: 2
-- Question Number: 2.1
-- Practical Title: ER Model for a Campus Placement System

-- The ER diagram and participation constraints are in this unit's README.
BEGIN;
CREATE SCHEMA u2q1;
SET LOCAL search_path = u2q1, pg_catalog;

CREATE TABLE department (
    dept_id integer PRIMARY KEY,
    dept_name varchar(60) NOT NULL UNIQUE
);
CREATE TABLE student (
    student_id integer PRIMARY KEY,
    first_name varchar(40) NOT NULL,
    last_name varchar(40) NOT NULL,
    birth_date date NOT NULL,
    dept_id integer NOT NULL REFERENCES department
);
CREATE TABLE student_phone (
    student_id integer REFERENCES student,
    phone varchar(16),
    PRIMARY KEY (student_id, phone)
);
CREATE TABLE company (
    company_id integer PRIMARY KEY,
    company_name varchar(80) NOT NULL UNIQUE
);
CREATE TABLE job (
    job_id integer PRIMARY KEY,
    company_id integer NOT NULL REFERENCES company,
    title varchar(80) NOT NULL,
    closing_date date NOT NULL
);
-- One application per student/job pair, regardless of the number of interviews.
CREATE TABLE application (
    application_id integer PRIMARY KEY,
    student_id integer NOT NULL REFERENCES student,
    job_id integer NOT NULL REFERENCES job,
    applied_on date NOT NULL,
    status varchar(15) NOT NULL CHECK (status IN ('Applied','Interviewing','Selected','Rejected')),
    UNIQUE (student_id, job_id)
);
CREATE TABLE interview (
    application_id integer REFERENCES application,
    round_no smallint CHECK (round_no > 0),
    starts_at timestamp NOT NULL,
    result varchar(10) NOT NULL CHECK (result IN ('Passed','Failed','Pending')),
    PRIMARY KEY (application_id, round_no)
);

INSERT INTO department VALUES (10,'Computing'), (20,'Electronics');
INSERT INTO student VALUES
    (1,'Nila','Das','2005-03-16',10), (2,'Ravi','Sen','2004-10-11',20),
    (3,'Ira','Ray','2005-06-30',10);
INSERT INTO student_phone VALUES
    (1,'9000000011'), (1,'9000000012'), (2,'9000000021');
INSERT INTO company VALUES (1,'North Labs'), (2,'Orbit Systems');
INSERT INTO job VALUES
    (11,1,'Data Analyst','2026-07-07'), (12,2,'Developer','2026-07-11'),
    (13,1,'QA Engineer','2026-07-20');
INSERT INTO application VALUES
    (101,1,11,'2026-06-01','Selected'),
    (102,1,12,'2026-06-03','Applied'),
    (103,2,11,'2026-06-05','Interviewing');
INSERT INTO interview VALUES
    (101,1,'2026-06-10 10:00','Passed'), (101,2,'2026-06-12 11:30','Passed'),
    (103,1,'2026-06-15 14:30','Pending');

-- Derive age at the application date rather than storing a changing number.
SELECT a.application_id, concat_ws(' ',s.first_name,s.last_name) AS student,
       extract(year FROM age(a.applied_on, s.birth_date)) AS age_at_application,
       c.company_name, j.title, a.status,
       (SELECT count(*) FROM interview i
        WHERE i.application_id = a.application_id) AS rounds
FROM application a JOIN student s USING (student_id)
JOIN job j USING (job_id) JOIN company c USING (company_id)
ORDER BY a.application_id;

SELECT j.job_id, j.title, count(a.application_id) AS applications
FROM job j LEFT JOIN application a USING (job_id)
GROUP BY j.job_id, j.title ORDER BY j.job_id;
COMMIT;
