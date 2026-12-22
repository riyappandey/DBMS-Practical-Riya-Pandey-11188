-- Name: Riya Pandey
-- Roll Number: RU-25-11188
-- Unit Number: 5
-- Question Number: 5.1
-- Practical Title: PL/pgSQL Stored Procedure & Function Toolkit

-- Monthly figures are in INR. Payroll is recorded once per employee and month.
BEGIN;
CREATE SCHEMA u5q1;
SET LOCAL search_path = u5q1, pg_catalog;

CREATE TABLE employee (
    employee_id integer PRIMARY KEY,
    full_name text NOT NULL,
    department text NOT NULL CHECK (btrim(department) <> ''),
    basic_pay numeric(12,2) NOT NULL CHECK (basic_pay > 0),
    allowances numeric(12,2) NOT NULL DEFAULT 0 CHECK (allowances >= 0),
    deductions numeric(12,2) NOT NULL DEFAULT 0 CHECK (deductions >= 0),
    CHECK (deductions <= basic_pay + allowances)
);
CREATE TABLE salary_transaction (
    employee_id integer REFERENCES employee,
    pay_month date CHECK (extract(day FROM pay_month) = 1),
    basic_pay numeric(12,2) NOT NULL,
    allowances numeric(12,2) NOT NULL,
    deductions numeric(12,2) NOT NULL,
    net_pay numeric(13,2) NOT NULL CHECK (net_pay >= 0),
    PRIMARY KEY (employee_id, pay_month),
    CHECK (net_pay = basic_pay + allowances - deductions)
);
INSERT INTO employee VALUES
    (1,'Asha','IT',50000,8000,3500),
    (2,'Dev','IT',42000,5000,2000),
    (3,'Tara','HR',39000,4000,1500);

CREATE FUNCTION net_salary(p_basic numeric, p_allowances numeric, p_deductions numeric)
RETURNS numeric LANGUAGE plpgsql IMMUTABLE
AS $salary$
BEGIN
    IF p_basic IS NULL OR p_allowances IS NULL OR p_deductions IS NULL
       OR p_basic <= 0 OR p_allowances < 0 OR p_deductions < 0 THEN
        RAISE EXCEPTION 'Supply positive basic pay and nonnegative allowances and deductions'
            USING ERRCODE = '22023';
    ELSIF p_deductions > p_basic + p_allowances THEN
        RAISE EXCEPTION 'Deductions exceed gross salary' USING ERRCODE = '22023';
    ELSE
        RETURN round(p_basic + p_allowances - p_deductions, 2);
    END IF;
END;
$salary$;

CREATE PROCEDURE process_payroll(p_dept text, p_month date)
LANGUAGE plpgsql SET search_path = pg_catalog, u5q1
AS $payroll$
DECLARE
    staff CURSOR (dept text) FOR
        SELECT * FROM u5q1.employee WHERE department = dept ORDER BY employee_id;
    amount numeric(13,2);
    processed integer := 0;
    total numeric := 0;
BEGIN
    IF p_month IS NULL OR extract(day FROM p_month) <> 1 THEN
        RAISE EXCEPTION 'Use the first day of the payroll month' USING ERRCODE = '22023';
    END IF;
    -- The cursor FOR loop opens and closes staff automatically.
    FOR emp IN staff(p_dept) LOOP
        amount := u5q1.net_salary(emp.basic_pay, emp.allowances, emp.deductions);
        INSERT INTO u5q1.salary_transaction
            (employee_id, pay_month, basic_pay, allowances, deductions, net_pay)
        VALUES (emp.employee_id, p_month, emp.basic_pay, emp.allowances, emp.deductions, amount);
        processed := processed + 1;
        total := total + amount;
    END LOOP;
    IF processed = 0 THEN
        RAISE EXCEPTION 'No employees in department %', p_dept USING ERRCODE = '22023';
    ELSE
        RAISE NOTICE '% employees processed, net total %', processed, total;
    END IF;
EXCEPTION WHEN unique_violation THEN
    -- The exception block unwinds all inserts from this attempt.
    RAISE EXCEPTION 'Duplicate payroll for department % in %', p_dept, p_month
        USING ERRCODE = '23505';
END;
$payroll$;

SELECT net_salary(50000,8000,3500) AS example_net_pay;
CALL process_payroll(p_dept => 'IT', p_month => DATE '2026-04-01');

DO $tests$
BEGIN
    BEGIN
        PERFORM u5q1.net_salary(5000,500,6000);
        RAISE EXCEPTION 'Excess deductions accepted';
    EXCEPTION WHEN invalid_parameter_value THEN
        RAISE NOTICE '22023: excess deductions rejected';
    END;
    BEGIN
        CALL u5q1.process_payroll('IT', DATE '2026-04-15');
        RAISE EXCEPTION 'Non-month-start date accepted';
    EXCEPTION WHEN invalid_parameter_value THEN
        RAISE NOTICE '22023: invalid month rejected';
    END;
    BEGIN
        CALL u5q1.process_payroll('Unknown', DATE '2026-04-01');
        RAISE EXCEPTION 'Empty department accepted';
    EXCEPTION WHEN invalid_parameter_value THEN
        RAISE NOTICE '22023: empty department rejected';
    END;
    BEGIN
        CALL u5q1.process_payroll('IT', DATE '2026-04-01');
        RAISE EXCEPTION 'Duplicate payroll accepted';
    EXCEPTION WHEN unique_violation THEN
        RAISE NOTICE '23505: duplicate payroll rejected';
    END;
END;
$tests$;

SELECT t.employee_id, e.full_name, t.pay_month, t.net_pay
FROM salary_transaction t JOIN employee e USING (employee_id) ORDER BY t.employee_id;
SELECT count(*) AS payslips, sum(net_pay) AS total_net FROM salary_transaction;
COMMIT;
