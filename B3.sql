CREATE DATABASE homework3_ss11;
USE homework3_ss11;

-- 1. Xác định dữ liệu và Tham số (Parameters)
-- Để vừa nhận dữ liệu đầu vào, vừa trả về kết quả cho ứng dụng hiển thị, chúng ta sẽ sử dụng kết hợp các loại tham số sau:

-- Dữ liệu đầu vào (Input):

-- p_total_cost (DECIMAL): Tổng chi phí gốc.

-- p_patient_type (VARCHAR): Diện bệnh nhân ('BHYT', 'VIP', 'THUONG').

-- Dữ liệu đầu ra (Output): Chúng ta sử dụng tham số loại OUT để trả kết quả về bộ nhớ:

-- p_final_amount (OUT DECIMAL): Số tiền cuối cùng sau khi giảm trừ.

-- p_message (OUT VARCHAR): Thông báo trạng thái ('Đã tính toán xong' hoặc 'Lỗi...').

-- 2. Giải pháp và Các bước thực hiện
-- Bước 1: Kiểm tra tính hợp lệ của p_total_cost. Nếu <= 0, gán các giá trị lỗi và kết thúc.

-- Bước 2: Sử dụng cấu trúc rẽ nhánh CASE ... WHEN hoặc IF ... ELSEIF để áp dụng tỷ lệ giảm giá tương ứng với từng diện bệnh nhân.

-- Bước 3: Tính toán số tiền cuối cùng và gán thông báo thành công.

-- Bước 4: Trả các giá trị về qua tham số OUT.

-- 3. Triển khai mã nguồn SQL
DELIMITER //

CREATE PROCEDURE CalculateDischargeFee(
    IN p_total_cost DECIMAL(18,2),
    IN p_patient_type VARCHAR(20),
    OUT p_final_amount DECIMAL(18,2),
    OUT p_message VARCHAR(100)
)
BEGIN
    -- Bước 1: Kiểm tra lỗi dữ liệu âm
    IF p_total_cost < 0 THEN
        SET p_final_amount = 0;
        SET p_message = 'Lỗi: Chi phí không hợp lệ';
    ELSE
        -- Bước 2 & 3: Tính toán theo diện bệnh nhân
        CASE p_patient_type
            WHEN 'BHYT' THEN
                -- Hỗ trợ 80%, bệnh nhân đóng 20%
                SET p_final_amount = p_total_cost * 0.2;
                SET p_message = 'Đã tính toán xong';
            
            WHEN 'VIP' THEN
                -- Giảm 10%, bệnh nhân đóng 90%
                SET p_final_amount = p_total_cost * 0.9;
                SET p_message = 'Đã tính toán xong';
            
            WHEN 'THUONG' THEN
                -- Đóng 100%
                SET p_final_amount = p_total_cost;
                SET p_message = 'Đã tính toán xong';
            
            ELSE
                -- Trường hợp nhập diện bệnh nhân không tồn tại
                SET p_final_amount = p_total_cost;
                SET p_message = 'Cảnh báo: Diện bệnh nhân lạ, tính 100% phí';
        END CASE;
    END IF;
END //

DELIMITER ;
-- 4. Kiểm thử (Test Cases)
-- Để kiểm tra kết quả từ tham số OUT, ta cần khai báo biến session trong SQL để hứng giá trị trả về:
-- Khai báo biến hứng kết quả
SET @final_amt = 0;
SET @msg = '';

-- Case 1: BHYT (Chi phí 1.000.000 -> Phải đóng 200.000)
CALL CalculateDischargeFee(1000000, 'BHYT', @final_amt, @msg);
SELECT 'BHYT Test' AS CaseName, @final_amt AS Result, @msg AS Message;

-- Case 2: VIP (Chi phí 1.000.000 -> Phải đóng 900.000)
CALL CalculateDischargeFee(1000000, 'VIP', @final_amt, @msg);
SELECT 'VIP Test' AS CaseName, @final_amt AS Result, @msg AS Message;

-- Case 3: THUONG (Chi phí 1.000.000 -> Phải đóng 1.000.000)
CALL CalculateDischargeFee(1000000, 'THUONG', @final_amt, @msg);
SELECT 'THUONG Test' AS CaseName, @final_amt AS Result, @msg AS Message;

-- Case 4: Chặn lỗi chi phí âm
CALL CalculateDischargeFee(-500000, 'BHYT', @final_amt, @msg);
SELECT 'Error Test' AS CaseName, @final_amt AS Result, @msg AS Message;

-- Kết quả kỳ vọng:

-- BHYT: 200000.00, "Đã tính toán xong".

-- VIP: 900000.00, "Đã tính toán xong".

-- THUONG: 1000000.00, "Đã tính toán xong".

-- Error: 0.00, "Lỗi: Chi phí không hợp lệ".