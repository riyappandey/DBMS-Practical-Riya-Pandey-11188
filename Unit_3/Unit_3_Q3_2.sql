-- Name: Riya Pandey
-- Roll Number: RU-25-11188
-- Unit Number: 3
-- Question Number: 3.2
-- Practical Title: Retail Analytics Using Joins, Subqueries & Aggregates

-- All amounts are in INR. Every order in this exercise is a completed sale.
BEGIN;
CREATE SCHEMA u3q2;
SET LOCAL search_path = u3q2, pg_catalog;

CREATE TABLE customer (
    customer_id integer PRIMARY KEY,
    customer_name varchar(80) NOT NULL
);
CREATE TABLE product (
    product_id integer PRIMARY KEY,
    product_name varchar(80) UNIQUE NOT NULL,
    category varchar(50) NOT NULL,
    list_price numeric(10,2) NOT NULL CHECK (list_price >= 0)
);
CREATE TABLE orders (
    order_id integer PRIMARY KEY,
    customer_id integer NOT NULL REFERENCES customer,
    order_date date NOT NULL
);
CREATE TABLE order_item (
    order_id integer REFERENCES orders,
    product_id integer REFERENCES product,
    quantity integer NOT NULL CHECK (quantity > 0),
    unit_price numeric(10,2) NOT NULL CHECK (unit_price >= 0),
    PRIMARY KEY (order_id, product_id)
);

INSERT INTO customer VALUES (1,'Asha'), (2,'Dev'), (3,'Ira'), (4,'Noor'), (5,'Ravi');
INSERT INTO product VALUES
    (11,'Keyboard','Electronics',1200), (12,'Mouse','Electronics',500),
    (13,'Notebook','Stationery',100), (14,'Pen','Stationery',50),
    (15,'Lamp','Home',800), (16,'Tray','Home',300);
INSERT INTO orders VALUES
    (101,1,'2026-01-05'), (102,2,'2026-01-20'), (103,1,'2026-02-02'),
    (104,3,'2026-02-16'), (105,4,'2026-03-01'), (106,2,'2026-03-12');
INSERT INTO order_item VALUES
    (101,11,1,1200), (101,12,2,500),
    (102,13,4,100), (102,14,2,50),
    (103,15,2,800), (103,13,1,100),
    (104,12,1,500), (104,14,4,50),
    (105,11,2,1100), (105,15,1,800),
    (106,13,5,100);

-- Use the price paid on the line. Order 105 includes a discounted keyboard.
CREATE VIEW order_totals AS
SELECT o.order_id, o.customer_id, o.order_date,
       sum(i.quantity * i.unit_price) AS amount
FROM orders o INNER JOIN order_item i USING (order_id)
GROUP BY o.order_id, o.customer_id, o.order_date;

-- 1. Aggregate orders before counting, so multi-item orders count once.
CREATE VIEW customer_totals AS
SELECT c.customer_id, c.customer_name, count(t.order_id) AS orders_placed,
       coalesce(sum(t.amount),0.00) AS spent
FROM customer c LEFT JOIN order_totals t USING (customer_id)
GROUP BY c.customer_id, c.customer_name;
SELECT * FROM customer_totals ORDER BY customer_id;

-- 2. Correlated anti-subquery for an unsold product.
SELECT p.product_id, p.product_name
FROM product p
WHERE NOT EXISTS (SELECT 1 FROM order_item i WHERE i.product_id = p.product_id)
ORDER BY p.product_id;

-- 3. Scalar subquery retains all orders tied for the maximum.
SELECT t.order_id, c.customer_name, t.amount
FROM order_totals t INNER JOIN customer c USING (customer_id)
WHERE t.amount = (SELECT max(amount) FROM order_totals)
ORDER BY t.order_id;

-- 4. Use both year and month, so different years cannot merge.
SELECT to_char(order_date,'YYYY-MM') AS month, sum(amount) AS revenue
FROM order_totals GROUP BY to_char(order_date,'YYYY-MM') ORDER BY month;

-- 5. Category totals at line level.
SELECT p.category, sum(i.quantity) AS units, sum(i.quantity * i.unit_price) AS sales
FROM product p INNER JOIN order_item i USING (product_id)
GROUP BY p.category ORDER BY p.category;

-- 6. The comparison population includes registered customers with zero orders.
SELECT c.customer_id, c.customer_name, sum(t.amount) AS spent
FROM customer c INNER JOIN order_totals t USING (customer_id)
GROUP BY c.customer_id, c.customer_name
HAVING sum(t.amount) > (SELECT avg(spent) FROM customer_totals)
ORDER BY spent DESC, c.customer_id;
COMMIT;
