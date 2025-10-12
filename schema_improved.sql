-- schema_improved.sql
CREATE DATABASE IF NOT EXISTS irctc_reservation;
USE irctc_reservation;

DROP TABLE IF EXISTS Payments;
DROP TABLE IF EXISTS Booking_Status_Log;
DROP TABLE IF EXISTS Bookings;
DROP TABLE IF EXISTS Seats;
DROP TABLE IF EXISTS Coaches;
DROP TABLE IF EXISTS Trains;
DROP TABLE IF EXISTS Stations;
DROP TABLE IF EXISTS Users;

CREATE TABLE Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(15),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE Stations (
    station_code VARCHAR(10) PRIMARY KEY,
    station_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Trains (
    train_no INT PRIMARY KEY,
    train_name VARCHAR(150) NOT NULL,
    source VARCHAR(10) NOT NULL,        -- station_code
    destination VARCHAR(10) NOT NULL,   -- station_code
    departure_time TIME NOT NULL,
    arrival_time TIME NOT NULL,
    active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_trains_source FOREIGN KEY (source) REFERENCES Stations(station_code),
    CONSTRAINT fk_trains_dest FOREIGN KEY (destination) REFERENCES Stations(station_code)
) ENGINE=InnoDB;

-- Optional: Coaches to model seat maps per train run (simplified)
CREATE TABLE Coaches (
    coach_id INT PRIMARY KEY AUTO_INCREMENT,
    train_no INT NOT NULL,
    coach_name VARCHAR(20),
    coach_type ENUM('AC','Sleeper','FirstClass','General') DEFAULT 'Sleeper',
    capacity INT DEFAULT 0,
    CONSTRAINT fk_coach_train FOREIGN KEY (train_no) REFERENCES Trains(train_no) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Seats: specific seat identifiers per coach
CREATE TABLE Seats (
    seat_id INT PRIMARY KEY AUTO_INCREMENT,
    coach_id INT NOT NULL,
    seat_no VARCHAR(20) NOT NULL,
    seat_class VARCHAR(30),
    UNIQUE KEY uk_coach_seat (coach_id, seat_no),
    CONSTRAINT fk_seat_coach FOREIGN KEY (coach_id) REFERENCES Coaches(coach_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Bookings: important addition travel_date, run_date -> we call it travel_date
CREATE TABLE Bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    train_no INT NOT NULL,
    travel_date DATE NOT NULL,                -- date of travel/run
    coach_id INT NOT NULL,
    seat_id INT NOT NULL,
    status ENUM('Pending','Confirmed','Cancelled','Expired') DEFAULT 'Pending',
    fare DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_booking_user FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE RESTRICT,
    CONSTRAINT fk_booking_train FOREIGN KEY (train_no) REFERENCES Trains(train_no) ON DELETE RESTRICT,
    CONSTRAINT fk_booking_coach FOREIGN KEY (coach_id) REFERENCES Coaches(coach_id),
    CONSTRAINT fk_booking_seat FOREIGN KEY (seat_id) REFERENCES Seats(seat_id)
) ENGINE=InnoDB;

-- Prevent double-booking: unique seat per train run (train_no + travel_date + seat_id)
ALTER TABLE Bookings
ADD UNIQUE KEY uk_train_date_seat (train_no, travel_date, seat_id);

-- Payments table: richer fields and statuses + link to user for quick lookups
CREATE TABLE Payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT NOT NULL,
    user_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    method VARCHAR(30),
    transaction_id VARCHAR(100),
    status ENUM('Pending','Completed','Failed','Refunded') DEFAULT 'Pending',
    paid_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_payment_booking FOREIGN KEY (booking_id) REFERENCES Bookings(booking_id) ON DELETE CASCADE,
    CONSTRAINT fk_payment_user FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Booking status log for audit trail
CREATE TABLE Booking_Status_Log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    booking_id INT NOT NULL,
    old_status VARCHAR(30),
    new_status VARCHAR(30),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    changed_by VARCHAR(100),
    CONSTRAINT fk_log_booking FOREIGN KEY (booking_id) REFERENCES Bookings(booking_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Indexes for performance
CREATE INDEX idx_bookings_user ON Bookings(user_id);
CREATE INDEX idx_bookings_train_date ON Bookings(train_no, travel_date);
CREATE INDEX idx_payments_status ON Payments(status);

-- Simple availability view: seats reserved for a train run
CREATE VIEW seat_reservations AS
SELECT b.train_no, b.travel_date, s.seat_id, s.seat_no, b.status, b.booking_id
FROM Bookings b
JOIN Seats s ON b.seat_id = s.seat_id;

-- Trigger: log status changes (for MySQL use BEFORE/AFTER triggers)
DELIMITER //
CREATE TRIGGER trg_bookings_status_change
AFTER UPDATE ON Bookings
FOR EACH ROW
BEGIN
  IF OLD.status <> NEW.status THEN
    INSERT INTO Booking_Status_Log (booking_id, old_status, new_status, changed_by)
    VALUES (NEW.booking_id, OLD.status, NEW.status, 'system');
  END IF;
END;
//
DELIMITER ;
