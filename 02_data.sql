USE QuanLyNhanSu;
GO

INSERT INTO ShiftTime (shift_name, start_time, end_time) VALUES
(N'Ca sáng',  '06:00', '15:00'),
(N'Ca chiều', '14:00', '23:00'); -- giao ca với Ca sáng từ 14h - 15h

INSERT INTO Position (position_name, salary_type, salary_rate) VALUES
(N'Quản lý',               'FIXED',  10000000),
(N'Master Barista Leader', 'FIXED',  8000000),
(N'Master Barista',        'FIXED',  7000000),
(N'Thu ngân',              'FIXED',  6500000),
(N'Security',              'FIXED',  6000000),
(N'Barista',               'HOURLY', 27000),
(N'Server',                'HOURLY', 27000);

-- 15 nhân sự đang làm + 1 barista (E26_016) để test trường hợp đã nghỉ việc
INSERT INTO Employee (employee_id, full_name, gender, birth_day, phone_number, email, citizen_id, address, position_id, hire_date, status)
SELECT v.employee_id, v.full_name, v.gender, v.birth_day, v.phone_number, v.email, v.citizen_id, v.address, p.position_id, v.hire_date, 'ACTIVE'
FROM (VALUES
 ('E26_001', N'Nguyễn Hải Lý',       'MALE',   '1990-03-15', '0901000001', 'ql.nguyen@highland.vn',     '079190000001', N'12 Lê Lợi, Quận 1, TP.HCM',               N'Quản lý',               '2026-01-01'),
 ('E26_002', N'Nguyễn Văn Trí',      'MALE',   '1993-07-22', '0901000002', 'tri.nguyen@highland.vn',    '079193000002', N'45 Nguyễn Trãi, Quận 5, TP.HCM',          N'Master Barista Leader', '2026-01-01'),
 ('E26_003', N'Trần Thị Hoàng Anh',  'FEMALE', '1996-11-05', '0901000003', 'anh.tran@highland.vn',      '079196000003', N'78 Cách Mạng Tháng 8, Quận 3, TP.HCM',     N'Master Barista',        '2026-01-01'),
 ('E26_004', N'Lê Minh Cường',       'MALE',   '1995-02-18', '0901000004', 'cuong.le@highland.vn',      '079195000004', N'23 Võ Văn Tần, Quận 3, TP.HCM',           N'Master Barista',        '2026-01-01'),
 ('E26_005', N'Phạm Thị Mai Dung',   'FEMALE', '1998-09-30', '0901000005', 'dung.pham@highland.vn',     '079198000005', N'9 Trần Hưng Đạo, Quận 1, TP.HCM',         N'Thu ngân',              '2026-01-01'),
 ('E26_006', N'Hoàng Quốc Giang',    'MALE',   '1997-05-12', '0901000006', 'giang.hoang@highland.vn',   '079197000006', N'56 Hai Bà Trưng, Quận 1, TP.HCM',         N'Thu ngân',              '2026-01-01'),
 ('E26_007', N'Đỗ Hải Huy',          'MALE',   '2003-01-25', '0901000007', 'huy.do@highland.vn',        '079203000007', N'101 Lý Thái Tổ, Quận 10, TP.HCM',         N'Barista',               '2026-02-01'),
 ('E26_008', N'Vũ Thị Kim Khoa',     'FEMALE', '2002-08-14', '0901000008', 'khoa.vu@highland.vn',       '079202000008', N'34 Nguyễn Đình Chiểu, Quận 3, TP.HCM',     N'Barista',               '2026-02-01'),
 ('E26_009', N'Bùi Tấn Long',        'MALE',   '2004-04-03', '0901000009', 'long.bui@highland.vn',      '079204000009', N'67 Phan Xích Long, Phú Nhuận, TP.HCM',    N'Barista',               '2026-03-01'),
 ('E26_010', N'Đặng Thanh Nam',      'MALE',   '2003-12-20', '0901000010', 'nam.dang@highland.vn',      '079203000010', N'88 Cộng Hòa, Tân Bình, TP.HCM',           N'Server',                '2026-03-01'),
 ('E26_011', N'Ngô Thị Bích Phượng', 'FEMALE', '2004-06-09', '0901000011', 'phuong.ngo@highland.vn',    '079204000011', N'15 Âu Cơ, Tân Phú, TP.HCM',               N'Server',                '2026-03-15'),
 ('E26_012', N'Dương Minh Quân',     'MALE',   '2002-10-28', '0901000012', 'quan.duong@highland.vn',    '079202000012', N'29 Quang Trung, Gò Vấp, TP.HCM',          N'Server',                '2026-04-01'),
 ('E26_013', N'Lý Thị Thu Sơn',      'FEMALE', '1988-03-07', '0901000013', 'son.ly@highland.vn',        '079188000013', N'5 Nguyễn Văn Cừ, Quận 5, TP.HCM',         N'Security',              '2026-01-01'),
 ('E26_014', N'Hồ Ngọc Tuấn',        'MALE',   '1985-09-16', '0901000014', 'tuan.ho@highland.vn',       '079185000014', N'72 Lê Văn Sỹ, Quận 3, TP.HCM',            N'Security',              '2026-01-01'),
 ('E26_015', N'Phan Văn Uy',         'MALE',   '1987-12-01', '0901000015', 'uy.phan@highland.vn',       '079187000015', N'41 Bà Hạt, Quận 10, TP.HCM',              N'Security',              '2026-01-01'),
 ('E26_016', N'Nguyễn Tấn Việt',     'MALE',   '2003-07-19', '0901000016', 'viet.nguyen@highland.vn',   '079203000016', N'18 Nguyễn Thị Minh Khai, Quận 3, TP.HCM', N'Barista',               '2026-01-01')
) AS v(employee_id, full_name, gender, birth_day, phone_number, email, citizen_id, address, position_name, hire_date)
JOIN Position p ON p.position_name = v.position_name;

