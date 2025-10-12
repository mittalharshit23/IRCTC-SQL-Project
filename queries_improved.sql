-- queries_improved.sql
USE irctc_reservation;

-- 1) Seat availability for a train on a date (change train_no / travel_date as needed)
SELECT s.seat_id, s.seat_no, s.seat_class, c.coach_name,
  CASE WHEN b.booking_id IS NULL THEN 'Available' ELSE b.status END AS seat_status,
  b.booking_id
FROM Seats s
JOIN Coaches c ON s.coach_id = c.coach_id
LEFT JOIN Bookings b
  ON b.seat_id = s.seat_id AND b.train_no = c.train_no AND b.travel_date = '2025-10-15'
WHERE c.train_no = 101
ORDER BY c.coach_name, s.seat_no;

-- 2) Revenue per train per date (completed payments only)
SELECT t.train_no, t.train_name, b.travel_date, IFNULL(SUM(p.amount),0) AS total_revenue
FROM Trains t
LEFT JOIN Bookings b ON t.train_no = b.train_no
LEFT JOIN Payments p ON p.booking_id = b.booking_id AND p.status = 'Completed'
GROUP BY t.train_no, b.travel_date
ORDER BY b.travel_date DESC, t.train_no;

-- 3) User booking history (replace user id)
SELECT u.user_id, u.name, b.booking_id, t.train_name, b.travel_date, s.seat_no, b.status, b.fare, p.status AS payment_status
FROM Users u
JOIN Bookings b ON u.user_id = b.user_id
JOIN Trains t ON b.train_no = t.train_no
JOIN Seats s ON b.seat_id = s.seat_id
LEFT JOIN Payments p ON p.booking_id = b.booking_id
WHERE u.user_id = 1
ORDER BY b.travel_date DESC, b.booking_id;

-- 4) Train utilization (seats sold vs capacity) for a run
SELECT t.train_no, b.travel_date,
  COUNT(CASE WHEN b.status = 'Confirmed' THEN 1 END) AS seats_sold,
  SUM(c.capacity) AS total_capacity,
  ROUND(100 * COUNT(CASE WHEN b.status = 'Confirmed' THEN 1 END) / NULLIF(SUM(c.capacity),0),2) AS pct_utilization
FROM Bookings b
JOIN Coaches c ON b.coach_id = c.coach_id
JOIN Trains t ON b.train_no = t.train_no
WHERE b.train_no = 101 AND b.travel_date = '2025-10-15'
GROUP BY t.train_no, b.travel_date;

-- 5) Recent cancellations & refunds (last 30 days)
SELECT b.booking_id, u.name, t.train_name, b.travel_date, p.payment_id, p.amount, p.status AS payment_status, b.updated_at
FROM Bookings b
JOIN Users u ON b.user_id = u.user_id
JOIN Trains t ON b.train_no = t.train_no
LEFT JOIN Payments p ON p.booking_id = b.booking_id
WHERE b.status = 'Cancelled' AND b.updated_at >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
ORDER BY b.updated_at DESC;

-- 6) Check double-booking violations (should be zero)
SELECT train_no, travel_date, seat_id, COUNT(*) AS cnt
FROM Bookings
GROUP BY train_no, travel_date, seat_id
HAVING cnt > 1;
