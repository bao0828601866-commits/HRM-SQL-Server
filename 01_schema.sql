IF DB_ID('QuanLyNhanSu') IS NULL CREATE DATABASE QuanLyNhanSu;
GO
USE QuanLyNhanSu;
GO

CREATE TABLE Position (
    position_id   INT IDENTITY(1,1) PRIMARY KEY,
    position_name NVARCHAR(50)  NOT NULL UNIQUE,
    salary_type   VARCHAR(10)   NOT NULL CHECK (salary_type IN ('FIXED', 'HOURLY')),
    salary_rate   DECIMAL(12,0) NOT NULL CHECK (salary_rate >= 0) -- FIXED: lương tháng, HOURLY: lương/giờ
);

CREATE TABLE Employee (
    employee_id  VARCHAR(10)   NOT NULL PRIMARY KEY, -- VD: E26_001
    full_name    NVARCHAR(100) NOT NULL,
    gender       VARCHAR(10)   NOT NULL CHECK (gender IN ('MALE', 'FEMALE', 'OTHER')),
    birth_day    DATE          NULL,
    phone_number VARCHAR(15)   NULL,
    email        VARCHAR(100)  NULL,
    citizen_id   VARCHAR(12)   NULL,
    address      NVARCHAR(255) NULL, -- địa chỉ tạm trú hiện tại
    position_id  INT           NOT NULL,
    hire_date    DATE          NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    status       VARCHAR(10)   NOT NULL DEFAULT 'ACTIVE'
                 CHECK (status IN ('ACTIVE', 'RESIGNED')),
    CONSTRAINT FK_Employee_Position FOREIGN KEY (position_id) REFERENCES Position(position_id),
    CONSTRAINT UQ_Employee_CitizenId UNIQUE (citizen_id)
);

CREATE TABLE PersonalInfo (
    employee_id        VARCHAR(10)   NOT NULL PRIMARY KEY,
    permanent_address  NVARCHAR(255) NULL, -- hộ khẩu thường trú
    hometown           NVARCHAR(100) NULL,
    ethnicity          NVARCHAR(30)  NULL,
    education_level    NVARCHAR(30)  NULL,
    school             NVARCHAR(150) NULL,
    CONSTRAINT FK_Profile_Employee FOREIGN KEY (employee_id) REFERENCES Employee(employee_id)
);

CREATE TABLE BankAccount (
    employee_id  VARCHAR(10)  NOT NULL PRIMARY KEY,
    bank_name    NVARCHAR(60) NOT NULL,
    bank_account VARCHAR(20)  NOT NULL
                 CHECK (LEN(bank_account) >= 6 AND bank_account NOT LIKE '%[^0-9]%'),
    CONSTRAINT FK_Bank_Employee FOREIGN KEY (employee_id) REFERENCES Employee(employee_id)
);

CREATE TABLE Account (
    employee_id          VARCHAR(10)  NOT NULL PRIMARY KEY, -- dùng luôn mã NV làm username
    password             VARCHAR(100) NOT NULL DEFAULT '123456',
    role                 VARCHAR(10)  NOT NULL DEFAULT 'EMPLOYEE'
                         CHECK (role IN ('MANAGER', 'EMPLOYEE')),
    is_active            BIT          NOT NULL DEFAULT 1, -- nghỉ việc thì tắt (0)
    must_change_password BIT          NOT NULL DEFAULT 1, -- bắt đổi pass lần đầu login
    CONSTRAINT FK_Account_Employee FOREIGN KEY (employee_id) REFERENCES Employee(employee_id)
);

CREATE TABLE ShiftTime (
    shift_name NVARCHAR(20) NOT NULL PRIMARY KEY,
    start_time TIME NOT NULL,
    end_time   TIME NOT NULL,
    CONSTRAINT CK_ShiftTime CHECK (end_time > start_time)
);