INSERT INTO PersonalInfo (employee_id, hometown, ethnicity, education_level, school, permanent_address) VALUES
('E26_001', N'TP. Hồ Chí Minh', N'Kinh', N'Đại học',   N'Đại học Kinh tế TP.HCM (UEH)',               N'12 Lê Lợi, Phường Bến Nghé, Quận 1, TP.HCM'),
('E26_002', N'Tiền Giang',      N'Kinh', N'Cao đẳng',  N'Cao đẳng Nghề Du lịch Sài Gòn',              N'Ấp Bình Hòa, Xã Mỹ Phong, TP. Mỹ Tho, Tiền Giang'),
('E26_003', N'Long An',         N'Kinh', N'Đại học',   N'Đại học Công nghiệp TP.HCM (IUH)',           N'Khu phố 3, Phường 2, TP. Tân An, Long An'),
('E26_004', N'Đồng Nai',        N'Kinh', N'Cao đẳng',  N'Cao đẳng Kinh tế Đối ngoại',                 N'Khu phố 5, Phường Tân Hiệp, TP. Biên Hòa, Đồng Nai'),
('E26_005', N'Bến Tre',         N'Kinh', N'Đại học',   N'Đại học Tài chính - Marketing (UFM)',        N'Ấp Phú Thạnh, Xã Phú Hưng, TP. Bến Tre, Bến Tre'),
('E26_006', N'TP. Hồ Chí Minh', N'Kinh', N'Cao đẳng',  N'Cao đẳng Kinh tế TP.HCM',                    N'56 Hai Bà Trưng, Phường Bến Nghé, Quận 1, TP.HCM'),
('E26_007', N'Bình Định',       N'Kinh', N'Đại học',   N'Đại học Bách khoa - ĐHQG TP.HCM',            N'Khu vực 4, Phường Nhơn Bình, TP. Quy Nhơn, Bình Định'),
('E26_008', N'Vĩnh Long',       N'Kinh', N'Đại học',   N'Đại học Khoa học Xã hội và Nhân văn TP.HCM', N'Ấp Tân Thạnh, Xã Tân Ngãi, TP. Vĩnh Long, Vĩnh Long'),
('E26_009', N'Khánh Hòa',       N'Kinh', N'Đại học',   N'Đại học Ngân hàng TP.HCM (HUB)',             N'Thôn Vĩnh Phương, Xã Vĩnh Phương, TP. Nha Trang, Khánh Hòa'),
('E26_010', N'Quảng Nam',       N'Kinh', N'Đại học',   N'Đại học Mở TP.HCM (OU)',                     N'Thôn 2, Xã Tam Phú, TP. Tam Kỳ, Quảng Nam'),
('E26_011', N'Tây Ninh',        N'Kinh', N'Đại học',   N'Đại học Công thương TP.HCM (HUIT)',          N'Ấp Thanh Bình, Xã Thanh Điền, Huyện Châu Thành, Tây Ninh'),
('E26_012', N'Đắk Lắk',         N'Ê-đê', N'Cao đẳng',  N'Cao đẳng Công thương TP.HCM',                N'Buôn Ky, Phường Tân Lập, TP. Buôn Ma Thuột, Đắk Lắk'),
('E26_013', N'Cần Thơ',         N'Hoa',  N'THPT',      N'THPT Nguyễn Trãi',                           N'Khu vực 2, Phường An Khánh, Quận Ninh Kiều, Cần Thơ'),
('E26_014', N'An Giang',        N'Kinh', N'THPT',      N'THPT Lê Quý Đôn',                            N'Khóm Bình Khánh 3, Phường Mỹ Bình, TP. Long Xuyên, An Giang'),
('E26_015', N'Bà Rịa - Vũng Tàu',N'Kinh', N'Trung cấp', N'Trung cấp Kỹ thuật và Nghiệp vụ',            N'Khu phố 6, Phường Thắng Nhì, TP. Vũng Tàu, Bà Rịa - Vũng Tàu'),
('E26_016', N'Bình Thuận',      N'Kinh', N'Đại học',   N'Đại học Kinh tế - Luật - ĐHQG TP.HCM (UEL)',  N'Khu phố 1, Phường Phú Tài, TP. Phan Thiết, Bình Thuận');

