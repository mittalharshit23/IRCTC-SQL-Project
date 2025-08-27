# 🚂 IRCTC Railway Reservation System (SQL Project)

## 📌 Project Overview
This project simulates a **railway reservation system** using SQL.  
It includes database schema design, sample data, and queries for:  
- Searching trains  
- Booking tickets  
- Cancelling tickets  
- Checking passenger details  

---

## 🛠️ Tech Stack
- Database: **MySQL / PostgreSQL**
- Tools: MySQL Workbench / pgAdmin  

---

## 🗄️ Database Schema
**Tables:**
1. `Users` – Stores passenger details  
2. `Trains` – Train info (train no, route, timings)  
3. `Bookings` – Ticket booking details  
4. `Payments` – Payment records  

---

## 📂 Files
- `schema.sql` → Creates tables  
- `data.sql` → Inserts sample data  
- `queries.sql` → Example queries  

---

## 🔍 Example Queries
```sql
-- Find available trains between two stations
SELECT train_no, train_name, departure_time, arrival_time 
FROM Trains 
WHERE source = 'Delhi' AND destination = 'Mumbai';

-- Book a ticket
INSERT INTO Bookings (user_id, train_no, seat_no, status) 
VALUES (1, 101, 'S1-45', 'Confirmed');

-- Cancel a ticket
UPDATE Bookings SET status = 'Cancelled' WHERE booking_id = 5;
