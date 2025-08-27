-- Show all bookings for a user
SELECT u.name, t.train_name, b.seat_no, b.status
FROM Bookings b
JOIN Users u ON b.user_id = u.user_id
JOIN Trains t ON b.train_no = t.train_no
WHERE u.user_id = 1;

-- Revenue from each train
SELECT t.train_name, SUM(p.amount) AS total_revenue
FROM Payments p
JOIN Bookings b ON p.booking_id = b.booking_id
JOIN Trains t ON b.train_no = t.train_no
GROUP BY t.train_name;
