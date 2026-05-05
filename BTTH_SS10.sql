CREATE DATABASE BTTH;
USE BTTH;

-- bảng thông tin bệnh nhân
CREATE TABLE Patients (
    Patient_ID CHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT NOW()
);

-- bảng lưu lịch sử bệnh nhân 
CREATE TABLE Vitals_Logs (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID CHAR(5),
    Heart_Rate INT CHECK (Heart_Rate > 0),
    Blood_Pressure VARCHAR(10),
    Record_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID)
);


-- hệ thống sẽ tra cứu nhịp tim theo từng bệnh nhân và theo thời gian gần nhất
-- hãy viết lệnh
-- tạo một Composite Index trên hai cột Patient_Id và Record_time của bảng Vitals_logs
-- để tăng tốc lọc dữ liệu mới nhất 
CREATE INDEX composite_index
ON Vitals_Logs (Patient_ID, Record_Time);

-- xây dựng dashboard hiển thị 

CREATE VIEW ER_Dashboard_View AS
SELECT 
    p.Patient_ID,
    p.Full_Name,
    IFNULL(v.Heart_Rate, 'Pending') AS Heart_Rate,
    v.Blood_Pressure,
    v.Record_Time,
    CASE 
        WHEN v.Heart_Rate > 120 OR v.Heart_Rate < 50 THEN 'CRITICAL'
        ELSE 'STABLE'
    END AS Urgency_Level
FROM Patients p
LEFT JOIN Vitals_Logs v 
    ON p.Patient_ID = v.Patient_ID
    AND v.Record_Time = (
        SELECT MAX(v2.Record_Time)
        FROM Vitals_Logs v2
        WHERE v2.Patient_ID = p.Patient_ID
    );

INSERT INTO Patients (Patient_ID, Full_Name)
VALUES 
('BN001', 'Nguyen Van A'),
('BN002', 'Tran Thi B');

INSERT INTO Vitals_Logs (Patient_ID, Heart_Rate, Blood_Pressure)
VALUES
('BN001', 130, '140/90'),
('BN001', 80, '120/80'),
('BN002', 45, '110/70');

SELECT * FROM ER_Dashboard_View;
UPDATE ER_Dashboard_View
SET Heart_Rate = 90
WHERE Patient_ID = 'BN001';

INSERT INTO ER_Dashboard_View (Patient_ID, Full_Name)
VALUES ('BN999', 'Test User');