-- các mốc giờ hợp lệ theo từng ca; is_full = 1 là nguyên ca (full-time chỉ chọn mốc này)
CREATE TABLE ShiftSlot (
    slot_id    INT IDENTITY(1,1) PRIMARY KEY,
    shift_name NVARCHAR(20) NOT NULL,
    slot_no    TINYINT      NOT NULL, -- 1 = nguyên ca
    start_time TIME         NOT NULL,
    end_time   TIME         NOT NULL,
    is_full    BIT          NOT NULL DEFAULT 0,
    CONSTRAINT FK_ShiftSlot_Shift FOREIGN KEY (shift_name) REFERENCES ShiftTime(shift_name),
    CONSTRAINT UQ_ShiftSlot_No    UNIQUE (shift_name, slot_no),
    CONSTRAINT UQ_ShiftSlot_Time  UNIQUE (shift_name, start_time, end_time),
    CONSTRAINT CK_ShiftSlot_Time  CHECK (end_time > start_time)
);

-- định mức nhân sự để hiển thị thiếu/đủ trên UI, không chặn lúc đăng ký/chốt ca
CREATE TABLE ShiftQuota (
    shift_name   NVARCHAR(20) NOT NULL,
    position_id  INT          NOT NULL,
    quota        TINYINT      NOT NULL,
    min_required TINYINT      NOT NULL, -- 0 nếu vị trí này không bắt buộc ở ca đó
    PRIMARY KEY (shift_name, position_id),
    CONSTRAINT FK_ShiftQuota_Shift    FOREIGN KEY (shift_name)  REFERENCES ShiftTime(shift_name),
    CONSTRAINT FK_ShiftQuota_Position FOREIGN KEY (position_id) REFERENCES Position(position_id),
    CONSTRAINT CK_ShiftQuota CHECK (min_required <= quota)
);

CREATE TABLE WorkSchedule (
    schedule_id INT IDENTITY(1,1) PRIMARY KEY,
    employee_id VARCHAR(10)  NOT NULL,
    work_date   DATE         NOT NULL,
    shift_name  NVARCHAR(20) NOT NULL,
    start_time  TIME         NOT NULL,
    end_time    TIME         NOT NULL,
    status      VARCHAR(12)  NOT NULL DEFAULT 'REGISTERED'
                CHECK (status IN ('REGISTERED', 'CONFIRMED', 'CANCELLED')),
    CONSTRAINT FK_WorkSchedule_Employee FOREIGN KEY (employee_id) REFERENCES Employee(employee_id),
    CONSTRAINT FK_WorkSchedule_Shift    FOREIGN KEY (shift_name)  REFERENCES ShiftTime(shift_name),
    CONSTRAINT CK_WorkSchedule_Time     CHECK (end_time > start_time)
);

CREATE TABLE Attendance (
    attendance_id  INT IDENTITY(1,1) PRIMARY KEY,
    schedule_id    INT           NOT NULL UNIQUE, -- mỗi lịch làm chỉ có 1 bản ghi chấm công
    employee_id    VARCHAR(10)   NOT NULL,
    work_date      DATE          NOT NULL,
    check_in_time  DATETIME      NULL,
    check_out_time DATETIME      NULL,
    status         VARCHAR(12)   NOT NULL DEFAULT 'ON_TIME'
                   CHECK (status IN ('ON_TIME', 'LATE', 'EARLY_LEAVE', 'ABSENT')),
    edit_reason    NVARCHAR(500) NULL, -- lý do sửa gần nhất
    edited_by      VARCHAR(10)   NULL,
    edited_at      DATETIME      NULL,
    CONSTRAINT FK_Attendance_Schedule FOREIGN KEY (schedule_id) REFERENCES WorkSchedule(schedule_id),
    CONSTRAINT FK_Attendance_Employee FOREIGN KEY (employee_id) REFERENCES Employee(employee_id),
    CONSTRAINT FK_Attendance_EditedBy FOREIGN KEY (edited_by)   REFERENCES Employee(employee_id),
    CONSTRAINT CK_Attendance_Time CHECK (check_out_time IS NULL OR check_in_time IS NULL OR check_out_time > check_in_time)
);

-- lưu lịch sử mỗi lần quản lý sửa công
CREATE TABLE AttendanceLog (
    log_id        INT IDENTITY(1,1) PRIMARY KEY,
    attendance_id INT           NOT NULL,
    edited_by     VARCHAR(10)   NOT NULL,
    edited_at     DATETIME      NOT NULL DEFAULT GETDATE(),
    old_in        DATETIME      NULL,
    old_out       DATETIME      NULL,
    old_status    VARCHAR(12)   NULL,
    new_in        DATETIME      NULL,
    new_out       DATETIME      NULL,
    new_status    VARCHAR(12)   NULL,
    reason        NVARCHAR(500) NOT NULL,
    CONSTRAINT FK_AttLog_Attendance FOREIGN KEY (attendance_id) REFERENCES Attendance(attendance_id),
    CONSTRAINT FK_AttLog_EditedBy   FOREIGN KEY (edited_by)     REFERENCES Employee(employee_id)
);

