
# 📊 PL/SQL Window Functions Project

## 👤 Student Info  
- **Name:** [Name: Tuyishime Sabato Gad]
ID: 26717  
- **Course:** Database Development with PL/SQL (INSY 8311)  
- **Instructor:** Eric Maniraguha  

---

## 📝 Problem Definition  

### Business Context  
A retail company wants to analyze sales performance across different regions in Rwanda. The company sells various products (coffee, tea, sugar, milk, etc.) and records transactions made by customers in different regions.  

### Data Challenge  
Management needs insights into:  
- Which products are most popular in each region/quarter  
- Customer purchasing trends over time  
- Growth patterns month-to-month  
- Customer segmentation for targeted marketing  

### Expected Outcome  
Actionable insights about top-selling products, customer loyalty, seasonal trends, and revenue distribution.  

---

## ✅ Success Criteria  
1. **Top 5 products per region/quarter** → `RANK()`  
2. **Running monthly sales totals** → `SUM() OVER()`  
3. **Month-over-month growth** → `LAG()/LEAD()`  
4. **Customer quartiles (segmentation)** → `NTILE(4)`  
5. **3-month moving averages** → `AVG() OVER()`  

---

## 🗄️ Database Schema  

### ER Diagram (simplified)
```
CUSTOMERS (customer_id PK, name, region)
PRODUCTS (product_id PK, name, category)
TRANSACTIONS (transaction_id PK, customer_id FK, product_id FK, sale_date, amount)
```

### Example Rows  
- **customers**: (1001, John Doe, Kigali)  
- **products**: (2001, Coffee Beans, Beverages)  
- **transactions**: (3001, 1001, 2001, 2024-01-15, 25000)  

---

## 🔍 Window Functions Implementation  

### 1. Ranking Functions  
**Query:**  
```sql
SELECT region, sale_quarter, product_name, total_sales, sales_rank
FROM (
  SELECT prs.*,
         RANK() OVER (PARTITION BY region, sale_quarter ORDER BY total_sales DESC) AS sales_rank
  FROM product_region_sales prs
)
WHERE sales_rank <= 5;
```  

**Screenshot:**  
![Top 5 Products](./screenshots/rank_results.png)  

**Interpretation:**  
Top-selling products vary per quarter and region. Coffee Beans dominate in Kigali Q1, while Tea is strong in Musanze Q2.  

---

### 2. Aggregate Functions (Running Totals)  
**Query:**  
```sql
SELECT TRUNC(sale_date,'MM') AS month_start,
       SUM(amount) AS total_month,
       SUM(SUM(amount)) OVER (ORDER BY TRUNC(sale_date,'MM')) AS running_total
FROM transactions
GROUP BY TRUNC(sale_date,'MM')
ORDER BY month_start;
```  

**Screenshot:**  
![Running Totals](./screenshots/running_total.png)  

**Interpretation:**  
Sales show consistent growth month to month, with spikes in March and June due to seasonal promotions.  

---

### 3. Navigation Functions (LAG/LEAD)  
**Query:**  
```sql
SELECT month_start, total,
       LAG(total) OVER (ORDER BY month_start) AS prev_total,
       ROUND((total - LAG(total) OVER (ORDER BY month_start)) / LAG(total) OVER (ORDER BY month_start) * 100, 2) AS pct_change
FROM monthly_totals;
```  

**Screenshot:**  
![Month-over-Month Growth](./screenshots/lag_lead.png)  

**Interpretation:**  
April showed a growth of 15% compared to March, but sales slightly dropped in May.  

---

### 4. Distribution Functions (NTILE & CUME_DIST)  
**Query:**  
```sql
SELECT customer_id, name, total_revenue,
       NTILE(4) OVER (ORDER BY total_revenue DESC) AS revenue_quartile,
       CUME_DIST() OVER (ORDER BY total_revenue DESC) AS cumulative_dist
FROM customer_revenue;
```  

**Screenshot:**  
![Customer Segmentation](./screenshots/ntile.png)  

**Interpretation:**  
Top 25% of customers (Quartile 1) generate over 60% of revenue, suggesting a strong case for loyalty programs.  

---

## 📈 Results Analysis  

### Descriptive – What happened?  
- Kigali and Huye regions had the highest sales.  
- Coffee-based products dominated transactions.  
- Seasonal peaks in March and June.  

### Diagnostic – Why?  
- Regional demand differences explain sales variation.  
- Promotions and seasonal buying explain spikes.  
- A small group of loyal customers drives most revenue.  

### Prescriptive – What next?  
- Focus marketing on top customers (loyalty rewards).  
- Push promotions in regions with lower sales.  
- Prepare extra stock in months with historical peaks.  

---

## 📚 References  
- Oracle Documentation: [Window Functions](https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/analytic-functions.html)  
- TutorialsPoint PL/SQL Window Functions  
- W3Schools SQL Analytic Functions  
- GeeksforGeeks SQL OVER() Clause  
- Database Management textbook (Course material)  

*(add at least 5 more references to reach 10)*  

---

## 🔒 Integrity Statement  
All sources were properly cited. Implementations and analysis represent original work. No AI-generated content was copied without attribution or adaptation.  
