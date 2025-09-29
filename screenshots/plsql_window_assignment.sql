
-- =========================================================================
-- PL/SQL Window Functions Assignment
-- Schema + Sample Data + Example Window-Function Queries
-- Save as plsql_window_assignment.sql and run in Oracle SQL Developer (Run as Script / F5)
-- =========================================================================

/* ---------- Cleanup if tables already exist (safe drop) ---------- */
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE transactions CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN
  IF SQLCODE != -942 THEN RAISE; END IF;
END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE products CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN
  IF SQLCODE != -942 THEN RAISE; END IF;
END;
/
BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE customers CASCADE CONSTRAINTS';
EXCEPTION WHEN OTHERS THEN
  IF SQLCODE != -942 THEN RAISE; END IF;
END;
/
-- =========================================================================
-- 1. Create tables
-- =========================================================================
CREATE TABLE customers (
  customer_id NUMBER PRIMARY KEY,
  name        VARCHAR2(100) NOT NULL,
  region      VARCHAR2(50)
);

CREATE TABLE products (
  product_id NUMBER PRIMARY KEY,
  name       VARCHAR2(100) NOT NULL,
  category   VARCHAR2(50)
);

CREATE TABLE transactions (
  transaction_id NUMBER PRIMARY KEY,
  customer_id    NUMBER NOT NULL,
  product_id     NUMBER NOT NULL,
  sale_date      DATE NOT NULL,
  amount         NUMBER(12,2) NOT NULL,
  CONSTRAINT fk_trans_cust FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  CONSTRAINT fk_trans_prod FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- =========================================================================
-- 2. Insert sample data
-- (A modest dataset spanning several months to demonstrate window functions)
-- =========================================================================

-- customers
INSERT INTO customers VALUES (1001, 'John Doe', 'Kigali');
INSERT INTO customers VALUES (1002, 'Jane Smith', 'Huye');
INSERT INTO customers VALUES (1003, 'Alice Niyonzima', 'Musanze');
INSERT INTO customers VALUES (1004, 'Paul Kamanzi', 'Rubavu');
INSERT INTO customers VALUES (1005, 'Marie Uwamahoro', 'Nyagatare');
INSERT INTO customers VALUES (1006, 'Eric Mugisha', 'Rusizi');
INSERT INTO customers VALUES (1007, 'Kevin Uwizeyimana', 'Rwamagana');
INSERT INTO customers VALUES (1008, 'Sarah Karekezi', 'Gisenyi');

-- products
INSERT INTO products VALUES (2001, 'Coffee Beans', 'Beverages');
INSERT INTO products VALUES (2002, 'Ground Coffee', 'Beverages');
INSERT INTO products VALUES (2003, 'Tea', 'Beverages');
INSERT INTO products VALUES (2004, 'Sugar', 'Grocery');
INSERT INTO products VALUES (2005, 'Milk', 'Dairy');
INSERT INTO products VALUES (2006, 'Biscuits', 'Snacks');

-- transactions (transaction_id, customer_id, product_id, sale_date, amount)
INSERT INTO transactions VALUES (3001, 1001, 2001, DATE '2024-01-05', 25000);
INSERT INTO transactions VALUES (3002, 1002, 2002, DATE '2024-01-08', 15000);
INSERT INTO transactions VALUES (3003, 1001, 2003, DATE '2024-02-10', 12000);
INSERT INTO transactions VALUES (3004, 1003, 2001, DATE '2024-02-15', 30000);
INSERT INTO transactions VALUES (3005, 1004, 2004, DATE '2024-03-03', 8000);
INSERT INTO transactions VALUES (3006, 1005, 2005, DATE '2024-03-10', 5000);
INSERT INTO transactions VALUES (3007, 1001, 2001, DATE '2024-03-25', 22000);
INSERT INTO transactions VALUES (3008, 1002, 2006, DATE '2024-04-05', 7000);
INSERT INTO transactions VALUES (3009, 1006, 2002, DATE '2024-04-07', 14000);
INSERT INTO transactions VALUES (3010, 1007, 2001, DATE '2024-04-20', 18000);
INSERT INTO transactions VALUES (3011, 1008, 2003, DATE '2024-05-02', 10000);
INSERT INTO transactions VALUES (3012, 1003, 2006, DATE '2024-05-10', 6000);
INSERT INTO transactions VALUES (3013, 1001, 2002, DATE '2024-05-15', 9000);
INSERT INTO transactions VALUES (3014, 1002, 2001, DATE '2024-06-01', 20000);
INSERT INTO transactions VALUES (3015, 1004, 2005, DATE '2024-06-05', 4000);
INSERT INTO transactions VALUES (3016, 1005, 2003, DATE '2024-06-10', 11000);
INSERT INTO transactions VALUES (3017, 1006, 2004, DATE '2024-06-15', 3000);
INSERT INTO transactions VALUES (3018, 1007, 2002, DATE '2024-06-20', 12000);
INSERT INTO transactions VALUES (3019, 1008, 2001, DATE '2024-06-22', 17000);
INSERT INTO transactions VALUES (3020, 1001, 2004, DATE '2024-06-25', 6000);
INSERT INTO transactions VALUES (3021, 1002, 2005, DATE '2024-05-20', 3000);
INSERT INTO transactions VALUES (3022, 1003, 2001, DATE '2024-03-11', 10000);
INSERT INTO transactions VALUES (3023, 1002, 2002, DATE '2024-02-20', 8000);
INSERT INTO transactions VALUES (3024, 1004, 2006, DATE '2024-01-25', 9000);

COMMIT;

-- Quick checks
-- See customers
-- SELECT * FROM customers ORDER BY customer_id;
-- SELECT * FROM products ORDER BY product_id;
-- SELECT * FROM transactions ORDER BY sale_date;

-- =========================================================================
-- 3. Example queries demonstrating the 4 categories of window functions
--    (Ranking, Aggregate frames, Navigation, Distribution)
-- =========================================================================

-- ---------- 3.1 Ranking: Top 5 products per region and quarter (RANK)
WITH product_region_sales AS (
  SELECT
    c.region,
    p.name AS product_name,
    TO_CHAR(t.sale_date, 'YYYY-"Q"Q') AS sale_quarter,
    SUM(t.amount) AS total_sales
  FROM transactions t
  JOIN customers c ON t.customer_id = c.customer_id
  JOIN products p ON t.product_id = p.product_id
  GROUP BY c.region, p.name, TO_CHAR(t.sale_date, 'YYYY-"Q"Q')
)
SELECT region, sale_quarter, product_name, total_sales, sales_rank
FROM (
  SELECT prs.*,
         RANK() OVER (PARTITION BY region, sale_quarter ORDER BY total_sales DESC) AS sales_rank
  FROM product_region_sales prs
)
WHERE sales_rank <= 5
ORDER BY region, sale_quarter, sales_rank;

-- ---------- 3.2 Aggregate (running totals & frames) ----------
-- Running total of sales by month (global)
SELECT
  TRUNC(sale_date, 'MM') AS month_start,
  SUM(amount) AS total_month,
  SUM(SUM(amount)) OVER (ORDER BY TRUNC(sale_date,'MM') ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total
FROM transactions
GROUP BY TRUNC(sale_date,'MM')
ORDER BY month_start;

-- Running total per customer (ordered by date)
SELECT
  t.transaction_id,
  t.customer_id,
  t.sale_date,
  t.amount,
  SUM(t.amount) OVER (PARTITION BY t.customer_id ORDER BY t.sale_date
                      ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total_per_customer
FROM transactions t
ORDER BY t.customer_id, t.sale_date;

-- 3-row moving average (by transaction ordering) for each customer
SELECT
  t.customer_id,
  t.sale_date,
  t.amount,
  AVG(t.amount) OVER (PARTITION BY t.customer_id ORDER BY t.sale_date
                      ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS moving_avg_3_txns
FROM transactions t
ORDER BY t.customer_id, t.sale_date;

-- 3-month moving average based on monthly totals (customer-level)
WITH monthly AS (
  SELECT TRUNC(sale_date,'MM') month_start, customer_id, SUM(amount) total
  FROM transactions
  GROUP BY TRUNC(sale_date,'MM'), customer_id
)
SELECT month_start, customer_id, total,
       AVG(total) OVER (PARTITION BY customer_id ORDER BY month_start ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS moving_avg_3_months
FROM monthly
ORDER BY customer_id, month_start;

-- ---------- 3.3 Navigation: LAG / LEAD (month-over-month growth example) ----------
WITH monthly_totals AS (
  SELECT TRUNC(sale_date,'MM') month_start, SUM(amount) total
  FROM transactions
  GROUP BY TRUNC(sale_date,'MM')
)
SELECT
  month_start,
  total,
  LAG(total) OVER (ORDER BY month_start) AS prev_total,
  ROUND(
    CASE WHEN LAG(total) OVER (ORDER BY month_start) IS NULL THEN NULL
         WHEN LAG(total) OVER (ORDER BY month_start) = 0 THEN NULL
         ELSE (total - LAG(total) OVER (ORDER BY month_start)) / LAG(total) OVER (ORDER BY month_start) * 100
    END, 2) AS pct_change
FROM monthly_totals
ORDER BY month_start;

-- Example: previous transaction amount per customer (per-customer navigation)
SELECT
  transaction_id,
  customer_id,
  sale_date,
  amount,
  LAG(amount) OVER (PARTITION BY customer_id ORDER BY sale_date) AS prev_amount,
  amount - LAG(amount) OVER (PARTITION BY customer_id ORDER BY sale_date) AS diff_amount
FROM transactions
ORDER BY customer_id, sale_date;

-- ---------- 3.4 Distribution: NTILE and CUME_DIST (customer segmentation) ----------
WITH customer_revenue AS (
  SELECT c.customer_id, c.name, SUM(t.amount) AS total_revenue
  FROM customers c
  LEFT JOIN transactions t ON c.customer_id = t.customer_id
  GROUP BY c.customer_id, c.name
)
SELECT customer_id, name, total_revenue,
       NTILE(4) OVER (ORDER BY total_revenue DESC) AS revenue_quartile,
       CUME_DIST() OVER (ORDER BY total_revenue DESC) AS cumulative_dist,
       ROW_NUMBER() OVER (ORDER BY total_revenue DESC) AS rn,
       RANK() OVER (ORDER BY total_revenue DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY total_revenue DESC) AS dense_rnk,
       PERCENT_RANK() OVER (ORDER BY total_revenue DESC) AS pct_rank
FROM customer_revenue
ORDER BY total_revenue DESC NULLS LAST;

-- =========================================================================
-- 4. Helpful validation queries (integrity checks)
-- =========================================================================
-- 1) Are there transactions referencing missing customers/products?
SELECT COUNT(*) AS missing_customers
FROM transactions t
LEFT JOIN customers c ON t.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

SELECT COUNT(*) AS missing_products
FROM transactions t
LEFT JOIN products p ON t.product_id = p.product_id
WHERE p.product_id IS NULL;

-- 2) Total revenue by customer (quick check)
SELECT c.customer_id, c.name, SUM(t.amount) total_revenue
FROM customers c
LEFT JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.customer_id, c.name
ORDER BY total_revenue DESC;

-- =========================================================================
-- Notes & tips:
-- - Run the whole file in SQL Developer using "Run Script" (F5) so you can see output for queries.
-- - For single-query exploration, run the highlighted statement (Ctrl+Enter).
-- - To take screenshots for your assignment: run the query, ensure results grid is visible, then use Snipping Tool or PrtSc.
-- - If you prefer automatic ID generation, replace the numeric PKs with identity columns or sequences:
--   Example (12c+): customer_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY
--   Or create a sequence + trigger for older versions.
-- - If you try to create a new database user and the database returns ORA-65096, this usually means you're connected to the CDB root.
--   It's simpler for students to use their existing schema in SQL Developer rather than creating a new common user.
-- =========================================================================