CREATE TABLE MonthlyHours (
    record_id   INT IDENTITY(1,1) PRIMARY KEY,
    employee_id VARCHAR(10)  NOT NULL,
    month       TINYINT      NOT NULL CHECK (month BETWEEN 1 AND 12),
    year        SMALLINT     NOT NULL CHECK (year >= 2000),
    hours       DECIMAL(6,1) NOT NULL CHECK (hours >= 0),
    work_days   AS CAST(hours / 9.0 AS DECIMAL(5,1)) PERSISTED, -- quy đổi theo ca 9 tiếng
    CONSTRAINT UQ_MonthlyHours UNIQUE (employee_id, month, year),
    CONSTRAINT FK_MonthlyHours_Employee FOREIGN KEY (employee_id) REFERENCES Employee(employee_id)
);

CREATE TABLE Payroll (
    employee_id   VARCHAR(10)   NOT NULL,
    month         TINYINT       NOT NULL CHECK (month BETWEEN 1 AND 12),
    year          SMALLINT      NOT NULL CHECK (year >= 2000),
    period_start  DATE          NOT NULL,
    period_end    DATE          NOT NULL,
    salary_type   VARCHAR(10)   NOT NULL CHECK (salary_type IN ('FIXED', 'HOURLY')),
    salary_rate   DECIMAL(12,0) NOT NULL,
    hours         DECIMAL(6,1)  NOT NULL DEFAULT 0,
    base_salary   DECIMAL(14,0) NOT NULL DEFAULT 0,
    allowance     DECIMAL(12,0) NOT NULL DEFAULT 0,
    revenue_bonus DECIMAL(12,0) NOT NULL DEFAULT 0,
    total_salary  DECIMAL(14,0) NOT NULL,
    created_at    DATETIME      NOT NULL DEFAULT GETDATE(),
    PRIMARY KEY (employee_id, month, year),
    CONSTRAINT FK_Payroll_Employee FOREIGN KEY (employee_id) REFERENCES Employee(employee_id),
    CONSTRAINT CK_Payroll_Period CHECK (period_end >= period_start)
);

CREATE TABLE LeaveRequest (
    request_id     INT IDENTITY(1,1) PRIMARY KEY,
    employee_id    VARCHAR(10)   NOT NULL,
    request_type   VARCHAR(15)   NOT NULL CHECK (request_type IN ('LEAVE', 'SHIFT_CHANGE')),
    target_date    DATE          NOT NULL,
    shift_name     NVARCHAR(20)  NULL, -- null nếu nghỉ cả ngày
    new_shift_name NVARCHAR(20)  NULL,
    new_start_time TIME          NULL,
    new_end_time   TIME          NULL,
    reason         NVARCHAR(500) NOT NULL,
    status         VARCHAR(10)   NOT NULL DEFAULT 'PENDING'
                   CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED')),
    created_at     DATETIME      NOT NULL DEFAULT GETDATE(),
    reviewed_by    VARCHAR(10)   NULL,
    reviewed_at    DATETIME      NULL,
    CONSTRAINT FK_LeaveRequest_Employee FOREIGN KEY (employee_id)    REFERENCES Employee(employee_id),
    CONSTRAINT FK_LeaveRequest_Reviewer FOREIGN KEY (reviewed_by)    REFERENCES Employee(employee_id),
    CONSTRAINT FK_LeaveRequest_Shift    FOREIGN KEY (shift_name)     REFERENCES ShiftTime(shift_name),
    CONSTRAINT FK_LeaveRequest_NewShift FOREIGN KEY (new_shift_name) REFERENCES ShiftTime(shift_name),
    CONSTRAINT CK_LeaveRequest_Change CHECK (
        request_type = 'LEAVE'
        OR (new_shift_name IS NOT NULL AND new_start_time IS NOT NULL
            AND new_end_time IS NOT NULL AND new_end_time > new_start_time))
);

