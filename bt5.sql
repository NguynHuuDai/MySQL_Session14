/*
Nhận dữ liệu -> START TRANSACTION 
-> kiểm tra bệnh nhân đang nội trú
	-> Yes -> ROLLBACK, báo lỗi
    -> No -> Kiểm tra khoa tồn tại 
			->No -> ROLLBACK, báo lỗi
			->Yes -> CALL FindAvailableBed
					-> Kiểm tra có giường trống ko
						-> No -> ROLLBACK, báo lỗi
                        -> Yes -> tạo Appointment
							-> Gán giường , COMMIT 
								-> thông báo
                                
                                
                                
giao tiếp :
	Procedure Master sẽ gọi Procedure phụ
		CALL FindAvailableBed(p_department_id, v_bed_id);
        p_department_id IN
        v_bed_id OUT 
*/	
	
DELIMITER //
-- tìm giường trống
CREATE PROCEDURE FindAvailableBed(
    IN p_department_id INT,
    OUT p_bed_id INT
)
BEGIN

    SELECT bed_id
    INTO p_bed_id
    FROM Beds
    WHERE department_id = p_department_id
      AND patient_id IS NULL
    LIMIT 1;

END //

-- điều phối nhập viện
CREATE PROCEDURE EmergencyAdmission(
    IN p_patient_id INT,
    IN p_doctor_id INT,
    IN p_appointment_time DATETIME,
    IN p_department_id INT,
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_bed_id INT;
    DECLARE v_count INT;

    START TRANSACTION;

    -- Kiểm tra bệnh nhân đang nội trú
    SELECT COUNT(*)
    INTO v_count
    FROM Beds
    WHERE patient_id = p_patient_id;

    IF v_count > 0 THEN

        ROLLBACK;

        SET p_message = 'Tu choi: Benh nhan dang luu tru';

    ELSE

        -- Kiểm tra khoa tồn tại
        SELECT COUNT(*)
        INTO v_count
        FROM Departments
        WHERE department_id = p_department_id;

        IF v_count = 0 THEN

            ROLLBACK;

            SET p_message = 'Tu choi: Khoa khong ton tai';

        ELSE

            -- Tìm giường trống
            CALL FindAvailableBed(p_department_id, v_bed_id);

            -- Hết giường
            IF v_bed_id IS NULL THEN

                ROLLBACK;

                SET p_message = 'Tu choi: Khoa hien da het giuong';

            ELSE

                -- Tạo lịch khám
                INSERT INTO Appointments(
                    patient_id,
                    doctor_id,
                    appointment_date,
                    status
                )
                VALUES(
                    p_patient_id,
                    p_doctor_id,
                    p_appointment_time,
                    'Pending'
                );

                -- Gán giường
                UPDATE Beds
                SET patient_id = p_patient_id
                WHERE bed_id = v_bed_id;

                COMMIT;

                SET p_message = 'Nhap vien thanh cong';

            END IF;

        END IF;

    END IF;

END //

DELIMITER ;

-- kiểm thử

-- thành công
CALL EmergencyAdmission(
    1,
    101,
    '2026-06-20 08:00:00',
    1,
    @msg
);

SELECT @msg;

-- hết giường trống
CALL EmergencyAdmission(
    2,
    101,
    '2026-06-20 09:00:00',
    99,
    @msg
);

SELECT @msg;

-- bệnh nhân đang nội trú
CALL EmergencyAdmission(
    1,
    101,
    '2026-06-20 10:00:00',
    1,
    @msg
);

SELECT @msg;

-- khoa ko tồn tại
CALL EmergencyAdmission(
    3,
    101,
    '2026-06-20 11:00:00',
    999,
    @msg
);

SELECT @msg;