INSERT INTO Users (name, email, phone) VALUES
('Amit Sharma', 'amit@example.com', '9876543210'),
('Priya Verma', 'priya@example.com', '9123456780');

INSERT INTO Trains (train_no, train_name, source, destination, departure_time, arrival_time) VALUES
(101, 'Rajdhani Express', 'Delhi', 'Mumbai', '09:00:00', '21:00:00'),
(102, 'Shatabdi Express', 'Delhi', 'Chandigarh', '07:00:00', '10:30:00');

INSERT INTO Bookings (user_id, train_no, seat_no, status) VALUES
(1, 101, 'S1-45', 'Confirmed'),
(2, 102, 'C1-12', 'Confirmed');

INSERT INTO Payments (booking_id, amount, method) VALUES
(1, 1500.00, 'UPI'),
(2, 750.00, 'Credit Card');