CREATE TABLE Notification (
    notification_id INT IDENTITY(1,1) PRIMARY KEY,
    sender_id       VARCHAR(10)    NOT NULL,
    receiver_id     VARCHAR(10)    NULL, -- null = gửi toàn bộ nhân viên
    title           NVARCHAR(150)  NOT NULL,
    content         NVARCHAR(1000) NOT NULL,
    created_at      DATETIME       NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Notification_Sender   FOREIGN KEY (sender_id)   REFERENCES Employee(employee_id),
    CONSTRAINT FK_Notification_Receiver FOREIGN KEY (receiver_id) REFERENCES Employee(employee_id)
);

CREATE TABLE NotificationRead (
    notification_id INT         NOT NULL,
    employee_id     VARCHAR(10) NOT NULL,
    read_at         DATETIME    NOT NULL DEFAULT GETDATE(),
    PRIMARY KEY (notification_id, employee_id),
    CONSTRAINT FK_NotiRead_Notification FOREIGN KEY (notification_id) REFERENCES Notification(notification_id),
    CONSTRAINT FK_NotiRead_Employee     FOREIGN KEY (employee_id)     REFERENCES Employee(employee_id)
);

CREATE TABLE MonthlyRevenue (
    revenue_id    INT IDENTITY(1,1) PRIMARY KEY,
    month         TINYINT       NOT NULL CHECK (month BETWEEN 1 AND 12),
    year          SMALLINT      NOT NULL CHECK (year >= 2000),
    total_revenue DECIMAL(15,0) NOT NULL CHECK (total_revenue >= 0),
    CONSTRAINT UQ_MonthlyRevenue UNIQUE (month, year)
);

-- index phục vụ lọc lịch, chấm công và đơn nghỉ/đổi ca
CREATE INDEX IX_Employee_Position      ON Employee(position_id);
CREATE INDEX IX_Employee_Status        ON Employee(status);
CREATE INDEX IX_WorkSchedule_Date      ON WorkSchedule(work_date);
CREATE INDEX IX_WorkSchedule_Emp       ON WorkSchedule(employee_id, work_date);
CREATE INDEX IX_WorkSchedule_DateShift ON WorkSchedule(work_date, shift_name);
CREATE INDEX IX_Attendance_Date        ON Attendance(work_date);
CREATE INDEX IX_LeaveRequest_Status    ON LeaveRequest(status);
CREATE INDEX IX_Notification_Receiver  ON Notification(receiver_id);
GO

-- đồng bộ trạng thái tài khoản khi nhân viên nghỉ việc / đi làm lại
CREATE TRIGGER trg_Employee_StatusSync ON Employee
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(status)
        UPDATE a
        SET a.is_active = CASE WHEN i.status = 'ACTIVE' THEN 1 ELSE 0 END
        FROM Account a
        JOIN inserted i ON i.employee_id = a.employee_id;
END;
GO

-- kiểm tra khung giờ hợp lệ, full-time chỉ đi nguyên ca, part-time >= 4h và không trùng giờ trong ngày
CREATE TRIGGER trg_WorkSchedule_Validate ON WorkSchedule
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM inserted i
               WHERE NOT EXISTS (SELECT 1 FROM ShiftSlot s
                                 WHERE s.shift_name = i.shift_name
                                   AND s.start_time = i.start_time AND s.end_time = i.end_time))
    BEGIN
        RAISERROR(N'Giờ làm không thuộc các mốc giờ của ca.', 16, 1);
        ROLLBACK TRANSACTION; RETURN;
    END;

    IF EXISTS (SELECT 1 FROM inserted i
               JOIN Employee e ON e.employee_id = i.employee_id
               JOIN Position p ON p.position_id = e.position_id
               JOIN ShiftSlot s ON s.shift_name = i.shift_name
                               AND s.start_time = i.start_time AND s.end_time = i.end_time
               WHERE p.salary_type = 'FIXED' AND s.is_full = 0)
    BEGIN
        RAISERROR(N'Nhân viên full-time chỉ đăng ký nguyên ca (Ca A hoặc Ca B).', 16, 1);
        ROLLBACK TRANSACTION; RETURN;
    END;

    IF EXISTS (SELECT 1 FROM inserted i
               JOIN Employee e ON e.employee_id = i.employee_id
               JOIN Position p ON p.position_id = e.position_id
               WHERE p.salary_type = 'HOURLY'
                 AND DATEDIFF(MINUTE, i.start_time, i.end_time) < 240)
    BEGIN
        RAISERROR(N'Nhân viên part-time đăng ký tối thiểu 4 giờ mỗi lần.', 16, 1);
        ROLLBACK TRANSACTION; RETURN;
    END;

    IF EXISTS (SELECT 1 FROM inserted i
               JOIN WorkSchedule w ON w.employee_id = i.employee_id
                                  AND w.work_date   = i.work_date
                                  AND w.schedule_id <> i.schedule_id
               WHERE i.status <> 'CANCELLED' AND w.status <> 'CANCELLED'
                 AND w.start_time < i.end_time AND i.start_time < w.end_time)
    BEGIN
        RAISERROR(N'Khoảng giờ đăng ký bị chồng với ca khác trong cùng ngày.', 16, 1);
        ROLLBACK TRANSACTION; RETURN;
    END;
