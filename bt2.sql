USE RikkeiClinicDB;

-- bệnh nhân bị mất giường vi phạm tính nguyên tử Atomicity, quá trình chuyển giường phải hoàn thành toàn bộ hoặc hoàn tác toàn bộ, không được xảy ra trạng thái trung gian
-- mã cũ
DELIMITER //

CREATE PROCEDURE TransferBed(
    IN p_patient_id INT,
    IN p_new_bed_id INT
)
BEGIN

    -- Giải phóng giường cũ
    UPDATE Beds
    SET patient_id = NULL
    WHERE patient_id = p_patient_id;

    -- Gán giường mới
    UPDATE Beds
    SET patient_id = p_patient_id
    WHERE bed_id = p_new_bed_id;

END //

DELIMITER ;


-- xóa mã cũ 
DROP PROCEDURE IF EXISTS TransferBed;

-- tạo mã mới
DELIMITER //

CREATE PROCEDURE TransferBed(
    IN p_patient_id INT,
    IN p_new_bed_id INT
)
BEGIN

    START TRANSACTION;

    -- Giải phóng giường cũ
    UPDATE Beds
    SET patient_id = NULL
    WHERE patient_id = p_patient_id;

    -- Giả lập lỗi
    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Loi he thong';

    -- Gán giường mới
    UPDATE Beds
    SET patient_id = p_patient_id
    WHERE bed_id = p_new_bed_id;

    COMMIT;

    ROLLBACK;

END //

DELIMITER ;