INSERT INTO BankAccount (employee_id, bank_name, bank_account) VALUES
('E26_001', N'Vietcombank', '0071000918273'),
('E26_002', N'Techcombank', '19036482910018'),
('E26_003', N'MB Bank',     '0982736451209'),
('E26_004', N'ACB',         '248192037'),
('E26_005', N'VietinBank',  '105872394812'),
('E26_006', N'TPBank',      '03918274651'),
('E26_007', N'Vietcombank', '1028394756'),
('E26_008', N'BIDV',        '31410008291746'),
('E26_009', N'Sacombank',   '060291837465'),
('E26_010', N'VPBank',      '782910465'),
('E26_011', N'Techcombank', '19038192746022'),
('E26_012', N'MB Bank',     '0369182746501'),
('E26_013', N'ACB',         '192837465'),
('E26_014', N'Agribank',    '6220205819273'),
('E26_015', N'BIDV',        '31010004928173'),
('E26_016', N'Vietcombank', '0511000482916');

INSERT INTO Account (employee_id, password, role, is_active, must_change_password)
SELECT employee_id, '123456',
       CASE WHEN employee_id = 'E26_001' THEN 'MANAGER' ELSE 'EMPLOYEE' END,
       1, 1
FROM Employee;

-- trigger sẽ tự cập nhật is_active = 0 cho E26_016
UPDATE Employee SET status = 'RESIGNED' WHERE employee_id = 'E26_016';
GO

INSERT INTO MonthlyHours (employee_id, month, year, hours) VALUES
('E26_001', 10, 2026, 198),
('E26_002', 10, 2026, 207),
('E26_003', 10, 2026, 198),
('E26_004', 10, 2026, 189),
('E26_005', 10, 2026, 198),
('E26_006', 10, 2026, 180),
('E26_007', 10, 2026, 92),
('E26_008', 10, 2026, 128),
('E26_009', 10, 2026, 85),
('E26_010', 10, 2026, 104),
('E26_011', 10, 2026, 96),
('E26_012', 10, 2026, 120),
('E26_013', 10, 2026, 189),
('E26_014', 10, 2026, 189),
('E26_015', 10, 2026, 180);

-- tạo số giờ tháng 9 lệch nhẹ so với tháng 10 để có số liệu đối chiếu
INSERT INTO MonthlyHours (employee_id, month, year, hours)
SELECT employee_id, 9, 2026,
       CAST(hours - (CAST(RIGHT(employee_id, 3) AS INT) % 4) * 9 AS DECIMAL(6,1))
FROM MonthlyHours
WHERE month = 10 AND year = 2026;

INSERT INTO MonthlyHours (employee_id, month, year, hours) VALUES ('E26_016', 9, 2026, 64);
UPDATE MonthlyHours SET hours = 180 WHERE month = 9 AND year = 2026 AND employee_id IN ('E26_013', 'E26_014', 'E26_015');

INSERT INTO Payroll (employee_id, month, year, period_start, period_end, salary_type, salary_rate,
                     hours, base_salary, allowance, revenue_bonus, total_salary)
SELECT e.employee_id, m.mth, 2026, m.ps, m.pe, p.salary_type, p.salary_rate,
       h.hours, b.base_salary, a.allowance, a.bonus, b.base_salary + a.allowance + a.bonus
