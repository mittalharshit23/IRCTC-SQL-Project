# 🚂 IRCTC Railway Reservation System (SQL Project)

## 📌 Project Overview
This project simulates a **Railway Reservation System (like IRCTC)** using **MySQL**.  
It demonstrates **real-world database design** concepts such as:
- Schema normalization  
- Foreign key relationships  
- Stored procedures  
- Transactions  
- Triggers  
- Analytical queries  

The system allows users to:
- Search available trains  
- Book tickets with automatic payment handling  
- Cancel bookings with refunds  
- View booking history and system reports  

---

## 🛠️ Tech Stack
- **Database:** MySQL  
- **Tool Used:** MySQL Workbench  
- **SQL Features Used:**  
  - Tables & constraints  
  - Stored Procedures  
  - Triggers  
  - Views & Joins  
  - Transactions  

---

## 🗄️ Database Schema (Final Design)

**Tables Created:**
| Table | Description |
|--------|--------------|
| `Users` | Stores passenger/user details |
| `Stations` | Stores station codes and names |
| `Trains` | Contains train information (route, timings, etc.) |
| `Coaches` | Represents different train coaches (AC, Sleeper, ChairCar) |
| `Seats` | Seat mapping for each coach |
| `Bookings` | Stores ticket booking records |
| `Payments` | Stores payment transactions |
| `Booking_Status_Log` | Logs booking status changes for audit trail |

**Key Features of Schema:**
- Prevents **double booking** with a unique constraint on `(train_no, travel_date, seat_id)`  
- Automatic **payment and refund** handling via stored procedures  
- Maintains **status logs** for every booking (Confirmed → Cancelled, etc.)  

---

## ⚙️ Stored Procedures

### 1️⃣ `sp_create_booking`
Handles **booking creation** and **payment processing** in a single transaction.  
It:
- Checks if a seat is already booked  
- Inserts a new booking  
- Creates a corresponding payment record  
- Updates booking status to “Confirmed”

**Call Example:**
```sql
CALL sp_create_booking(
  3,                -- user_id
  101,              -- train_no
  '2025-10-15',     -- travel_date
  2,                -- seat_id
  1500.00,          -- fare
  'UPI',            -- payment_method
  @booking_id,      -- OUT booking_id
  @payment_status,  -- OUT payment_status
  @error_msg        -- OUT error message
);
