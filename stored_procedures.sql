USE irctc_reservation;

DROP PROCEDURE IF EXISTS sp_create_booking;
DROP PROCEDURE IF EXISTS sp_cancel_booking;

DELIMITER //

CREATE PROCEDURE sp_create_booking (
    IN p_user_id INT,
    IN p_train_no INT,
    IN p_travel_date DATE,
    IN p_seat_id INT,
    IN p_fare DECIMAL(10,2),
    IN p_payment_method VARCHAR(30),
    OUT p_booking_id INT,
    OUT p_payment_status VARCHAR(20),
    OUT p_error_msg TEXT
)
BEGIN
  DECLARE v_exist INT DEFAULT 0;

  -- On any SQL exception, rollback and set outputs
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    SET p_booking_id = NULL;
    SET p_payment_status = 'Failed';
    SET p_error_msg = 'Unhandled SQL exception during booking';
  END;

  START TRANSACTION;

  -- check if seat already reserved for this train run (locks rows)
  SELECT COUNT(*) INTO v_exist
  FROM Bookings b
  WHERE b.train_no = p_train_no AND b.travel_date = p_travel_date AND b.seat_id = p_seat_id
  FOR UPDATE;

  IF v_exist > 0 THEN
    -- seat already reserved
    ROLLBACK;
    SET p_booking_id = NULL;
    SET p_payment_status = 'Failed';
    SET p_error_msg = 'Seat already reserved for this run';
  ELSE
    -- create booking (Pending)
    INSERT INTO Bookings (user_id, train_no, travel_date, coach_id, seat_id, status, fare)
    SELECT p_user_id, p_train_no, p_travel_date, s.coach_id, p_seat_id, 'Pending', p_fare
    FROM Seats s WHERE s.seat_id = p_seat_id;

    SET p_booking_id = LAST_INSERT_ID();

    -- simulate payment (Completed)
    INSERT INTO Payments (booking_id, user_id, amount, method, transaction_id, status, paid_at)
    VALUES (p_booking_id, p_user_id, p_fare, p_payment_method, CONCAT('TXN',UNIX_TIMESTAMP()), 'Completed', NOW());

    SET p_payment_status = 'Completed';

    -- confirm booking
    UPDATE Bookings SET status = 'Confirmed', updated_at = NOW() WHERE booking_id = p_booking_id;

    COMMIT;
    SET p_error_msg = NULL;
  END IF;

END;
//


CREATE PROCEDURE sp_cancel_booking (
    IN p_booking_id INT,
    OUT p_result VARCHAR(50),
    OUT p_error_msg TEXT
)
BEGIN
  DECLARE v_payment_id INT;
  DECLARE v_status VARCHAR(20);

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    SET p_result = 'Failed';
    SET p_error_msg = 'Unhandled SQL exception during cancellation';
  END;

  START TRANSACTION;

  SELECT status INTO v_status FROM Bookings WHERE booking_id = p_booking_id FOR UPDATE;

  IF v_status IS NULL THEN
    ROLLBACK;
    SET p_result = 'Failed';
    SET p_error_msg = 'Booking not found';
  ELSEIF v_status = 'Cancelled' THEN
    ROLLBACK;
    SET p_result = 'NoOp';
    SET p_error_msg = 'Booking already cancelled';
  ELSE
    -- mark cancelled
    UPDATE Bookings SET status = 'Cancelled', updated_at = NOW() WHERE booking_id = p_booking_id;

    -- if a completed payment exists, mark refunded (simulate)
    SELECT payment_id INTO v_payment_id FROM Payments WHERE booking_id = p_booking_id AND status = 'Completed' LIMIT 1 FOR UPDATE;
    IF v_payment_id IS NOT NULL THEN
      UPDATE Payments SET status = 'Refunded', paid_at = NOW() WHERE payment_id = v_payment_id;
    END IF;

    COMMIT;
    SET p_result = 'Success';
    SET p_error_msg = NULL;
  END IF;

END;
//
DELIMITER ;
