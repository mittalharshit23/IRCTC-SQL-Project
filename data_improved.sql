

USE irctc_reservation;

-- allow re-running the script safely
SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE Payments;
TRUNCATE TABLE Booking_Status_Log;
TRUNCATE TABLE Bookings;
TRUNCATE TABLE Seats;
TRUNCATE TABLE Coaches;
TRUNCATE TABLE Users;
TRUNCATE TABLE Trains;
TRUNCATE TABLE Stations;

SET FOREIGN_KEY_CHECKS = 1;

-- Ensure coach_type ENUM includes 'ChairCar' (safe to run even if already modified)
ALTER TABLE Coaches
  MODIFY coach_type ENUM('AC','Sleeper','FirstClass','General','ChairCar') DEFAULT 'Sleeper';



-- Stations
INSERT INTO Stations (station_code, station_name) VALUES
('DEL','Delhi'),
('MUM','Mumbai'),
('CHD','Chandigarh'),
('NDL','New Delhi');

-- Trains
INSERT INTO Trains (train_no, train_name, source, destination, departure_time, arrival_time)
VALUES
(101, 'Rajdhani Express', 'DEL', 'MUM', '09:00:00', '21:00:00'),
(102, 'Shatabdi Express', 'DEL', 'CHD', '07:00:00', '10:30:00');

-- Users
INSERT INTO Users (name, email, phone) VALUES
('Amit Sharma', 'amit@example.com', '9876543210'),
('Priya Verma', 'priya@example.com', '9123456780'),
('Rohit Singh', 'rohit@example.com', '9000000001');

-- Coaches
INSERT INTO Coaches (train_no, coach_name, coach_type, capacity) VALUES
(101, 'S1', 'Sleeper', 72),
(101, 'A1', 'AC', 24),
(102, 'C1', 'ChairCar', 56);


INSERT INTO Seats (coach_id, seat_no, seat_class) VALUES
(1, 'S1-01','Sleeper'),
(1, 'S1-02','Sleeper'),
(1, 'S1-45','Sleeper'),
(2, 'A1-01','AC'),
(2, 'A1-02','AC'),
(3, 'C1-12','ChairCar'),
(3, 'C1-13','ChairCar');


INSERT INTO Bookings (user_id, train_no, travel_date, coach_id, seat_id, status, fare) VALUES
(1, 101, '2025-10-15', 1, 3, 'Confirmed', 1500.00),  -- Amit -> S1-45 (seat_id = 3)
(2, 102, '2025-10-16', 3, 6, 'Confirmed', 750.00),   -- Priya -> C1-12 (seat_id = 6)
(3, 101, '2025-10-15', 1, 1, 'Pending', 1500.00);    -- Rohit -> S1-01 (seat_id = 1)

-- Payments
INSERT INTO Payments (booking_id, user_id, amount, method, transaction_id, status, paid_at) VALUES
(1, 1, 1500.00, 'UPI', 'TXN1001', 'Completed', '2025-09-01 10:00:00'),
(2, 2, 750.00, 'Credit Card', 'TXN1002', 'Completed', '2025-09-02 11:00:00'),
(3, 3, 1500.00, 'UPI', 'TXN1003', 'Pending', NULL);

-- done
SELECT 'DATA_IMPORT_COMPLETE' AS status;
