-- PHẦN 1: THIẾT KẾ CSDL & CHÈN DỮ LIỆU
CREATE DATABASE SchoolManagement;
USE SchoolManagement;
SET SQL_SAFE_UPDATES = 0;

CREATE TABLE Students (
    student_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    balance DECIMAL(15, 2) DEFAULT 0 CHECK (balance >= 0)
);

CREATE TABLE Student_Profiles (
    profile_id INT PRIMARY KEY,
    student_id INT UNIQUE NOT NULL, 
    address VARCHAR(255),
    education_level VARCHAR(50),
    bio TEXT,
    FOREIGN KEY (student_id) REFERENCES Students(student_id)
);

CREATE TABLE Courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(150) NOT NULL,
    description TEXT,
    price DECIMAL(15, 2) NOT NULL CHECK (price >= 0),
    duration INT NOT NULL, -- giờ
    status VARCHAR(20)
);

CREATE TABLE Enrollments (
    enrollment_id INT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    enrollment_date DATE DEFAULT (CURRENT_DATE),
    status VARCHAR(20),
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (course_id) REFERENCES Courses(course_id)
);

CREATE TABLE Payments (
    payment_id INT PRIMARY KEY,
    enrollment_id INT NOT NULL,
    amount DECIMAL(15, 2) NOT NULL CHECK (amount > 0), 
    payment_date DATE DEFAULT (CURRENT_DATE),
    payment_method VARCHAR(50),
    FOREIGN KEY (enrollment_id) REFERENCES Enrollments(enrollment_id)
);

INSERT INTO Students (student_id, full_name, email, phone, balance) VALUES
(1, 'Nguyen Van A', 'nv@gmail.com', '901111111', 5000000),
(2, 'Tran Thi B', 'btt@yahoo.com', '902222222', 0),
(3, 'Le Van C', 'cle@gmail.com', '903333333', 1200000),
(4, 'Pham Minh D', 'dpham@hotmail.com', '904444444', 20000),
(5, 'Hoang Anh E', 'ehoang@gmail.com', '905555555', 10000000);

INSERT INTO Student_Profiles (profile_id, student_id, address, education_level, bio) VALUES
(101, 1, 'Ha Noi', 'University', 'Yeu thich lap trinh'),
(102, 2, 'Da Nang', 'High School', 'Muon hoc thiet ke'),
(103, 3, 'HCM', 'Master', 'Chuyen gia du lieu'),
(104, 4, 'Can Tho', 'College', 'Nguoi moi bat dau'),
(105, 5, 'Hai Phong', 'PhD', 'Nghien cuu sinh');

INSERT INTO Courses (course_id, course_name, price, duration, status) VALUES
(1, 'Fullstack Java', 2000000, 40, 'Active'),
(2, 'Python for Data Science', 1500000, 30, 'Active'),
(3, 'ReactJS Advanced', 1200000, 20, 'Inactive'),
(4, 'Graphic Design Basic', 800000, 15, 'Active'),
(5, 'MySQL Database Master', 500000, 10, 'Active');

INSERT INTO Enrollments (enrollment_id, student_id, course_id, enrollment_date, status) VALUES
(1001, 1, 1, '2023-10-15', 'Active'),
(1002, 2, 4, '2023-11-20', 'Active'),
(1003, 1, 2, '2024-01-05', 'Pending'),
(1004, 3, 5, '2023-12-12', 'Cancelled'),
(1005, 4, 1, '2024-01-18', 'Active');

-- Dòng id amount là 1 ở 505 để tránh lỗi CHECK (amount > 0, đề lỗi)  
INSERT INTO Payments (payment_id, enrollment_id, amount, payment_date, payment_method) VALUES
(501, 1001, 2000000, '2023-10-15', 'Banking'),
(502, 1002, 800000, '2023-11-20', 'Credit Card'),
(503, 1005, 2000000, '2024-01-18', 'Wallet'),
(504, 1004, 500000, '2023-12-12', 'Banking'),
(505, 1001, 1, '2023-10-16', 'Voucher');