FROM Employee e
JOIN Position p ON p.position_id = e.position_id
CROSS JOIN (VALUES (9,  CAST('2026-09-01' AS DATE), CAST('2026-09-30' AS DATE)),
                   (10, CAST('2026-10-01' AS DATE), CAST('2026-10-31' AS DATE))) AS m(mth, ps, pe)
JOIN MonthlyHours h ON h.employee_id = e.employee_id AND h.month = m.mth AND h.year = 2026
CROSS APPLY (SELECT CAST(CASE WHEN p.salary_type = 'FIXED' THEN p.salary_rate
                              ELSE p.salary_rate * h.hours END AS DECIMAL(14,0)) AS base_salary) b
CROSS APPLY (SELECT CAST(CASE p.position_name
                              WHEN N'Quản lý'               THEN 1000000
                              WHEN N'Master Barista Leader' THEN 500000
                              WHEN N'Thu ngân'              THEN 300000
                              WHEN N'Security'              THEN 300000
                              ELSE 0 END AS DECIMAL(12,0)) AS allowance,
                    CAST(CASE WHEN p.salary_type = 'FIXED' THEN 200000 ELSE 100000 END AS DECIMAL(12,0)) AS bonus) a;
GO

INSERT INTO ShiftSlot (shift_name, slot_no, start_time, end_time, is_full) VALUES
(N'Ca sáng',  1, '06:00', '15:00', 1),
(N'Ca sáng',  2, '06:00', '11:00', 0),
(N'Ca sáng',  3, '06:00', '12:00', 0),
(N'Ca sáng',  4, '06:00', '13:00', 0),
(N'Ca sáng',  5, '06:00', '14:00', 0),
(N'Ca chiều', 1, '14:00', '23:00', 1),
(N'Ca chiều', 2, '15:00', '23:00', 0),
(N'Ca chiều', 3, '16:00', '23:00', 0),
(N'Ca chiều', 4, '17:00', '23:00', 0),
(N'Ca chiều', 5, '18:00', '23:00', 0);
GO

INSERT INTO ShiftQuota (shift_name, position_id, quota, min_required)
SELECT v.shift_name, p.position_id, v.quota, v.min_required
FROM (VALUES
 (N'Ca sáng',  N'Quản lý',               1, 1),
 (N'Ca sáng',  N'Master Barista',        1, 1),
 (N'Ca sáng',  N'Thu ngân',              1, 1),
 (N'Ca sáng',  N'Barista',               1, 1),
 (N'Ca sáng',  N'Server',                1, 1),
 (N'Ca sáng',  N'Security',              1, 1),
 (N'Ca chiều', N'Master Barista Leader', 1, 1),
 (N'Ca chiều', N'Master Barista',        1, 1),
 (N'Ca chiều', N'Thu ngân',              1, 0),  -- ca chiều thu ngân không bắt buộc
 (N'Ca chiều', N'Barista',               1, 1),
 (N'Ca chiều', N'Server',                1, 1),
 (N'Ca chiều', N'Security',              1, 1)
) AS v(shift_name, position_name, quota, min_required)
JOIN Position p ON p.position_name = v.position_name;
GO

-- lịch 2 tuần từ 23/11 đến 06/12/2026:
-- tuần 1 đã chốt; tuần 2 full-time + bảo vệ đã chốt, part-time chốt tới thứ 4 còn lại đang chờ chốt
DECLARE @mon DATE = '2026-11-23';
DECLARE @D    TABLE (k INT PRIMARY KEY);
DECLARE @Rot  TABLE (o INT, p0 VARCHAR(10), p1 VARCHAR(10), p2 VARCHAR(10));
DECLARE @Plan TABLE (employee_id VARCHAR(10), k INT, shift_name NVARCHAR(20));

INSERT INTO @D VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12),(13);

INSERT INTO @Plan SELECT 'E26_001', k, N'Ca sáng'  FROM @D WHERE k NOT IN (1, 8);
INSERT INTO @Plan SELECT 'E26_002', k, N'Ca chiều' FROM @D WHERE k NOT IN (2, 9);
INSERT INTO @Plan SELECT 'E26_003', k, N'Ca sáng'  FROM @D WHERE k NOT IN (3, 10);
INSERT INTO @Plan SELECT 'E26_004', k, N'Ca chiều' FROM @D WHERE k NOT IN (4, 11);
INSERT INTO @Plan SELECT 'E26_005', k, N'Ca sáng'  FROM @D WHERE k NOT IN (5, 12);
INSERT INTO @Plan SELECT 'E26_006', k,
       CASE WHEN k IN (5, 12) THEN N'Ca sáng' ELSE N'Ca chiều' END
