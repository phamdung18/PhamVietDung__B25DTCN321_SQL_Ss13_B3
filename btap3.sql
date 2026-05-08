-- Phân tích & Giải pháp
/*Cấu trúc bảng Price_Changes_Log
Bảng log cần lưu:
Mã log
Mã thuốc
Giá cũ
Giá mới
Trạng thái (TĂNG GIÁ hoặc GIẢM GIÁ)
Số tiền chênh lệch
Thời gian cập nhật
Logic Trigger
Dùng BEFORE UPDATE để:
Chặn ngay nếu giá mới <= 0
So sánh:
OLD.price = giá cũ
NEW.price = giá mới

Các trường hợp:
NEW.price > OLD.price
-> ghi log TĂNG GIÁ
NEW.price < OLD.price
-> ghi log GIẢM GIÁ
NEW.price = OLD.price
-> không ghi log*/

-- Triển khai
1. Tạo bảng log
CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT,
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    status_change VARCHAR(20),
    difference_amount DECIMAL(10,2),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
2. Tạo Trigger
DELIMITER //

CREATE TRIGGER TrackMedicinePriceChanges
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Gia thuoc moi khong hop le';
    END IF;
    IF NEW.price > OLD.price THEN
        INSERT INTO Price_Changes_Log
        (
            medicine_id,
            old_price,
            new_price,
            status_change,
            difference_amount
        )
        VALUES
        (
            OLD.medicine_id,
            OLD.price,
            NEW.price,
            'TANG GIA',
            NEW.price - OLD.price
        );
    END IF;
    IF NEW.price < OLD.price THEN
        INSERT INTO Price_Changes_Log
        (
            medicine_id,
            old_price,
            new_price,
            status_change,
            difference_amount
        )
        VALUES
        (
            OLD.medicine_id,
            OLD.price,
            NEW.price,
            'GIAM GIA',
            OLD.price - NEW.price
        );
    END IF;
END //
DELIMITER ;


-- Kiểm thử
1. Tăng giá hợp lệ
UPDATE Medicines
SET price = 120000
WHERE medicine_id = 1;

2. Giảm giá hợp lệ
UPDATE Medicines
SET price = 90000
WHERE medicine_id = 1;

3. Cập nhật tồn kho (không đổi giá)
UPDATE Medicines
SET stock_quantity = 200
WHERE medicine_id = 1;


4. Nhập giá âm
UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;