# 📘 Bobobox Data Engineer Take-Home Assignment

**Author:** Ady Sulton Maulana

---

## 🧩 Overview

This repository contains the full solution for the **Bobobox Data Engineer Take-Home Assignment**.  
It includes implementations for:

1. 🐍 **Python Data Transformation**  
2. 🧮 **SQL Query Development**  
3. 📊 **Data Analysis & Anomaly Detection**  
4. 🧱 **Database Schema Design (IoT Asset Management System)**

---

## 🅰 A. Python Code Challenge — Data Transformation

### 🎯 Objective
Transform raw check-in logs into a clean, standardized, and analysis-ready dataset.

### ✅ Key Steps
1. **Convert duration text to total hours**  
   - `"2 days, 6 hours"` → `54 hours`
2. **Normalize guest type labels**  
   - `"new_user"`, `"first time"` → `"New"`  
   - `"repeat"`, `"returning"` → `"Returning"`  
3. **Filter by date**  
   - Keep only `Check_In_Date >= 2024-01-01`  
4. **Output cleaned dataset**  
   - Saved as `checkin_logs_transformed.csv`

### 🧮 Tools & Libraries
`pandas`, `re`, `datetime`

---

## 🅱 B. SQL Query Challenges

### **1️⃣ Multi-Table Join Query**
Retrieve guests who stayed at "Pod" locations and gave a perfect rating:

```sql
WITH booking_co AS (
    SELECT
        b.Booking_ID,
        b.Guest_ID,
        b.Location_ID,
        b.Booking_Date,
        b.Check_In_Date,
        DATE_ADD(b.Check_In_Date, INTERVAL b.Duration DAY) AS Check_Out_Date,
        b.Total_Price
    FROM Bookings b
)

SELECT
    g.Guest_Name,
    l.Location_Name,
    b.Booking_Date,
    LAG(b.Check_Out_Date) OVER (
        PARTITION BY g.Guest_ID
        ORDER BY b.Check_In_Date
    ) AS Previous_Check_Out_Date,
    b.Total_Price,
    r.Rating
FROM booking_co b
INNER JOIN Bookings b 
    ON b.Booking_ID = b.Booking_ID
INNER JOIN Guests g 
    ON b.Guest_ID = g.Guest_ID
INNER JOIN Locations l 
    ON b.Location_ID = l.Location_ID
    AND l.Type = 'Pod'
INNER JOIN Reviews r 
    ON b.Booking_ID = r.Booking_ID
    AND r.Rating = 5
ORDER BY g.Guest_Name, b.Booking_Date;
```

---

### **2️⃣ Aggregation Query**
Find all cities with **≥10 bookings** and **average rating ≥4.0**:

```sql
SELECT
    l.City,
    COUNT(b.Booking_ID) AS Total_Bookings,
    AVG(r.Rating) AS Average_Rating
FROM Locations l
INNER JOIN Bookings b ON l.Location_ID = b.Location_ID
INNER JOIN Reviews r ON b.Booking_ID = r.Booking_ID
GROUP BY l.City
HAVING 
    avg(r.Rating) >= 4.0
    AND count(b.Booking_ID) >= 10
ORDER BY COUNT(b.Booking_ID) DESC;
```

---

## 🅲 C. Data Analysis & Anomaly Detection

### 🧮 Dataset
`transaction_log.csv` — financial transaction logs from Mobile and Web users.

### 📊 Key Metrics

| Metric | Mobile | Web | Interpretation |
|---------|---------|------|---------------|
| Total Transactions | 67 | 33 | Mobile users transact 2× more frequently |
| Total Amount (IDR) | 8.6 M | 4.8 M | Mobile drives higher total volume |
| Avg Amount | 128 K | 144 K | Web users make fewer but higher-value transactions |
| Success Rate | 88% | 94% | Web platform is more stable |

---

### 📈 Temporal Patterns
- **Hourly:** Mobile peaks 10–12 AM; Web peaks 9–11 AM  
- **Weekly:** Mobile usage steady across all days; Web focused on weekdays  
- **Heatmap:** Web shows concentrated daytime use; Mobile covers more varied hours  

---

### ⚠️ Anomaly Detection
Detected using **1.5 × IQR rule**.

```python
Q1, Q3 = df["Amount_IDR"].quantile([0.25, 0.75])
IQR = Q3 - Q1
upper_bound = Q3 + 1.5 * IQR
df[df["Amount_IDR"] > upper_bound]
```

#### **Anomalous Record**
| Transaction_ID | Amount_IDR | Reason |
|----------------|-------------|--------|
| **T44** | **1,000,000** | 3× higher than upper bound (~301K IDR) |

➡ **Interpretation:**  
For a small-value consumer platform (based on this historical data), this is likely an outlier, bulk transaction, or data entry error.

---

### 📊 Visualization
- **Box Plot per Transaction_Type:** Highlights outliers in “Deposit” transactions.  
- **Hourly & Weekday Trends:** Reveal distinct usage times for Mobile vs Web.

---

## 🅳 D. Database Design — IoT Asset Management System

### 🎯 Objective
Design a relational schema to manage IoT sensors installed in Bobobox units, including:
- Sensor property tracking  
- Historical placement  
- Maintenance history  
- Technician activity logging  

---

### 🧱 Database Schema Overview

| Table | Purpose | Key Relationships |
|--------|----------|------------------|
| **locations** | Stores hotel/cabin location info | One-to-many with `units` |
| **units** | Represents each hotel/cabin unit | FK → `locations(location_id)` |
| **sensors** | Contains IoT sensor properties (identity, specs) | One-to-many with `sensor_placements` |
| **sensor_placements** | Historical mapping of sensor ↔ unit | FK → `units(unit_id)`, `sensors(sensor_id)` |
| **technicians** | Stores technician profiles | Referenced by `maintenance_history` |
| **maintenance_history** | Logs all sensor maintenance | FK → `sensors(sensor_id)`, `technicians(technician_id)` |

The following diagram visualizes relationships across all six tables defined in the schema:

![ERD Diagram](assets/erd.png)
---

## 🧾 Deliverables Summary

| Deliverable | File | Description |
|--------------|------|-------------|
| **Data Transformation & EDA** | `src/bobobox_takehome.ipynb` | Full Python analysis notebook |
| **SQL Queries** | `sql/queries.sql` | Multi-join and aggregation queries |
| **IoT Schema (DDL)** | `sql/iot_asset_schema.sql` | Normalized relational schema |
| **Documentation** | `README.md` | Assignment summary and explanation |

---