FROM @D WHERE k NOT IN (4, 11);

-- chia ca xoay vòng cho nhóm 3 người (Barista, Server, Security)
INSERT INTO @Rot VALUES (0, 'E26_007', 'E26_008', 'E26_009'),
                        (1, 'E26_010', 'E26_011', 'E26_012'),
                        (2, 'E26_013', 'E26_014', 'E26_015');
INSERT INTO @Plan
SELECT CHOOSE(((d.k + r.o) % 3) + 1, r.p0, r.p1, r.p2), d.k, N'Ca sáng'
FROM @D d CROSS JOIN @Rot r
UNION ALL
SELECT CHOOSE(((d.k + r.o + 2) % 3) + 1, r.p0, r.p1, r.p2), d.k, N'Ca chiều'
FROM @D d CROSS JOIN @Rot r;

INSERT INTO WorkSchedule (employee_id, work_date, shift_name, start_time, end_time, status)
SELECT p.employee_id, DATEADD(DAY, p.k, @mon), p.shift_name, s.start_time, s.end_time,
       CASE WHEN pos.salary_type = 'HOURLY' AND p.k >= 10 THEN 'REGISTERED' ELSE 'CONFIRMED' END
FROM @Plan p
JOIN Employee e   ON e.employee_id  = p.employee_id
JOIN Position pos ON pos.position_id = e.position_id
CROSS APPLY (SELECT CAST(RIGHT(p.employee_id, 3) AS INT) AS n) x
JOIN ShiftSlot s ON s.shift_name = p.shift_name
                AND s.slot_no = CASE WHEN pos.salary_type = 'FIXED' THEN 1 ELSE ((p.k + x.n) % 5) + 1 END
ORDER BY p.k, p.shift_name, p.employee_id;

-- cập nhật lại giờ ca sáng ngày 24/11 của E26_008 theo đơn đổi giờ đã duyệt
UPDATE WorkSchedule SET start_time = '06:00', end_time = '12:00'
WHERE employee_id = 'E26_008' AND work_date = '2026-11-24';
GO

-- chấm công mẫu từ 23/11 đến 26/11 (chừa ngày 27/11 để test check-in/check-out trực tiếp)
INSERT INTO Attendance (schedule_id, employee_id, work_date, check_in_time, check_out_time, status)
SELECT w.schedule_id, w.employee_id, w.work_date,
       DATEADD(MINUTE, CASE WHEN k.k = 0 THEN 20 ELSE -5 END,
               CAST(w.work_date AS DATETIME) + CAST(w.start_time AS DATETIME)),
       DATEADD(MINUTE, CASE WHEN k.k = 3 THEN -30 ELSE 5 END,
               CAST(w.work_date AS DATETIME) + CAST(w.end_time AS DATETIME)),
       CASE WHEN k.k = 0 THEN 'LATE' WHEN k.k = 3 THEN 'EARLY_LEAVE' ELSE 'ON_TIME' END
FROM WorkSchedule w
CROSS APPLY (SELECT (CAST(RIGHT(w.employee_id, 3) AS INT)
                     + DATEDIFF(DAY, '2026-11-23', w.work_date)) % 7 AS k) k
WHERE w.work_date BETWEEN '2026-11-23' AND '2026-11-26'
  AND w.status = 'CONFIRMED';

-- test ca vắng mặt
UPDATE Attendance
SET status = 'ABSENT', check_in_time = NULL, check_out_time = NULL
WHERE employee_id = 'E26_009' AND work_date = '2026-11-25';

-- test ca quên chấm công ra
UPDATE Attendance
SET check_out_time = NULL, status = 'ON_TIME'
WHERE employee_id = 'E26_008' AND work_date = '2026-11-25';

-- test quản lý sửa công có ghi log
UPDATE a
SET a.check_in_time = DATEADD(MINUTE, -5, CAST(a.work_date AS DATETIME) + CAST(w.start_time AS DATETIME)),
    a.status        = 'ON_TIME',
    a.edit_reason   = N'Nhân viên quên chấm công vào, đã xác minh với trưởng ca',
    a.edited_by     = 'E26_001',
    a.edited_at     = '2026-11-24T09:00:00'
FROM Attendance a
JOIN WorkSchedule w ON w.schedule_id = a.schedule_id
WHERE a.employee_id = 'E26_011' AND a.work_date = '2026-11-23';

