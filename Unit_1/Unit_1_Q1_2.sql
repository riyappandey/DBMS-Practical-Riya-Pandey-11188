-- Name: Riya Pandey
-- Roll Number: RU-25-11188
-- Unit Number: 1
-- Question Number: 1.2
-- Practical Title: Relational Database Design for a Clinic

-- The data dictionary and schema/instance comparison are in this unit's README.
BEGIN;
CREATE SCHEMA u1q2;
SET LOCAL search_path = u1q2, pg_catalog;

CREATE TABLE patient (
    patient_id integer PRIMARY KEY,
    full_name varchar(90) NOT NULL,
    birth_date date NOT NULL,
    phone varchar(16) NOT NULL
);
CREATE TABLE doctor (
    doctor_id integer PRIMARY KEY,
    full_name varchar(90) NOT NULL,
    specialty varchar(60) NOT NULL,
    registration_no varchar(20) NOT NULL UNIQUE
);
-- A slot has a fixed start and duration. One patient and one doctor per slot.
CREATE TABLE appointment (
    appointment_id integer PRIMARY KEY,
    patient_id integer NOT NULL REFERENCES patient,
    doctor_id integer NOT NULL REFERENCES doctor,
    starts_at timestamp NOT NULL,
    status varchar(12) NOT NULL CHECK (status IN ('Booked','Completed')),
    UNIQUE (doctor_id, starts_at),
    UNIQUE (patient_id, starts_at)
);
CREATE TABLE prescription (
    appointment_id integer REFERENCES appointment,
    line_no smallint CHECK (line_no > 0),
    item_name varchar(80) NOT NULL,
    directions text NOT NULL,
    PRIMARY KEY (appointment_id, line_no)
);
CREATE TABLE bill (
    bill_id integer PRIMARY KEY,
    appointment_id integer NOT NULL UNIQUE REFERENCES appointment,
    amount numeric(10,2) NOT NULL CHECK (amount >= 0),
    paid numeric(10,2) NOT NULL DEFAULT 0 CHECK (paid BETWEEN 0 AND amount),
    balance numeric(10,2) GENERATED ALWAYS AS (amount - paid) STORED
);

INSERT INTO patient VALUES
    (1,'Nila Singh','2002-03-14','9000000001'),
    (2,'Dev Roy','1995-09-08','9000000002');
INSERT INTO doctor VALUES
    (10,'Dr Sen','General medicine','REG10'),
    (20,'Dr Das','Dermatology','REG20');
INSERT INTO appointment VALUES
    (101,1,10,'2026-02-02 09:00','Completed'),
    (102,2,20,'2026-02-02 09:00','Completed'),
    (103,1,20,'2026-02-03 11:00','Booked');
-- Fictional item names for a records-management example.
INSERT INTO prescription VALUES
    (101,1,'Sample A','Instruction sheet A'),
    (101,2,'Sample B','Instruction sheet B'),
    (102,1,'Sample C','Instruction sheet C');
INSERT INTO bill (bill_id, appointment_id, amount, paid) VALUES
    (501,101,800,500), (502,102,600,600);

-- One row per visit, including an unbilled booking. Count items before joining.
SELECT a.appointment_id, p.full_name AS patient, d.full_name AS doctor,
       a.status, coalesce(x.items,0) AS items, b.balance
FROM appointment a
JOIN patient p USING (patient_id)
JOIN doctor d USING (doctor_id)
LEFT JOIN (SELECT appointment_id, count(*) AS items
           FROM prescription GROUP BY appointment_id) x USING (appointment_id)
LEFT JOIN bill b USING (appointment_id)
ORDER BY a.appointment_id;

SELECT sum(amount) AS billed, sum(paid) AS collected, sum(balance) AS outstanding
FROM bill;
COMMIT;
