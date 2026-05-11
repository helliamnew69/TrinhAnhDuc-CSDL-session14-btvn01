USE RikkeiClinicDB;

-- PHAN A: TAI HIEN LOI

CALL PayHospitalFee(1,100000);

SELECT * FROM Wallets WHERE patient_id = 1;
SELECT * FROM Patient_Invoices WHERE patient_id = 1;


-- Giai thich:
-- Loi nay vi pham tinh Atomicity trong ACID
-- Giao dich phai "tat ca cung thanh cong" hoac "tat ca cung huy"
-- O day da tru tien vi nhung chua giam cong no


-- PHAN B: SUA STORED PROCEDURE

DROP PROCEDURE IF EXISTS PayHospitalFee;

DELIMITER //

CREATE PROCEDURE PayHospitalFee(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18,2)
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Giao dich bi huy do loi he thong' AS message;
    END;

    START TRANSACTION;

    -- Buoc 1: Tru tien trong vi
    UPDATE Wallets
    SET balance = balance - p_amount
    WHERE patient_id = p_patient_id;

    -- Gia lap loi mang
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Loi: He thong gap su co mang dot ngot';

    -- Buoc 2: Giam cong no
    UPDATE Patient_Invoices
    SET total_due = total_due - p_amount
    WHERE patient_id = p_patient_id;

    COMMIT;

END //

DELIMITER ;


-- KIEM THU

CALL PayHospitalFee(1,100000);

SELECT * FROM Wallets WHERE patient_id = 1;
SELECT * FROM Patient_Invoices WHERE patient_id = 1;