INSERT INTO AttendanceLog (attendance_id, edited_by, edited_at, old_in, old_out, old_status,
                           new_in, new_out, new_status, reason)
SELECT attendance_id, 'E26_001', '2026-11-24T09:00:00', NULL, check_out_time, 'ON_TIME',
       check_in_time, check_out_time, 'ON_TIME', edit_reason
FROM Attendance
WHERE employee_id = 'E26_011' AND work_date = '2026-11-23';
GO

INSERT INTO LeaveRequest (employee_id, request_type, target_date, shift_name, new_shift_name, new_start_time, new_end_time, reason, status, created_at, reviewed_by, reviewed_at)
VALUES
('E26_007', 'LEAVE',        '2026-11-30', N'Ca chiều', NULL,       NULL,    NULL,    N'Có lịch thi học phần',                                  'PENDING',  '2026-11-26T20:15:00', NULL,      NULL),
('E26_003', 'LEAVE',        '2026-12-02', N'Ca sáng',  NULL,       NULL,    NULL,    N'Việc gia đình',                                         'PENDING',  '2026-11-26T08:30:00', NULL,      NULL),
('E26_011', 'SHIFT_CHANGE', '2026-11-30', N'Ca chiều', N'Ca sáng', '06:00', '12:00', N'Xin đổi từ ca chiều sang ca sáng do bận học buổi chiều', 'PENDING',  '2026-11-26T21:00:00', NULL,      NULL),
('E26_008', 'SHIFT_CHANGE', '2026-11-24', N'Ca sáng',  N'Ca sáng', '06:00', '12:00', N'Xin rút ngắn ca sáng do có lịch học',                  'APPROVED', '2026-11-22T10:00:00', 'E26_001', '2026-11-22T14:00:00'),
('E26_012', 'LEAVE',        '2026-11-28', N'Ca chiều', NULL,       NULL,    NULL,    N'Đi chơi với bạn',                                       'REJECTED', '2026-11-24T09:00:00', 'E26_001', '2026-11-24T16:00:00');
GO

INSERT INTO Notification (sender_id, receiver_id, title, content, created_at) VALUES
('E26_001', NULL,      N'Lịch làm tuần 30/11 - 06/12',  N'Cửa hàng trưởng đã chốt lịch làm tuần tới. Vui lòng kiểm tra và đăng ký các ca còn lại trước 20h Chủ nhật.', '2026-11-26T18:00:00'),
('E26_001', NULL,      N'Họp cửa hàng thứ Hai',         N'Họp toàn bộ nhân viên lúc 05:45 sáng thứ Hai ngày 30/11 tại cửa hàng.',                                   '2026-11-26T18:30:00'),
('E26_001', 'E26_009', N'Nhắc nhở vắng không phép',     N'Ngày 25/11 bạn vắng ca sáng mà không báo trước. Hãy báo cửa hàng trưởng sớm hơn cho lần sau.',            '2026-11-26T08:00:00'),
('E26_001', 'E26_008', N'Bổ sung chấm công ra',         N'Ngày 25/11 bạn chưa chấm công ra ca. Vui lòng liên hệ cửa hàng trưởng để xác nhận.',                       '2026-11-26T09:00:00'),
('E26_001', NULL,      N'Bảng lương tháng 10 đã chốt',  N'Bảng lương kỳ 01/10/2026 - 31/10/2026 đã được cập nhật, vui lòng xem trong mục Bảng lương.',                '2026-11-05T10:00:00');

INSERT INTO NotificationRead (notification_id, employee_id) VALUES (3, 'E26_009');
INSERT INTO NotificationRead (notification_id, employee_id)
SELECT 5, employee_id FROM Employee WHERE status = 'ACTIVE';
GO

INSERT INTO MonthlyRevenue (month, year, total_revenue) VALUES
(1, 2025, 520000000), (2, 2025, 480000000), (3, 2025, 545000000), (4, 2025, 560000000),
(5, 2025, 590000000), (6, 2025, 575000000), (7, 2025, 610000000), (8, 2025, 625000000),
(9, 2025, 598000000), (10, 2025, 640000000), (11, 2025, 655000000), (12, 2025, 720000000),
(1, 2026, 560000000), (2, 2026, 515000000), (3, 2026, 585000000), (4, 2026, 600000000),
(5, 2026, 630000000), (6, 2026, 615000000), (7, 2026, 655000000), (8, 2026, 670000000),
(9, 2026, 640000000), (10, 2026, 690000000), (11, 2026, 625000000);
GO
