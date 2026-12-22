-- Name: Riya Pandey
-- Roll Number: RU-25-11188
-- Unit Number: 4
-- Question Number: 4.2
-- Practical Title: Normalization Case Study: 1NF to BCNF

-- One product occurs once per order. The catalogue price is fixed for this case.
BEGIN;
CREATE SCHEMA u4q2;
SET LOCAL search_path = u4q2, pg_catalog;

-- 1NF. Each row describes one order line. All cells contain single values.
CREATE TABLE order_1nf (
    order_id integer,
    order_date date NOT NULL,
    customer_id integer NOT NULL,
    customer_name text NOT NULL,
    customer_city text NOT NULL,
    product_id integer,
    product_name text NOT NULL,
    unit_price numeric(10,2) NOT NULL CHECK (unit_price >= 0),
    quantity integer NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id)
);
INSERT INTO order_1nf VALUES
    (101,'2026-01-02',1,'Ira','Pune',11,'Pen',20,3),
    (101,'2026-01-02',1,'Ira','Pune',12,'Book',100,2),
    (102,'2026-01-05',2,'Dev','Delhi',11,'Pen',20,5),
    (103,'2026-01-08',1,'Ira','Pune',13,'Bag',500,1);

-- 2NF. Remove attributes that depend on only order_id or only product_id.
CREATE TABLE order_2nf (
    order_id integer PRIMARY KEY,
    order_date date NOT NULL,
    customer_id integer NOT NULL,
    customer_name text NOT NULL,
    customer_city text NOT NULL
);
CREATE TABLE product (
    product_id integer PRIMARY KEY,
    product_name text NOT NULL,
    unit_price numeric(10,2) NOT NULL CHECK (unit_price >= 0)
);
CREATE TABLE order_line (
    order_id integer,
    product_id integer REFERENCES product,
    quantity integer NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id),
    CONSTRAINT intermediate_order_fk FOREIGN KEY (order_id) REFERENCES order_2nf
);
INSERT INTO order_2nf
SELECT DISTINCT order_id, order_date, customer_id, customer_name, customer_city FROM order_1nf;
INSERT INTO product
SELECT DISTINCT product_id, product_name, unit_price FROM order_1nf;
INSERT INTO order_line
SELECT order_id, product_id, quantity FROM order_1nf;

-- 3NF and BCNF. Move customer details out of the order header.
CREATE TABLE customer (
    customer_id integer PRIMARY KEY,
    customer_name text NOT NULL,
    customer_city text NOT NULL
);
CREATE TABLE orders (
    order_id integer PRIMARY KEY,
    order_date date NOT NULL,
    customer_id integer NOT NULL REFERENCES customer
);
INSERT INTO customer SELECT DISTINCT customer_id, customer_name, customer_city FROM order_2nf;
INSERT INTO orders SELECT order_id, order_date, customer_id FROM order_2nf;
ALTER TABLE order_line DROP CONSTRAINT intermediate_order_fk,
    ADD CONSTRAINT order_line_order_fk FOREIGN KEY (order_id) REFERENCES orders;

-- order_1nf and order_2nf are teaching snapshots only.
CREATE VIEW rebuilt AS
SELECT o.order_id, o.order_date, c.customer_id, c.customer_name, c.customer_city,
       p.product_id, p.product_name, p.unit_price, l.quantity
FROM orders o JOIN customer c USING (customer_id)
JOIN order_line l USING (order_id) JOIN product p USING (product_id);

SELECT (SELECT count(*) FROM customer) AS customers,
       (SELECT count(*) FROM orders) AS orders,
       (SELECT count(*) FROM product) AS products,
       (SELECT count(*) FROM order_line) AS lines;

-- Both differences must be empty, including differences in multiplicity.
SELECT 'missing' AS difference, count(*) AS row_count
FROM (SELECT * FROM order_1nf EXCEPT ALL SELECT * FROM rebuilt) m
UNION ALL
SELECT 'extra', count(*)
FROM (SELECT * FROM rebuilt EXCEPT ALL SELECT * FROM order_1nf) e
ORDER BY difference;

SELECT order_id, sum(unit_price * quantity) AS order_total
FROM rebuilt GROUP BY order_id ORDER BY order_id;
COMMIT;
