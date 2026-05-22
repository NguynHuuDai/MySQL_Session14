-- tham số cần dùng:
/*
	IN p_patient_id mã bệnh nhân
    IN p_amount tiền thanh toán
    OUT p_message trạng thái gd
*/

-- chiến lược 1:
/*
	Chạy thẳng UPDATE + dựa vào Exception mặc định
	Cách làm
		Thực hiện trực tiếp:
		trừ tiền ví
		giảm công nợ
		Nếu có lỗi SQL thì Database tự rollback.
	Ưu điểm
		Code ngắn.
		Dễ viết.
	Nhược điểm
		Không kiểm tra trước số dư ví.
		Có thể làm ví âm tiền.
		Phụ thuộc hoàn toàn vào lỗi hệ thống mới rollback.
*/

-- chiến lược 2:
/*
	Ý tưởng
		Đọc số dư ví trước.
		Nếu:
		số dư không đủ
		số tiền <= 0
		→ chủ động rollback và dừng giao dịch.
		Chỉ khi dữ liệu hợp lệ mới cập nhật.
	Ưu điểm	
		An toàn dữ liệu.
		Không xảy ra ví âm.
		Chủ động kiểm soát lỗi nghiệp vụ.
		Đảm bảo ACID tốt hơn.
	Nhược điểm
		Code dài hơn.
		Nhiều bước xử lý hơn.
*/

-- so sánh:

/*
Tiêu chí							Chiến lược 1	Chiến lược 2
Độ đơn giản								Cao			Trung bình
Kiểm tra dữ liệu trước					Không		Có
Chặn ví âm								Không		Có
Độ an toàn dữ liệu						Thấp		Cao
Chủ động xử lý lỗi						Thấp		Cao
Phù hợp hệ thống thực tế				Không tốt	Tốt



-> chọn chiến lược 2
*/

-- luồng xử lý 
/*
Bắt đầu transaction (START TRANSACTION)
Kiểm tra số tiền:
	nếu p_amount <= 0
		ollback
		trả thông báo lỗi
		Lấy số dư ví hiện tại
Kiểm tra số dư:
	nếu số dư < số tiền thanh toán
		rollback
		trả thông báo lỗi
		Trừ tiền ví
		Giảm công nợ
		Xác nhận giao dịch (COMMIT)
		Trả thông báo thành công
*/
DELIMITER //

CREATE PROCEDURE PayHospitalFee(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18,2),
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_balance DECIMAL(18,2);

    START TRANSACTION;

    IF p_amount <= 0 THEN

        ROLLBACK;

        SET p_message = 'Loi: So tien thanh toan khong hop le';

    ELSE

        SELECT balance
        INTO v_balance
        FROM Wallets
        WHERE patient_id = p_patient_id;

        IF v_balance < p_amount THEN

            ROLLBACK;

            SET p_message = 'Loi: So du vi khong du';

        ELSE

            UPDATE Wallets
            SET balance = balance - p_amount
            WHERE patient_id = p_patient_id;

            UPDATE Patient_Invoices
            SET total_due = total_due - p_amount
            WHERE patient_id = p_patient_id;

            COMMIT;

            SET p_message = 'Thanh toan thanh cong';

        END IF;

    END IF;

END //

DELIMITER ;

-- kiểm thử
-- hợp lệ 

CALL PayHospitalFee(1, 3000, @msg);

SELECT @msg;

-- số dư ko đủ

CALL PayHospitalFee(1, 9999999, @msg);

SELECT @msg;

-- tiền âm
CALL PayHospitalFee(1, -3200, @msg);

SELECT @msg;