-- UPDATE: Giảm giá 10% cho các khóa học Inactive
UPDATE Courses 
SET price = price * 0.9 
WHERE status = 'Inactive';

-- DELETE: Xóa đăng ký Cancelled trước 01/01/2024
-- Xóa bảng con trước (Tránh lỗi constrant)
DELETE FROM Payments 
WHERE enrollment_id IN (
    SELECT enrollment_id 
    FROM Enrollments 
    WHERE status = 'Cancelled' AND enrollment_date < '2024-01-01'
);

-- Xóa bảng cha
DELETE FROM Enrollments 
WHERE status = 'Cancelled' AND enrollment_date < '2024-01-01';

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN
-- Câu 1: Khóa học giá > 1tr và duration > 30h
SELECT course_name, price, duration 
FROM Courses 
WHERE price > 1000000 AND duration > 30;

-- Câu 2: Học viên dùng Gmail và balance > 500k
SELECT full_name, email 
FROM Students 
WHERE email LIKE '%@gmail.com' AND balance > 500000;

-- Câu 3: Top 3 khóa học đắt thứ 2, 3, 4
SELECT * FROM Courses 
ORDER BY price DESC 
LIMIT 3 OFFSET 1;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO
-- Câu 1: Thông tin đăng ký 'Active'
SELECT s.full_name, c.course_name, e.enrollment_date, e.status
FROM Enrollments e
JOIN Students s ON e.student_id = s.student_id
JOIN Courses c ON e.course_id = c.course_id
WHERE e.status = 'Active';

-- Câu 2: Doanh thu theo payment_method > 2.000.000
SELECT payment_method, SUM(amount) AS total_revenue
FROM Payments
GROUP BY payment_method
HAVING total_revenue > 2000000;

-- Câu 3: Khóa học chưa từng có ai đăng ký
SELECT course_name 
FROM Courses c
WHERE NOT EXISTS (
    SELECT 1 FROM Enrollments e WHERE e.course_id = c.course_id
);

-- PHẦN 4: INDEX VÀ VIEW
-- Câu 1: Tạo index cho email học viên
CREATE INDEX idx_student_email ON Students(email);

-- Câu 2: View đăng ký và thanh toán
CREATE VIEW vw_student_enrollments AS
SELECT 
    s.student_id, 
    s.full_name, 
    COUNT(e.enrollment_id) AS total_active_courses,
    IFNULL(SUM(p.amount), 0) AS total_paid
FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id AND e.status = 'Active'
LEFT JOIN Payments p ON e.enrollment_id = p.enrollment_id
GROUP BY s.student_id, s.full_name;

-- PHẦN 5: TRIGGER
-- Câu 1: Update status khi có Payment mới
DELIMITER //
CREATE TRIGGER trg_after_payment_insert
AFTER INSERT ON Payments
FOR EACH ROW
BEGIN
    UPDATE Enrollments 
    SET status = 'Active' 
    WHERE enrollment_id = NEW.enrollment_id;
END //
DELIMITER ;

-- Câu 2: Ngăn chặn đăng ký trùng lặp
DELIMITER //
CREATE TRIGGER trg_prevent_duplicate_enrollment
BEFORE INSERT ON Enrollments
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM Enrollments 
               WHERE student_id = NEW.student_id 
               AND course_id = NEW.course_id 
               AND status IN ('Active', 'Pending')) THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Học viên đã đăng ký khóa học này rồi!';
    END IF;
END //
DELIMITER ;

-- PHẦN 6: STORED PROCEDURE
-- Câu 1: Tạo Procedure tổng số tiền của course
DELIMITER //
CREATE PROCEDURE sp_get_course_revenue(IN p_course_id INT, OUT p_total_revenue DECIMAL(15,2))
BEGIN
    SELECT IFNULL(SUM(p.amount), 0) INTO p_total_revenue
    FROM Payments p
    JOIN Enrollments e ON p.enrollment_id = e.enrollment_id
    WHERE e.course_id = p_course_id;
END //
DELIMITER ;



