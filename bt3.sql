-- tham số đề xuất
/*
	p_patient_id mã bệnh nhân
    p_medicine_id mã thuốc
    p_quantity số lượng cấp phát
    p_message trả về thông báo trạng thái
*/

-- giải pháp 
/*
 dùng START TRANSACTION bắt đầu gd
 
 kiểm tra tồn kho nếu stock < p_quantity ROLLBACK và trả về "Lỗi: Số lượng tồn kho không đủ"
 nếu đủ:
	trừ kho thuốc, cộng công nợ cho bệnh nhân, COMMIT , trả về thông báo
*/
DELIMITER //

CREATE PROCEDURE IssueMedicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);

    START TRANSACTION;

    -- Lấy tồn kho và giá thuốc
    SELECT stock, price
    INTO v_stock, v_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    -- Kiểm tra tồn kho
    IF v_stock < p_quantity THEN

        ROLLBACK;

        SET p_message = 'Loi: So luong ton kho khong du';

    ELSE

        -- Trừ kho
        UPDATE Medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;

        -- Cộng công nợ
        UPDATE Patient_Invoices
        SET total_due = total_due + (p_quantity * v_price)
        WHERE patient_id = p_patient_id;

        COMMIT;

        SET p_message = 'Da cap phat thanh cong';

    END IF;

END //

DELIMITER ;


-- kiểm thử
-- hợp lệ
CALL IssueMedicine(1, 1, 2, @msg);
SELECT @msg;

-- vượt quá hàng tồn kho
CALL IssueMedicine(1, 2, 10, @msg);
SELECT @msg;