END;
GO

-- kiểm tra giờ đổi ca có nằm đúng trong ShiftSlot của ca mới không
CREATE TRIGGER trg_LeaveRequest_Validate ON LeaveRequest
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted i
               WHERE i.request_type = 'SHIFT_CHANGE'
                 AND NOT EXISTS (SELECT 1 FROM ShiftSlot s
                                 WHERE s.shift_name = i.new_shift_name
                                   AND s.start_time = i.new_start_time AND s.end_time = i.new_end_time))
    BEGIN
        RAISERROR(N'Giờ mới không thuộc các mốc giờ của ca.', 16, 1);
        ROLLBACK TRANSACTION; RETURN;
    END;
END;
GO

CREATE VIEW vw_MonthlySalary AS
SELECT e.employee_id,
       e.full_name,
       p.position_name,
       h.month,
       h.year,
       p.salary_type,
       p.salary_rate,
       h.hours,
       h.work_days,
       CAST(CASE WHEN p.salary_type = 'FIXED' THEN p.salary_rate
                 ELSE p.salary_rate * h.hours END AS DECIMAL(14,0)) AS base_salary
FROM MonthlyHours h
JOIN Employee e ON e.employee_id = h.employee_id
JOIN Position p ON p.position_id = e.position_id;
GO

-- giữ thứ tự cột cũ ở đầu để không ảnh hưởng DAO đang đọc theo index cột
CREATE VIEW vw_ScheduleDetail AS
SELECT w.schedule_id, w.employee_id, e.full_name, p.salary_type,
       w.work_date, w.shift_name, w.start_time, w.end_time, w.status,
       CAST(DATEDIFF(MINUTE, w.start_time, w.end_time) / 60.0 AS DECIMAL(4,1)) AS hours,
       e.position_id, p.position_name, e.phone_number
FROM WorkSchedule w
JOIN Employee e ON e.employee_id = w.employee_id
JOIN Position p ON p.position_id = e.position_id;
GO

CREATE VIEW vw_ShiftHeadcount AS
SELECT w.work_date, w.shift_name, e.position_id, COUNT(*) AS headcount
FROM WorkSchedule w
JOIN Employee e ON e.employee_id = w.employee_id
WHERE w.status <> 'CANCELLED' AND e.status = 'ACTIVE'
GROUP BY w.work_date, w.shift_name, e.position_id;
GO

CREATE PROCEDURE sp_RefreshMonthlyHours @month TINYINT, @year SMALLINT
AS
BEGIN
    SET NOCOUNT ON;
    MERGE MonthlyHours AS t
    USING (SELECT employee_id,
                  CAST(SUM(DATEDIFF(MINUTE, check_in_time, check_out_time)) / 60.0 AS DECIMAL(6,1)) AS hours
           FROM Attendance
           WHERE MONTH(work_date) = @month AND YEAR(work_date) = @year
             AND check_in_time IS NOT NULL AND check_out_time IS NOT NULL
           GROUP BY employee_id) AS s
    ON t.employee_id = s.employee_id AND t.month = @month AND t.year = @year
    WHEN MATCHED THEN UPDATE SET hours = s.hours
    WHEN NOT MATCHED THEN INSERT (employee_id, month, year, hours)
         VALUES (s.employee_id, @month, @year, s.hours);
END;
GO
