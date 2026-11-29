# Domino's Pizza Store — SQL Data Analysis

## Project Overview
Is project mein Domino's Pizza store ke relational database (orders, order line-items, customers, aur menu catalog) ko **MySQL** aur **MySQL Workbench** ke zariye analyse kiya gaya hai. Project ka uddeshya sales performance, peak ordering hours, customer spending behavior, aur product/category trends se actionable business insights nikaalna hai.

## Database Schema & ER Diagram
MySQL Workbench mein relational schema aur Entity-Relationship Diagram (ERD) design kiya gaya hai jismein `1:N` relationships define kiye gaye hain:
- **`customers`** (`cust_id` PK) $\rightarrow$ **`orders`** (`order_id` PK, `cust_id` FK)
- **`orders`** (`order_id` PK) $\rightarrow$ **`order_details`** (`order_details_id` PK, `order_id` FK, `pizza_id` FK)
- **`pizza_types`** (`pizza_type_id` PK) $\rightarrow$ **`pizzas`** (`pizza_id` PK, `pizza_type_id` FK)

![Dominos ERD](dominos_schema.png)

## Data Preparation & Cleaning
- `orders` table mein string-formatted `order_date` aur `order_time` columns ko proper SQL `DATE` aur `TIME` data types mein convert kiya gaya (`STR_TO_DATE`), taaki time-series, hourly aur weekday aggregations accurately run ho sakein.
- Multi-table `JOIN` queries, subqueries, aur aggregate functions (`SUM`, `COUNT`, `AVG`, `ROUND`) ka use karke business KPIs calculate kiye gaye.

## Key Metrics & Business Findings

### 1. Overall Sales & Order Volume
- **Total Orders Placed:** `21,350`
- **Total Revenue Generated:** `$817,860.05`
- **Average Order Size:** `2.32` pizzas per order
- **Average Daily Volume:** `138.47` pizzas ordered per day
- **Highest-Priced Pizza:** **The Greek Pizza (XXL)** at `$35.95`

### 2. Peak Ordering Trends (Day & Time)
- **Busiest Days of the Week:**
  - **Friday** recorded the highest demand with `3,538` orders, followed by **Thursday** (`3,239`) and **Saturday** (`3,158`).
  - **Sunday** saw the lowest order volume (`2,624` orders).
- **Peak Hours of the Day:**
  - **Lunch Rush:** Orders peak sharply between **12:00 PM – 1:00 PM** (`2,520` and `2,455` orders respectively).
  - **Dinner Rush:** A second major surge occurs between **5:00 PM – 6:00 PM** (`2,336` and `2,399` orders respectively).

### 3. Category & Size Performance
- **Category-Wise Quantity & Share:**
  - **Classic:** `14,888` units (`30.03%` share)
  - **Supreme:** `11,987` units (`24.18%` share)
  - **Veggie:** `11,649` units (`23.50%` share)
  - **Chicken:** `11,050` units (`22.29%` share)
- **Pizza Size Breakdown (Volume & Revenue):**
  - **Large (L)** is the most popular size with `18,956` units sold, generating `$375,318.70` in revenue.
  - **Medium (M):** `$249,382.25`
  - **Small (S):** `$178,076.50`
  - **Extra Large (XL):** `$14,076.00`
  - **XXL:** `$1,006.60`

### 4. Top Performing Pizzas
- **Top 5 Pizzas by Quantity Sold:**
  1. **The Classic Deluxe Pizza** (`2,453` units)
  2. **The Barbecue Chicken Pizza** (`2,432` units)
  3. **The Hawaiian Pizza** (`2,422` units)
  4. **The Pepperoni Pizza** (`2,418` units)
  5. **The Thai Chicken Pizza** (`2,371` units)
- **Top 3 Pizzas by Revenue Contribution:**
  1. **The Thai Chicken Pizza:** `$43,434.25` (`5.31%` of total revenue)
  2. **The Barbecue Chicken Pizza:** `$42,768.00` (`5.23%` of total revenue)
  3. **The California Chicken Pizza:** `$41,409.50` (`5.06%` of total revenue)

### 5. Top Customer Spend
- **Top 5 High-Value Customers:**
  1. **Dev Malhot** (`cust_id: 109`): `$85,730.45`
  2. **Aarav Sharm** (`cust_id: 101`): `$83,209.70`
  3. **Isha Verma** (`cust_id: 102`): `$82,685.95`
  4. **Arjun Nair** (`cust_id: 105`): `$82,585.00`
  5. **Kavya Singh** (`cust_id: 106`): `$82,189.20`

## Business Recommendations
- **Staffing & Inventory Optimization:** Increase kitchen prep and delivery fleet capacity on **Fridays and Saturdays**, specifically targeting the **12:00 PM–2:00 PM** and **5:00 PM–7:00 PM** rush windows.
- **Combo & Upsell Strategy:** Since **Large (L)** pizzas drive the highest volume and revenue, bundle Large Classic/Chicken pizzas with sides during mid-week slumps (Sunday–Tuesday) to lift average order size above `2.32`.
- **Loyalty Retention:** Target top-spending customers (`cust_id` 109, 101, 102) with exclusive VIP offers to sustain repeat order frequency.

## Tools & Technologies
- **SQL (MySQL):** Joins, Subqueries, Aggregations, Date/Time Functions, Data Cleaning
- **MySQL Workbench:** Database Modeling, ER Diagramming, Query Execution
- **GitHub:** Version Control & Project Documentation
```[cite: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16]
