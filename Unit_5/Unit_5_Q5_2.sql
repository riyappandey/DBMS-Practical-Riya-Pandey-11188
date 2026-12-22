-- Name: Riya Pandey
-- Roll Number: RU-25-11188
-- Unit Number: 5
-- Question Number: 5.2
-- Practical Title: Automated Audit Trail Using Triggers

-- Isolated lab only. Run the whole file as a lab superuser in one session.
-- It deliberately rolls back at the end, including the three NOLOGIN roles.
BEGIN;
CREATE ROLE dbms11188_admin NOLOGIN;
CREATE ROLE dbms11188_manager NOLOGIN;
CREATE ROLE dbms11188_auditor NOLOGIN;
CREATE SCHEMA u5q2 AUTHORIZATION dbms11188_admin;
SET LOCAL ROLE dbms11188_admin;

REVOKE ALL ON SCHEMA u5q2 FROM PUBLIC;
CREATE TABLE u5q2.product (
    product_id integer PRIMARY KEY,
    product_name text UNIQUE NOT NULL,
    stock integer NOT NULL CHECK (stock >= 0),
    price numeric(10,2) NOT NULL CHECK (price >= 0)
);
-- Do not reference the live row by FK. Audit history must survive deletion.
CREATE TABLE u5q2.product_audit (
    audit_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id integer NOT NULL,
    operation text NOT NULL CHECK (operation IN ('UPDATE','DELETE')),
    old_stock integer NOT NULL,
    new_stock integer,
    old_price numeric(10,2) NOT NULL,
    new_price numeric(10,2),
    changed_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    database_user name NOT NULL,
    acting_role text NOT NULL
);
REVOKE ALL ON u5q2.product, u5q2.product_audit FROM PUBLIC;

-- The owner writes the audit row. The manager needs no direct audit-table rights.
-- SESSION_USER is the login. The role setting records the explicit SET ROLE.
CREATE FUNCTION u5q2.record_product_change() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, pg_temp
AS $audit$
DECLARE
    actor text := coalesce(nullif(current_setting('role'),'none'),SESSION_USER::text);
BEGIN
    IF TG_OP = 'DELETE' THEN
        INSERT INTO u5q2.product_audit
            (product_id,operation,old_stock,new_stock,old_price,new_price,database_user,acting_role)
        VALUES (OLD.product_id,TG_OP,OLD.stock,NULL,OLD.price,NULL,SESSION_USER,actor);
        RETURN OLD;
    END IF;
    IF OLD.stock IS DISTINCT FROM NEW.stock OR OLD.price IS DISTINCT FROM NEW.price THEN
        INSERT INTO u5q2.product_audit
            (product_id,operation,old_stock,new_stock,old_price,new_price,database_user,acting_role)
        VALUES (OLD.product_id,TG_OP,OLD.stock,NEW.stock,OLD.price,NEW.price,SESSION_USER,actor);
    END IF;
    RETURN NEW;
END;
$audit$;
REVOKE ALL ON FUNCTION u5q2.record_product_change() FROM PUBLIC;
CREATE TRIGGER product_changes
AFTER UPDATE OF stock, price OR DELETE ON u5q2.product
FOR EACH ROW EXECUTE FUNCTION u5q2.record_product_change();

GRANT USAGE ON SCHEMA u5q2 TO dbms11188_manager, dbms11188_auditor;
GRANT SELECT ON u5q2.product TO dbms11188_manager, dbms11188_auditor;
GRANT UPDATE (stock, price) ON u5q2.product TO dbms11188_manager;
GRANT SELECT ON u5q2.product_audit TO dbms11188_auditor;

INSERT INTO u5q2.product VALUES (1,'Mouse',10,500), (2,'Lamp',4,800);

SET LOCAL ROLE dbms11188_manager;
UPDATE u5q2.product SET stock = 8 WHERE product_id = 1;
UPDATE u5q2.product SET price = 550 WHERE product_id = 1;
UPDATE u5q2.product SET stock = stock WHERE product_id = 1; -- No change.
DO $manager_tests$
BEGIN
    BEGIN
        DELETE FROM u5q2.product WHERE product_id = 2;
        RAISE EXCEPTION 'Manager was able to delete';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE '42501: manager cannot delete a product';
    END;
    BEGIN
        UPDATE u5q2.product_audit SET old_stock = 999;
        RAISE EXCEPTION 'Manager could alter history';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE '42501: manager cannot edit history';
    END;
END;
$manager_tests$;

SET LOCAL ROLE dbms11188_admin;
DELETE FROM u5q2.product WHERE product_id = 2;

-- The trial update and its history row must disappear together.
SAVEPOINT trial;
UPDATE u5q2.product SET price = 999 WHERE product_id = 1;
SELECT count(*) AS audit_rows_in_trial FROM u5q2.product_audit;
ROLLBACK TO SAVEPOINT trial;
RELEASE SAVEPOINT trial;

SET LOCAL ROLE dbms11188_auditor;
DO $auditor_test$
BEGIN
    BEGIN
        UPDATE u5q2.product SET stock = 0 WHERE product_id = 1;
        RAISE EXCEPTION 'Auditor was able to edit stock';
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE '42501: auditor cannot update a product';
    END;
END;
$auditor_test$;
SELECT product_id, product_name, stock, price FROM u5q2.product ORDER BY product_id;
SELECT audit_id, product_id, operation, old_stock, new_stock, old_price, new_price,
       changed_at, database_user, acting_role
FROM u5q2.product_audit ORDER BY audit_id;

-- Compare the entire set of observed changes to the intended transitions.
WITH expected (product_id, operation, old_stock, new_stock, old_price, new_price, acting_role) AS (
    VALUES (1,'UPDATE',10,8,500,500,'dbms11188_manager'),
           (1,'UPDATE',8,8,500,550,'dbms11188_manager'),
           (2,'DELETE',4,NULL,800,NULL,'dbms11188_admin')
), actual AS (
    SELECT product_id, operation, old_stock, new_stock, old_price, new_price, acting_role
    FROM u5q2.product_audit
)
SELECT (SELECT count(*) FROM actual) AS audit_rows,
       NOT EXISTS (SELECT * FROM expected EXCEPT ALL SELECT * FROM actual)
       AND NOT EXISTS (SELECT * FROM actual EXCEPT ALL SELECT * FROM expected)
       AS exact_match;

RESET ROLE;
ROLLBACK;
