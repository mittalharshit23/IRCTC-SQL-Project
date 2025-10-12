-- test_procedures.sql

USE irctc_reservation;

-- CHECK INITIAL DATA

SELECT DATABASE() AS current_db;

SELECT COUNT(*) AS total_users FROM Users;
SELECT COUNT(*) AS total_trains FROM Trains;
SELECT COUNT(*) AS total_coaches FROM Coaches;
SELECT COUNT(*) AS total_seats FROM Seats;
SELECT COUNT(*) AS total_bookings FROM Bookings;
SELECT COUNT(*) AS total_payments FROM Payments;

SELECT * FROM Users;
SELECT * FROM Trains;
SELECT * FROM Coaches LIMIT 5;
SELECT * FROM Seats LIMIT 10;

-- FIND AN AVAILABLE SEAT FOR A TRAIN ON A GIVEN DATE

SELECT s.seat_id, s.seat_no, s.coach_id
FROM Seats s
JOIN Coaches c ON s.coach_id = c.coach_id
LEFT JOIN Bookings b
  ON b.seat_id = s.seat_id
  AND b.train_no = c.train_no
  AND b.travel_date = '2025-10-15'
WHERE c.train_no = 101
  AND b.booking_id IS NULL
LIMIT 1;

-- Note the seat_id returned here (for example 2).
-- We'll use that seat_id below.

-- CREATE A NEW BOOKING (SUCCESSFUL CASE)


CALL sp_create_booking(
  3,                -- p_user_id (Rohit)
  101,              -- p_train_no (Rajdhani Express)
  '2025-10-15',     -- p_travel_date
  2,                -- p_seat_id (replace if needed)
  1500.00,          -- p_fare
  'UPI',            -- p_payment_method
  @booking_id,      -- OUT variable
  @payment_status,  -- OUT variable
  @error_msg        -- OUT variable
);

SELECT @booking_id AS booking_id,
       @payment_status AS payment_status,
       @error_msg AS error_msg;

-- Verify booking and payment entries
SELECT * FROM Bookings WHERE booking_id = @booking_id;
SELECT * FROM Payments WHERE booking_id = @booking_id;
SELECT * FROM Booking_Status_Log WHERE booking_id = @booking_id;

-- ATTEMPT DUPLICATE BOOKING (SHOULD FAIL)

CALL sp_create_booking(
  2,                -- another user
  101,              -- same train
  '2025-10-15',     -- same date
  2,                -- same seat_id (already booked)
  1500.00,
  'Credit Card',
  @dup_booking_id,
  @dup_payment_status,
  @dup_error_msg
);

SELECT @dup_booking_id AS booking_id,
       @dup_payment_status AS payment_status,
       @dup_error_msg AS error_msg;

-- CANCEL THE ORIGINAL BOOKING (SUCCESSFUL CASE)

CALL sp_cancel_booking(@booking_id, @cancel_result, @cancel_err);
SELECT @cancel_result AS cancel_result,
       @cancel_err AS cancel_error;

-- Verify cancellation reflected in DB
SELECT booking_id, status, updated_at
FROM Bookings
WHERE booking_id = @booking_id;

SELECT payment_id, status, paid_at
FROM Payments
WHERE booking_id = @booking_id;

SELECT * FROM Booking_Status_Log
WHERE booking_id = @booking_id
ORDER BY changed_at DESC;

-- ATTEMPT TO CANCEL AGAIN (NO-OP CASE)
CALL sp_cancel_booking(@booking_id, @cancel_result2, @cancel_err2);
SELECT @cancel_result2 AS cancel_result,
       @cancel_err2 AS cancel_error;

-- TEST INVALID BOOKING ID (SHOULD FAIL)

CALL sp_cancel_booking(99999, @invalid_result, @invalid_err);
SELECT @invalid_result AS cancel_result,
       @invalid_err AS cancel_error;

-- RUN ANALYTICAL QUERIES TO VERIFY SYSTEM STATUS

-- Seat availability for train 101 on 2025-10-15
SELECT s.seat_no, c.coach_name,
  CASE WHEN b.booking_id IS NULL THEN 'Available' ELSE b.status END AS seat_status
FROM Seats s
JOIN Coaches c ON s.coach_id = c.coach_id
LEFT JOIN Bookings b ON b.seat_id = s.seat_id AND b.train_no = c.train_no AND b.travel_date = '2025-10-15'
WHERE c.train_no = 101
ORDER BY c.coach_name, s.seat_no;

-- Revenue per train/date
SELECT t.train_name, b.travel_date, IFNULL(SUM(p.amount),0) AS total_revenue
FROM Payments p
JOIN Bookings b ON p.booking_id = b.booking_id
JOIN Trains t ON b.train_no = t.train_no
WHERE p.status = 'Completed'
GROUP BY t.train_name, b.travel_date;

-- Train utilization (for train 101)
SELECT t.train_no, b.travel_date,
  COUNT(CASE WHEN b.status = 'Confirmed' THEN 1 END) AS seats_sold,
  SUM(c.capacity) AS total_capacity,
  ROUND(100 * COUNT(CASE WHEN b.status = 'Confirmed' THEN 1 END) / NULLIF(SUM(c.capacity),0),2) AS utilization_pct
FROM Bookings b
JOIN Coaches c ON b.coach_id = c.coach_id
JOIN Trains t ON b.train_no = t.train_no
WHERE b.train_no = 101 AND b.travel_date = '2025-10-15'
GROUP BY t.train_no, b.travel_date;

-- CLEANUP OR RESET TEST DATA (optional)

-- Uncomment below if you want to reset the DB for next run
-- SET FOREIGN_KEY_CHECKS = 0;
-- TRUNCATE TABLE Payments;
-- TRUNCATE TABLE Booking_Status_Log;
-- TRUNCATE TABLE Bookings;
-- SET FOREIGN_KEY_CHECKS = 1;

SELECT '✅ All tests executed successfully' AS status_message;
