-- =============================================================================
-- SCRIPT SEED DATA CHUẨN HỆ THỐNG TOÁN TƯ DUY (TOANTUDUY)
-- Phạm vi chương trình đào tạo: 3 khóa học chính (FingerMath, Soroban, Toán Logic)
-- Mỗi khóa gồm 4 cấp độ từ Nhập môn đến Nâng cao/Chuyên sâu.
-- Mật khẩu chung toàn bộ tài khoản: Demo123@
-- Mã PIN mặc định phụ huynh:        123456
-- =============================================================================
EXEC sp_MSforeachtable "ALTER TABLE ? NOCHECK CONSTRAINT ALL";
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;

BEGIN TRY
    BEGIN TRANSACTION;

    -- Mốc thời gian động theo giờ Việt Nam (UTC+7) để lịch học, bài tập, lương luôn hợp lệ
    DECLARE @NowUtc DATETIME = GETUTCDATE();
    DECLARE @Today DATE = CAST(DATEADD(HOUR, 7, @NowUtc) AS DATE);
    DECLARE @CurMonth INT = MONTH(@Today);
    DECLARE @CurYear INT = YEAR(@Today);

    DECLARE @PwdHash NVARCHAR(500) = N'AQAAAAIAAYagAAAAEHM+Y3KWyNGN5IxWggN82WozixRzITNYz0Y1hcYaLtcZtbTGzV4zfC9O6p5d2Ska+Q==';
    DECLARE @PinHash NVARCHAR(255) = N'AQAAAAIAAYagAAAAEG+3taeaJKNsPIe1A989AYqIM09eNS0fuLOHYuaF4Nhi4ogeuDZEsbj93BxItz6irw==';

    PRINT N'>>> 1. Đang dọn dẹp dữ liệu cũ theo đúng thứ tự khóa ngoại...';
    DELETE FROM [dbo].[MESSAGE];
    DELETE FROM [dbo].[CONVERSATION];
    DELETE FROM [dbo].[SALARY_ADJUSTMENT];
    DELETE FROM [dbo].[PAYROLL_SUMMARY];
    DELETE FROM [dbo].[TEACHER_SALARY_CONFIG];
    DELETE FROM [dbo].[USER_INBOX];
    DELETE FROM [dbo].[OUTBOX];
    DELETE FROM [dbo].[NOTIFICATION_SETTING];
    DELETE FROM [dbo].[NOTIFICATION];
    DELETE FROM [dbo].[QUESTION_ASSIGNMENT];
    DELETE FROM [dbo].[STUDENT_ASSIGNMENT];
    DELETE FROM [dbo].[ASSIGNMENT];
    DELETE FROM [dbo].[QUESTION];
    DELETE FROM [dbo].[QUESTION_BANK];
    DELETE FROM [dbo].[LEAVE_REQUEST];
    DELETE FROM [dbo].[ATTENDANCE];
    DELETE FROM [dbo].[LESSON];
    DELETE FROM [dbo].[CLASS_STUDENT];
    DELETE FROM [dbo].[EMAIL_VERIFICATION_TOKEN];
    DELETE FROM [dbo].[INVOICE];
    DELETE FROM [dbo].[CLASS_SCHEDULE];
    DELETE FROM [dbo].[CLASSES];
    DELETE FROM [dbo].[StudentBadge];
    DELETE FROM [dbo].[BADGE];
    DELETE FROM [dbo].[STUDENT_PROFILE];
    DELETE FROM [dbo].[PARENT_PROFILE];
    DELETE FROM [dbo].[TEACHER_PROFILE];
    DELETE FROM [dbo].[ADMIN_PROFILE];
    DELETE FROM [dbo].[COURSE_LEVEL];
    DELETE FROM [dbo].[COURSE];
    DELETE FROM [dbo].[AspNetUserRoles];
    DELETE FROM [dbo].[AspNetUserClaims];
    DELETE FROM [dbo].[AspNetUserLogins];
    DELETE FROM [dbo].[AspNetUserTokens];
    DELETE FROM [dbo].[ACCOUNT];

    -- =========================================================================
    -- 2. BẢNG ACCOUNT (17 tài khoản: 2 Admin, 5 Giáo viên, 10 Phụ huynh)
    -- Lưu ý: Web Login kiểm tra định dạng SĐT (10 số), nên tài khoản SĐT
    -- 0901000000 (Admin) & 0902000001 (Giáo viên chính) đứng đầu để dùng cả Web & Mobile.
    -- Admin123 / Teacher123 vẫn giữ lại để test nhanh qua API / Swagger.
    -- =========================================================================
    PRINT N'>>> 2. Đang nạp tài khoản và hồ sơ người dùng...';
    SET IDENTITY_INSERT [dbo].[ACCOUNT] ON;
    INSERT INTO [dbo].[ACCOUNT] (
        id, phone, password_hash, role, refresh_token, is_active, created_at,
        UserName, NormalizedUserName, Email, NormalizedEmail,
        EmailConfirmed, PhoneNumberConfirmed, TwoFactorEnabled, LockoutEnabled, AccessFailedCount,
        SecurityStamp, ConcurrencyStamp
    ) VALUES
    -- 2 Admin
    (1,  '0901000000', @PwdHash, 'Admin',   NULL, 1, DATEADD(MONTH, -6, @NowUtc), '0901000000', '0901000000', 'admin@toantuduy.edu.vn',      'ADMIN@TOANTUDUY.EDU.VN',      1, 1, 0, 0, 0, REPLACE(NEWID(),'-',''), REPLACE(NEWID(),'-','')),
    (2,  '0901999999', @PwdHash, 'Admin',   NULL, 1, DATEADD(MONTH, -6, @NowUtc), 'Admin123',   'ADMIN123',   'admin123@toantuduy.edu.vn',   'ADMIN123@TOANTUDUY.EDU.VN',   1, 1, 0, 0, 0, REPLACE(NEWID(),'-',''), REPLACE(NEWID(),'-','')),
    -- 5 Giáo viên (0902000001 là GV chính phụ trách 3 lớp FGM/SRB/LOG)
    (3,  '0902000001', @PwdHash, 'Teacher', NULL, 1, DATEADD(MONTH, -6, @NowUtc), '0902000001', '0902000001', 'gv.minhkhang@toantuduy.edu.vn','GV.MINHKHANG@TOANTUDUY.EDU.VN',1, 1, 0, 0, 0, REPLACE(NEWID(),'-',''), REPLACE(NEWID(),'-','')),
    (4,  '0902000002', @PwdHash, 'Teacher', NULL, 1, DATEADD(MONTH, -6, @NowUtc), '0902000002', '0902000002', 'gv.maianh@toantuduy.edu.vn',  'GV.MAIANH@TOANTUDUY.EDU.VN',  1, 1, 0, 0, 0, REPLACE(NEWID(),'-',''), REPLACE(NEWID(),'-','')),
    (5,  '0902000003', @PwdHash, 'Teacher', NULL, 1, DATEADD(MONTH, -6, @NowUtc), '0902000003', '0902000003', 'gv.nhathao@toantuduy.edu.vn', 'GV.NHATHAO@TOANTUDUY.EDU.VN', 1, 1, 0, 0, 0, REPLACE(NEWID(),'-',''), REPLACE(NEWID(),'-','')),
    (6,  '0902000004', @PwdHash, 'Teacher', NULL, 1, DATEADD(MONTH, -6, @NowUtc), '0902000004', '0902000004', 'gv.thanhthao@toantuduy.edu.vn','GV.THANHTHAO@TOANTUDUY.EDU.VN',1, 1, 0, 0, 0, REPLACE(NEWID(),'-',''), REPLACE(NEWID(),'-','')),
    (7,  '0902999999', @PwdHash, 'Teacher', NULL, 1, DATEADD(MONTH, -6, @NowUtc), 'Teacher123', 'TEACHER123', 'teacher123@toantuduy.edu.vn', 'TEACHER123@TOANTUDUY.EDU.VN', 1, 1, 0, 0, 0, REPLACE(NEWID(),'-',''), REPLACE(NEWID(),'-','')),
    -- 10 Phụ huynh
    (8,  '0903000001', @PwdHash, 'Parent',  NULL, 1, DATEADD(MONTH, -5, @NowUtc), '0903000001', '0903000001', 'phuhuynh01@toantuduy.edu.vn', 'PHUHUYNH01@TOANTUDUY.EDU.VN', 1, 1, 0, 0, 0, REPLACE(NEWID(),'-',''), REPLACE(NEWID(),'-','')),
    (9,  '0903000002', @PwdHash, 'Parent',  NULL, 1, DATEADD(MONTH, -5, @NowUtc), '0903000002', '0903000002', 'phuhuynh02@toantuduy.edu.vn', 'PHUHUYNH02@TOANTUDUY.EDU.VN', 1, 1, 0, 0, 0, REPLACE(NEWID(),'-',''), REPLACE(NEWID(),'-','')),
    (10, '0903000003', @PwdHash, 'Parent',  NULL, 1, DATEADD(MONTH, -5, @NowUtc), '0903000003', '0903000003', 'phuhuynh03@toantuduy.edu.vn', 'PHUHUYNH03@TOANTUDUY.EDU.VN', 1, 1, 0, 0, 0, REPLACE(NEWID(),'-',''), REPLACE(NEWID(),'-','')),
    (11, '0903000004', @PwdHash, 'Parent',  NULL, 1, DATEADD(MONTH, -5, @NowUtc), '0903000004', '0903000004', 'phuhuynh04@toantuduy.edu.vn', 'PHUHUYNH04@TOANTUDUY.EDU.VN', 1, 1, 0, 0, 0, REPLACE(NEWID(),'-',''), REPLACE(NEWID(),'-','')),
    (12, '0903000005', @PwdHash, 'Parent',  NULL, 1, DATEADD(MONTH, -5, @NowUtc), '0903000005', '0903000005', 'phuhuynh05@toantuduy.edu.vn', 'PHUHUYNH05@TOANTUDUY.EDU.VN', 1, 1, 0, 0, 0, REPLACE(NEWID(),'-',''), REPLACE(NEWID(),'-','')),
    (13, '0903000006', @PwdHash, 'Parent',  NULL, 1, DATEADD(MONTH, -5, @NowUtc), '0903000006', '0903000006', 'phuhuynh06@toantuduy.edu.vn', 'PHUHUYNH06@TOANTUDUY.EDU.VN', 1, 1, 0, 0, 0, REPLACE(NEWID(),'-',''), REPLACE(NEWID(),'-','')),
    (14, '0903000007', @PwdHash, 'Parent',  NULL, 1, DATEADD(MONTH, -5, @NowUtc), '0903000007', '0903000007', 'phuhuynh07@toantuduy.edu.vn', 'PHUHUYNH07@TOANTUDUY.EDU.VN', 1, 1, 0, 0, 0, REPLACE(NEWID(),'-',''), REPLACE(NEWID(),'-','')),
    (15, '0903000008', @PwdHash, 'Parent',  NULL, 1, DATEADD(MONTH, -5, @NowUtc), '0903000008', '0903000008', 'phuhuynh08@toantuduy.edu.vn', 'PHUHUYNH08@TOANTUDUY.EDU.VN', 1, 1, 0, 0, 0, REPLACE(NEWID(),'-',''), REPLACE(NEWID(),'-','')),
    (16, '0903000009', @PwdHash, 'Parent',  NULL, 1, DATEADD(MONTH, -5, @NowUtc), '0903000009', '0903000009', 'phuhuynh09@toantuduy.edu.vn', 'PHUHUYNH09@TOANTUDUY.EDU.VN', 1, 1, 0, 0, 0, REPLACE(NEWID(),'-',''), REPLACE(NEWID(),'-','')),
    (17, '0903000010', @PwdHash, 'Parent',  NULL, 1, DATEADD(MONTH, -5, @NowUtc), '0903000010', '0903000010', 'phuhuynh10@toantuduy.edu.vn', 'PHUHUYNH10@TOANTUDUY.EDU.VN', 1, 1, 0, 0, 0, REPLACE(NEWID(),'-',''), REPLACE(NEWID(),'-',''));
    SET IDENTITY_INSERT [dbo].[ACCOUNT] OFF;

    UPDATE [dbo].[ACCOUNT]
    SET Email = N'lamkhanhnha353@gmail.com',
        NormalizedEmail = N'LAMKHANHNHA353@GMAIL.COM'
    WHERE phone = '0902000001' AND role = 'Teacher';

    UPDATE [dbo].[ACCOUNT]
    SET Email = N'nhakhanhlam20@gmail.com',
        NormalizedEmail = N'NHAKHANHLAM20@GMAIL.COM'
    WHERE phone = '0903000001' AND role = 'Parent';

    SET IDENTITY_INSERT [dbo].[ADMIN_PROFILE] ON;
    INSERT INTO [dbo].[ADMIN_PROFILE] (id, account_id, full_name, avatar, created_at) VALUES
    (1, 1, N'Quản trị viên Hệ thống', 'https://api.dicebear.com/7.x/avataaars/svg?seed=admin1', DATEADD(MONTH, -6, @NowUtc)),
    (2, 2, N'Quản trị viên Demo',     'https://api.dicebear.com/7.x/avataaars/svg?seed=admin2', DATEADD(MONTH, -6, @NowUtc));
    SET IDENTITY_INSERT [dbo].[ADMIN_PROFILE] OFF;

    SET IDENTITY_INSERT [dbo].[TEACHER_PROFILE] ON;
    INSERT INTO [dbo].[TEACHER_PROFILE] (id, account_id, full_name, email, avatar, specialize, created_at) VALUES
    (1, 3, N'Trần Minh Khang', 'gv.minhkhang@toantuduy.edu.vn','https://api.dicebear.com/7.x/avataaars/svg?seed=teacher1', N'FingerMath, Soroban & Toán Logic Tổng hợp', CONVERT(VARCHAR(19), DATEADD(MONTH, -6, @NowUtc), 120)),
    (2, 4, N'Nguyễn Mai Anh',  'gv.maianh@toantuduy.edu.vn',   'https://api.dicebear.com/7.x/avataaars/svg?seed=teacher2', N'Chuyên gia FingerMath Mầm non & Tiểu học', CONVERT(VARCHAR(19), DATEADD(MONTH, -6, @NowUtc), 120)),
    (3, 5, N'Huỳnh Nhật Hào',  'gv.nhathao@toantuduy.edu.vn',  'https://api.dicebear.com/7.x/avataaars/svg?seed=teacher3', N'Chuyên gia Bàn tính Soroban & Ảo tính Anzan', CONVERT(VARCHAR(19), DATEADD(MONTH, -6, @NowUtc), 120)),
    (4, 6, N'Phạm Thanh Thảo', 'gv.thanhthao@toantuduy.edu.vn','https://api.dicebear.com/7.x/avataaars/svg?seed=teacher4', N'Chuyên gia Toán Logic & Sơ đồ Bar Model', CONVERT(VARCHAR(19), DATEADD(MONTH, -6, @NowUtc), 120)),
    (5, 7, N'Hoàng Quốc Bảo',  'teacher123@toantuduy.edu.vn',  'https://api.dicebear.com/7.x/avataaars/svg?seed=teacher5', N'Chuyên gia Toán Logic Nâng cao & Soroban', CONVERT(VARCHAR(19), DATEADD(MONTH, -6, @NowUtc), 120));
    SET IDENTITY_INSERT [dbo].[TEACHER_PROFILE] OFF;

    UPDATE [dbo].[TEACHER_PROFILE]
    SET email = N'lamkhanhnha353@gmail.com'
    WHERE account_id = (SELECT id FROM [dbo].[ACCOUNT] WHERE phone = '0902000001' AND role = 'Teacher');

    SET IDENTITY_INSERT [dbo].[TEACHER_SALARY_CONFIG] ON;
    INSERT INTO [dbo].[TEACHER_SALARY_CONFIG] (id, teacher_id, base_rate_per_session) VALUES
    (1, 1, 350000.00),
    (2, 2, 320000.00),
    (3, 3, 360000.00),
    (4, 4, 340000.00),
    (5, 5, 380000.00);
    SET IDENTITY_INSERT [dbo].[TEACHER_SALARY_CONFIG] OFF;

    SET IDENTITY_INSERT [dbo].[PARENT_PROFILE] ON;
    INSERT INTO [dbo].[PARENT_PROFILE] (id, account_id, full_name, pin, avatar, created_at) VALUES
    (1,  8,  N'Trần Quang Huy',   @PinHash, 'https://api.dicebear.com/7.x/avataaars/svg?seed=parent1',  DATEADD(MONTH, -5, @NowUtc)),
    (2,  9,  N'Nguyễn Thu Trang', @PinHash, 'https://api.dicebear.com/7.x/avataaars/svg?seed=parent2',  DATEADD(MONTH, -5, @NowUtc)),
    (3,  10, N'Lê Hoàng Nam',     @PinHash, 'https://api.dicebear.com/7.x/avataaars/svg?seed=parent3',  DATEADD(MONTH, -5, @NowUtc)),
    (4,  11, N'Phạm Mỹ Duyên',    @PinHash, 'https://api.dicebear.com/7.x/avataaars/svg?seed=parent4',  DATEADD(MONTH, -5, @NowUtc)),
    (5,  12, N'Vũ Đình Trọng',    @PinHash, 'https://api.dicebear.com/7.x/avataaars/svg?seed=parent5',  DATEADD(MONTH, -5, @NowUtc)),
    (6,  13, N'Hoàng Lan Anh',    @PinHash, 'https://api.dicebear.com/7.x/avataaars/svg?seed=parent6',  DATEADD(MONTH, -5, @NowUtc)),
    (7,  14, N'Đỗ Quốc Hùng',     @PinHash, 'https://api.dicebear.com/7.x/avataaars/svg?seed=parent7',  DATEADD(MONTH, -5, @NowUtc)),
    (8,  15, N'Bùi Phương Thảo',  @PinHash, 'https://api.dicebear.com/7.x/avataaars/svg?seed=parent8',  DATEADD(MONTH, -5, @NowUtc)),
    (9,  16, N'Ngô Tiến Đạt',     @PinHash, 'https://api.dicebear.com/7.x/avataaars/svg?seed=parent9',  DATEADD(MONTH, -5, @NowUtc)),
    (10, 17, N'Đặng Kim Ngân',    @PinHash, 'https://api.dicebear.com/7.x/avataaars/svg?seed=parent10', DATEADD(MONTH, -5, @NowUtc));
    SET IDENTITY_INSERT [dbo].[PARENT_PROFILE] OFF;

    -- 15 học sinh (Parent 1 và Parent 2 mỗi nhà có 2 bé để test đa hồ sơ)
    SET IDENTITY_INSERT [dbo].[STUDENT_PROFILE] ON;
    INSERT INTO [dbo].[STUDENT_PROFILE] (id, parent_id, full_name, avatar, total_points, gender, stars, streak_days, is_active, created_at) VALUES
    (1,  1,  N'Trần Minh Khôi',   'https://api.dicebear.com/7.x/bottts/svg?seed=hs1',  750,  N'Nam', 38, 10, 1, DATEADD(MONTH, -4, @NowUtc)),
    (2,  1,  N'Trần Bảo Ngọc',    'https://api.dicebear.com/7.x/bottts/svg?seed=hs2',  540,  N'Nữ',  27, 7,  1, DATEADD(MONTH, -4, @NowUtc)),
    (3,  2,  N'Nguyễn Hoàng Nam', 'https://api.dicebear.com/7.x/bottts/svg?seed=hs3',  890,  N'Nam', 46, 14, 1, DATEADD(MONTH, -4, @NowUtc)),
    (4,  2,  N'Nguyễn Thảo My',   'https://api.dicebear.com/7.x/bottts/svg?seed=hs4',  420,  N'Nữ',  21, 5,  1, DATEADD(MONTH, -4, @NowUtc)),
    (5,  3,  N'Lê Gia Hưng',      'https://api.dicebear.com/7.x/bottts/svg?seed=hs5',  620,  N'Nam', 30, 8,  1, DATEADD(MONTH, -4, @NowUtc)),
    (6,  4,  N'Phạm Hải Đăng',    'https://api.dicebear.com/7.x/bottts/svg?seed=hs6',  980,  N'Nam', 54, 18, 1, DATEADD(MONTH, -4, @NowUtc)),
    (7,  5,  N'Vũ Quỳnh Anh',     'https://api.dicebear.com/7.x/bottts/svg?seed=hs7',  510,  N'Nữ',  25, 6,  1, DATEADD(MONTH, -4, @NowUtc)),
    (8,  6,  N'Hoàng Tuấn Kiệt',  'https://api.dicebear.com/7.x/bottts/svg?seed=hs8',  710,  N'Nam', 36, 9,  1, DATEADD(MONTH, -4, @NowUtc)),
    (9,  7,  N'Đỗ Minh Trí',      'https://api.dicebear.com/7.x/bottts/svg?seed=hs9',  1120, N'Nam', 62, 21, 1, DATEADD(MONTH, -4, @NowUtc)),
    (10, 8,  N'Bùi Phương Linh',  'https://api.dicebear.com/7.x/bottts/svg?seed=hs10', 640,  N'Nữ',  32, 8,  1, DATEADD(MONTH, -4, @NowUtc)),
    (11, 8,  N'Bùi Quang Dũng',   'https://api.dicebear.com/7.x/bottts/svg?seed=hs11', 460,  N'Nam', 22, 4,  1, DATEADD(MONTH, -4, @NowUtc)),
    (12, 9,  N'Ngô Thảo Nguyên',  'https://api.dicebear.com/7.x/bottts/svg?seed=hs12', 850,  N'Nữ',  44, 13, 1, DATEADD(MONTH, -4, @NowUtc)),
    (13, 10, N'Đặng Bảo Trâm',    'https://api.dicebear.com/7.x/bottts/svg?seed=hs13', 390,  N'Nữ',  19, 3,  1, DATEADD(MONTH, -4, @NowUtc)),
    (14, 3,  N'Lê Minh Anh',      'https://api.dicebear.com/7.x/bottts/svg?seed=hs14', 530,  N'Nữ',  26, 6,  1, DATEADD(MONTH, -4, @NowUtc)),
    (15, 4,  N'Phạm Gia Bảo',     'https://api.dicebear.com/7.x/bottts/svg?seed=hs15', 790,  N'Nam', 40, 11, 1, DATEADD(MONTH, -4, @NowUtc));
    SET IDENTITY_INSERT [dbo].[STUDENT_PROFILE] OFF;

    -- =========================================================================
    -- 3. BẢNG COURSE (ĐÚNG 3 KHÓA HỌC: FingerMath, Soroban, Toán Logic)
    -- =========================================================================
    PRINT N'>>> 3. Đang nạp 3 khóa học chính và 12 cấp độ...';
    SET IDENTITY_INSERT [dbo].[COURSE] ON;
    INSERT INTO [dbo].[COURSE] (id, code, name, description, min_age, max_age, image_url, video_url, benefits, facility_images, rating, reviews, status, created_at, updated_at) VALUES
    (1, 'FGM', N'FingerMath - Toán Ngón Tay Tư Duy',
        N'Phương pháp tính nhẩm nhanh bằng đôi bàn tay dành cho trẻ 4-8 tuổi, giúp bé làm quen với các con số tự nhiên và thực hiện thành thạo phép cộng trừ trong phạm vi 99 một cách trực quan, vui nhộn.',
        4, 8, 'https://images.unsplash.com/photo-1509228468518-180dd4864904?w=800', 'https://res.cloudinary.com/dys3ii0ow/video/upload/v1793207337/Kh%C3%B3a_h%E1%BB%8Dc_T%C3%ADnh_to%C3%A1n_v%C3%A0_%E1%BA%A3o_t%C3%ADnh_Soroban_cho_b%C3%A9_3_%C4%91%E1%BA%BFn_8_tu%E1%BB%95i_online-video-cutter.com_sqdbb3.mp4',
        N'["Phát triển khả năng tính nhẩm trong phạm vi 99 không cần nháp","Kích thích đồng đều hai bán cầu não trái và não phải","Tạo nền tảng vững chắc và niềm yêu thích toán học từ sớm"]',
        N'["https://images.unsplash.com/photo-1580582932707-520aed937b7b?w=600","https://images.unsplash.com/photo-1503676260728-1c00da094a0b?w=600"]',
        4.9, 128, 'ACTIVE', DATEADD(MONTH, -6, @NowUtc), @NowUtc),

    (2, 'SRB', N'Soroban - Bàn Tính Số Học Nhật Bản',
        N'Chương trình rèn luyện trí não chuẩn Nhật Bản qua bàn tính gảy Soroban và kỹ thuật ảo tính Anzan, giúp trẻ 6-12 tuổi tăng cường độ tập trung, ghi nhớ hình ảnh và tính nhẩm siêu tốc.',
        6, 12, 'https://images.unsplash.com/photo-1596495578065-6e0763fa1178?w=800', 'https://res.cloudinary.com/dys3ii0ow/video/upload/v1793207337/Kh%C3%B3a_h%E1%BB%8Dc_T%C3%ADnh_to%C3%A1n_v%C3%A0_%E1%BA%A3o_t%C3%ADnh_Soroban_cho_b%C3%A9_3_%C4%91%E1%BA%BFn_8_tu%E1%BB%95i_online-video-cutter.com_sqdbb3.mp4',
        N'["Thành thạo thao tác gảy hạt bàn tính và ảo tính Anzan","Cải thiện vượt bậc khả năng tập trung và ghi nhớ hình ảnh","Xử lý phép tính cộng, trừ, nhân, chia nhiều chữ số chính xác"]',
        N'["https://images.unsplash.com/photo-1580582932707-520aed937b7b?w=600","https://images.unsplash.com/photo-1427504494785-3a9ca7044f45?w=600"]',
        4.9, 215, 'ACTIVE', DATEADD(MONTH, -6, @NowUtc), @NowUtc),

    (3, 'LOG', N'Toán Logic - Tư Duy Suy Luận & Giải Quyết Vấn Đề',
        N'Chương trình phát triển tư duy phản biện, suy luận quy luật, mô hình hóa sơ đồ thanh Bar Model và hình học trực quan, giúp trẻ 6-14 tuổi hiểu sâu bản chất toán học và tự tin giải quyết bài toán thực tế.',
        6, 14, 'https://images.unsplash.com/photo-1503676260728-1c00da094a0b?w=800', 'https://res.cloudinary.com/dys3ii0ow/video/upload/v1793207337/Kh%C3%B3a_h%E1%BB%8Dc_T%C3%ADnh_to%C3%A1n_v%C3%A0_%E1%BA%A3o_t%C3%ADnh_Soroban_cho_b%C3%A9_3_%C4%91%E1%BA%BFn_8_tu%E1%BB%95i_online-video-cutter.com_sqdbb3.mp4',
        N'["Rèn luyện tư duy suy luận logic, tìm quy luật và lập luận chặt chẽ","Thành thạo phương pháp vẽ sơ đồ Bar Model giải toán có lời văn","Phát triển trí tưởng tượng không gian và kỹ năng giải quyết vấn đề"]',
        N'["https://images.unsplash.com/photo-1577896851231-70ef18881754?w=600","https://images.unsplash.com/photo-1580582932707-520aed937b7b?w=600"]',
        4.8, 164, 'ACTIVE', DATEADD(MONTH, -6, @NowUtc), @NowUtc);
    SET IDENTITY_INSERT [dbo].[COURSE] OFF;

    -- =========================================================================
    -- 4. BẢNG COURSE_LEVEL (12 cấp độ: 4 cấp độ / khóa)
    -- =========================================================================
    SET IDENTITY_INSERT [dbo].[COURSE_LEVEL] ON;
    INSERT INTO [dbo].[COURSE_LEVEL] (id, course_id, code, name, order_index, status, fee, total_sessions, syllabus, faqs, created_at, updated_at) VALUES
    -- FingerMath (4 cấp độ)
    (1, 1, 'FGM-L1', N'FingerMath Cấp độ 1 - Nhập môn (Nhận diện số 0-9)', 1, 'ACTIVE', 1800000.00, 16,
        N'["Tuần 1-2: Quy ước các ngón tay phải từ 0 đến 9 (Anh béo, Anh gầy)","Tuần 3-4: Cộng trừ đơn giản một chữ số không nhớ trên bàn tay phải","Tuần 5-6: Trò chơi phản xạ nhận diện số qua ngón tay","Tuần 7-8: Ôn tập tổng hợp và kiểm tra đánh giá cấp độ 1"]',
        N'[{"q":"Bé 4 tuổi chưa biết viết số có học được không?","a":"Hoàn toàn được. Phương pháp FingerMath tiếp cận qua hình ảnh ngón tay trực quan nên rất phù hợp cho trẻ mầm non."},{"q":"Mỗi tuần bé học mấy buổi?","a":"Lớp học tiêu chuẩn gồm 2 buổi mỗi tuần, mỗi buổi 90 phút."}]',
        DATEADD(MONTH, -6, @NowUtc), @NowUtc),
    (2, 1, 'FGM-L2', N'FingerMath Cấp độ 2 - Cơ bản (Phạm vi 0-99 không nhớ)', 2, 'ACTIVE', 2100000.00, 20,
        N'["Tuần 1-3: Quy ước hàng chục trên bàn tay trái (10 đến 90)","Tuần 4-6: Ghép hai bàn tay biểu diễn và đọc nhanh số từ 0 đến 99","Tuần 7-9: Phép cộng trừ hai chữ số không nhớ trên hai bàn tay","Tuần 10: Kiểm tra đánh giá tốc độ phản xạ cấp độ 2"]',
        N'[{"q":"Sau cấp độ 2 bé tính được đến số mấy?","a":"Bé có thể cộng trừ không nhớ thành thạo các số có 2 chữ số trong phạm vi 99."}]',
        DATEADD(MONTH, -6, @NowUtc), @NowUtc),
    (3, 1, 'FGM-L3', N'FingerMath Cấp độ 3 - Trung cấp (Anh bạn nhỏ có nhớ)', 3, 'ACTIVE', 2400000.00, 24,
        N'["Tuần 1-3: Công thức Anh bạn nhỏ cộng (+4, +3, +2, +1 với hạt 5)","Tuần 4-6: Công thức Anh bạn nhỏ trừ (-4, -3, -2, -1 với hạt 5)","Tuần 7-10: Kết hợp anh bạn nhỏ trên cả hai bàn tay","Tuần 11-12: Đấu trí tính nhẩm theo nhịp và tổng kết cấp độ 3"]',
        N'[{"q":"Bé có cần ôn lại cấp độ 2 trước khi học cấp độ 3 không?","a":"Bé cần nắm vững quy ước số 0-99 trên hai bàn tay để tiếp thu công thức Anh bạn nhỏ dễ dàng."}]',
        DATEADD(MONTH, -6, @NowUtc), @NowUtc),
    (4, 1, 'FGM-L4', N'FingerMath Cấp độ 4 - Nâng cao (Anh bạn lớn & Tốc độ)', 4, 'ACTIVE', 2700000.00, 24,
        N'["Tuần 1-4: Công thức Anh bạn lớn cộng trừ qua cầu 10","Tuần 5-8: Chuỗi phép tính hỗn hợp 5-8 số hạng liên tiếp","Tuần 9-11: Luyện phản xạ tính nhẩm không nhìn tay","Tuần 12: Thi lấy chứng nhận tốt nghiệp FingerMath"]',
        N'[{"q":"Học xong FingerMath bé có thể chuyển sang Soroban không?","a":"Có, FingerMath là bước đệm tuyệt vời để bé bước lên Soroban nâng cao."}]',
        DATEADD(MONTH, -6, @NowUtc), @NowUtc),

    -- Soroban (4 cấp độ)
    (5, 2, 'SRB-L1', N'Soroban Cấp độ 1 - Cơ bản (Làm quen bàn tính)', 1, 'ACTIVE', 2400000.00, 24,
        N'["Tuần 1-2: Cấu tạo bàn tính Soroban, tư thế ngồi và cách cầm bút gảy hạt","Tuần 3-5: Gảy hạt cộng trừ trực tiếp trên hàng đơn vị và hàng chục","Tuần 6-9: Nhập môn công thức Anh bạn nhỏ cộng và trừ","Tuần 10-12: Luyện tập tốc độ cơ bản và kiểm tra đánh giá cấp độ 1"]',
        N'[{"q":"Trung tâm có phát bàn tính Soroban cho bé không?","a":"Có, học viên đăng ký khóa Soroban được trang bị bộ bàn tính chuẩn và giáo trình riêng."}]',
        DATEADD(MONTH, -6, @NowUtc), @NowUtc),
    (6, 2, 'SRB-L2', N'Soroban Cấp độ 2 - Trung cấp (Anh bạn nhỏ & Anh bạn lớn)', 2, 'ACTIVE', 2800000.00, 24,
        N'["Tuần 1-4: Thành thạo toàn bộ công thức Anh bạn nhỏ mở rộng","Tuần 5-8: Thành thạo công thức Anh bạn lớn (+9 đến +1, -9 đến -1)","Tuần 9-11: Công thức kết hợp qua cầu 5 và 10 đồng thời","Tuần 12: Kiểm tra năng lực thao tác bàn tính 2-3 chữ số"]',
        N'[{"q":"Mỗi ngày bé nên luyện thêm tại nhà bao lâu?","a":"Chỉ cần 10-15 phút mỗi ngày làm bài tập nhịp tính nhẩm trên ứng dụng là đủ duy trì phản xạ."}]',
        DATEADD(MONTH, -6, @NowUtc), @NowUtc),
    (7, 2, 'SRB-L3', N'Soroban Cấp độ 3 - Nâng cao (Nhân chia nhiều chữ số)', 3, 'ACTIVE', 3200000.00, 24,
        N'["Tuần 1-4: Phép nhân 2 chữ số với 1 chữ số và 2 chữ số trên bàn tính","Tuần 5-8: Phép chia số có 3-4 chữ số cho 1-2 chữ số","Tuần 9-11: Phép tính số thập phân cơ bản trên Soroban","Tuần 12: Đánh giá tốc độ và độ chính xác cấp độ 3"]',
        N'[{"q":"Cấp độ 3 có hỗ trợ kiến thức toán trên trường tiểu học không?","a":"Rất hữu ích, giúp trẻ tính toán nhân chia nhanh và kiểm tra lại kết quả tức thì."}]',
        DATEADD(MONTH, -6, @NowUtc), @NowUtc),
    (8, 2, 'SRB-L4', N'Soroban Cấp độ 4 - Chuyên sâu (Ảo tính Anzan siêu tốc)', 4, 'ACTIVE', 3600000.00, 24,
        N'["Tuần 1-4: Hình dung bàn tính ảo trong tâm trí (Anzan) phạm vi 2 chữ số","Tuần 5-8: Flash Anzan chuỗi 8-10 số nhấp nháy tốc độ cao","Tuần 9-11: Ảo tính nhân chia và giải đề thi đấu Soroban quốc tế","Tuần 12: Thi tốt nghiệp và cấp chứng nhận Soroban Master"]',
        N'[{"q":"Ảo tính Anzan là gì?","a":"Là khả năng bé nhìn hoặc nghe chuỗi phép tính và hình dung hạt bàn tính di chuyển trong đầu mà không cần chạm vào bàn tính thật."}]',
        DATEADD(MONTH, -6, @NowUtc), @NowUtc),

    -- Toán Logic (4 cấp độ)
    (9, 3, 'LOG-L1', N'Toán Logic Cấp độ 1 - Khởi động (Quy luật & Hình học)', 1, 'ACTIVE', 2200000.00, 20,
        N'["Tuần 1-3: Nhận diện quy luật dãy số, màu sắc và chuỗi hình ảnh","Tuần 4-6: Phân loại tập hợp, so sánh trọng lượng và suy luận đơn giản","Tuần 7-9: Hình học trực quan: đếm hình, ghép khối và đối xứng","Tuần 10: Dự án mini và đánh giá tư duy cấp độ 1"]',
        N'[{"q":"Toán Logic có giống toán học trên trường không?","a":"Khác với việc học thuộc công thức, Toán Logic dạy trẻ cách đặt câu hỏi, phân tích dữ kiện và tìm quy luật."}]',
        DATEADD(MONTH, -6, @NowUtc), @NowUtc),
    (10, 3, 'LOG-L2', N'Toán Logic Cấp độ 2 - Cơ bản (Sơ đồ Bar Model & Toán đố)', 2, 'ACTIVE', 2600000.00, 24,
        N'["Tuần 1-4: Mô hình hóa bài toán Tổng - Hiệu bằng sơ đồ đoạn thẳng Bar Model","Tuần 5-8: Bài toán Tổng - Tỉ, Hiệu - Tỉ và bài toán tính tuổi","Tuần 9-11: Bài toán suy luận ngược từ cuối và giả thiết tạm (Gà & Thỏ)","Tuần 12: Đánh giá năng lực giải toán có lời văn"]',
        N'[{"q":"Phương pháp Bar Model giúp ích gì cho trẻ?","a":"Giúp trẻ biến những bài toán có lời văn dài và trừu tượng thành hình vẽ đoạn thẳng trực quan cực kỳ dễ hiểu."}]',
        DATEADD(MONTH, -6, @NowUtc), @NowUtc),
    (11, 3, 'LOG-L3', N'Toán Logic Cấp độ 3 - Trung cấp (Tổ hợp & Nguyên lý Dirichlet)', 3, 'ACTIVE', 3000000.00, 24,
        N'["Tuần 1-4: Quy tắc đếm cộng, đếm nhân và sơ đồ cây tổ hợp","Tuần 5-8: Nguyên lý chuồng bồ câu (Dirichlet) và bài toán bốc bi","Tuần 9-11: Bài toán chuyển động đều và chia hết cơ bản","Tuần 12: Giải đề thử thách tư duy Kangaroo / SASMO"]',
        N'[{"q":"Cấp độ 3 phù hợp với học sinh lớp mấy?","a":"Phù hợp nhất với học sinh lớp 3 đến lớp 6 yêu thích khám phá toán tư duy."}]',
        DATEADD(MONTH, -6, @NowUtc), @NowUtc),
    (12, 3, 'LOG-L4', N'Toán Logic Cấp độ 4 - Nâng cao (Phản biện & Luyện thi)', 4, 'ACTIVE', 3400000.00, 24,
        N'["Tuần 1-4: Logic suy diễn mệnh đề Đúng/Sai và bài toán phá án","Tuần 5-8: Phát hiện ngụy biện toán học và tối ưu hóa chiến lược trò chơi","Tuần 9-11: Tổng ôn chuyên đề và luyện đề thi Olympic Toán tư duy","Tuần 12: Đánh giá năng lực toàn diện và định hướng chuyên sâu"]',
        N'[{"q":"Học xong cấp độ 4 bé có thể thi các kỳ thi nào?","a":"Bé đủ nền tảng tự tin tham gia các kỳ thi Toán tư duy quốc tế như Kangaroo (IKMC), SASMO, TIMO."}]',
        DATEADD(MONTH, -6, @NowUtc), @NowUtc);
    SET IDENTITY_INSERT [dbo].[COURSE_LEVEL] OFF;

    -- =========================================================================
    -- 5. BẢNG BADGE & StudentBadge
    -- =========================================================================
    SET IDENTITY_INSERT [dbo].[BADGE] ON;
    INSERT INTO [dbo].[BADGE] (id, name, description, icon_url, condition_type, condition_value) VALUES
    (1, N'Vua Ngón Tay',       N'Hoàn thành bài tập FingerMath với độ chính xác 100%',       'https://cdn-icons-png.flaticon.com/512/2583/2583319.png', 'FINGER_SPEED', 50),
    (2, N'Bàn Tính Thần Tốc',  N'Hoàn thành 50 phép tính Soroban liên tiếp không sai',       'https://cdn-icons-png.flaticon.com/512/2583/2583344.png', 'SOROBAN_STREAK', 50),
    (3, N'Thám Tử Logic',      N'Giải đúng 20 bài toán suy luận Toán Logic',                 'https://cdn-icons-png.flaticon.com/512/2583/2583434.png', 'LOGIC_SOLVE', 20),
    (4, N'Ngôi Sao Kiên Trì',  N'Duy trì chuỗi học tập 7 ngày liên tiếp',                     'https://cdn-icons-png.flaticon.com/512/2583/2583277.png', 'STREAK_DAYS', 7),
    (5, N'Chuyên Cần Vàng',    N'Tham gia đầy đủ 100% buổi học trong tháng',                 'https://cdn-icons-png.flaticon.com/512/2583/2583349.png', 'ATTENDANCE_FULL', 8),
    (6, N'Thợ Săn Điểm Số',    N'Tích lũy đạt mốc 500 điểm tư duy',                           'https://cdn-icons-png.flaticon.com/512/2583/2583386.png', 'TOTAL_POINTS', 500),
    (7, N'Chiến Binh Bất Bại', N'Đạt điểm 10 tuyệt đối trong bài kiểm tra định kỳ',          'https://cdn-icons-png.flaticon.com/512/2583/2583362.png', 'PERFECT_SCORE', 1),
    (8, N'Chinh Phục 50 Sao',  N'Tích lũy 50 ngôi sao thưởng từ các bài tập về nhà',         'https://cdn-icons-png.flaticon.com/512/2583/2583439.png', 'STARS_COLLECTED', 50);
    SET IDENTITY_INSERT [dbo].[BADGE] OFF;

    SET IDENTITY_INSERT [dbo].[StudentBadge] ON;
    INSERT INTO [dbo].[StudentBadge] (id, student_id, badge_id, earned_at) VALUES
    (1, 1, 2, DATEADD(DAY, -10, @NowUtc)),
    (2, 1, 4, DATEADD(DAY, -5, @NowUtc)),
    (3, 2, 1, DATEADD(DAY, -8, @NowUtc)),
    (4, 3, 2, DATEADD(DAY, -6, @NowUtc)),
    (5, 3, 6, DATEADD(DAY, -3, @NowUtc)),
    (6, 5, 3, DATEADD(DAY, -7, @NowUtc)),
    (7, 6, 7, DATEADD(DAY, -4, @NowUtc)),
    (8, 9, 8, DATEADD(DAY, -2, @NowUtc));
    SET IDENTITY_INSERT [dbo].[StudentBadge] OFF;

    -- =========================================================================
    -- 6. BẢNG CLASSES (9 lớp học thuộc đúng 3 khóa FingerMath, Soroban, Toán Logic)
    -- GV chính 0902000001 (Trần Minh Khang, id=1) phụ trách Lớp 1, 2, 3 (đủ cả 3 môn)
    -- Lớp 7, 8, 9 đang UPCOMING để Phụ huynh test đăng ký khóa học mới trên Mobile
    -- =========================================================================
    PRINT N'>>> 4. Đang nạp lớp học và lịch học chuẩn DayOfWeek (0..6)...';
    SET IDENTITY_INSERT [dbo].[CLASSES] ON;
    INSERT INTO [dbo].[CLASSES] (id, course_level_id, teacher_id, name, max_capacity, start_date, end_date, status, created_at, updated_at) VALUES
    (1, 1,  1, N'Lớp FingerMath Nhập Môn FGM-K1',    12, DATEADD(DAY, -35, @Today), DATEADD(DAY, 42, @Today), 'ACTIVE',   DATEADD(DAY, -40, @NowUtc), @NowUtc),
    (2, 5,  1, N'Lớp Soroban Cơ Bản SRB-K1',         12, DATEADD(DAY, -35, @Today), DATEADD(DAY, 56, @Today), 'ACTIVE',   DATEADD(DAY, -40, @NowUtc), @NowUtc),
    (3, 10, 1, N'Lớp Toán Logic Bar Model LOG-K1',   12, DATEADD(DAY, -35, @Today), DATEADD(DAY, 56, @Today), 'ACTIVE',   DATEADD(DAY, -40, @NowUtc), @NowUtc),
    (4, 2,  2, N'Lớp FingerMath Cơ Bản FGM-K2',      15, DATEADD(DAY, -21, @Today), DATEADD(DAY, 50, @Today), 'ACTIVE',   DATEADD(DAY, -22, @NowUtc), @NowUtc),
    (5, 6,  3, N'Lớp Soroban Trung Cấp SRB-K2',      12, DATEADD(DAY, -21, @Today), DATEADD(DAY, 60, @Today), 'ACTIVE',   DATEADD(DAY, -22, @NowUtc), @NowUtc),
    (6, 9,  4, N'Lớp Toán Logic Khởi Động LOG-K2',   12, DATEADD(DAY, -21, @Today), DATEADD(DAY, 55, @Today), 'ACTIVE',   DATEADD(DAY, -22, @NowUtc), @NowUtc),
    (7, 3,  2, N'Lớp FingerMath Trung Cấp FGM-K3',   12, DATEADD(DAY, 7,   @Today), DATEADD(DAY, 90, @Today), 'UPCOMING', DATEADD(DAY, -10, @NowUtc), @NowUtc),
    (8, 8,  3, N'Lớp Soroban Ảo Tính Anzan SRB-K3',  10, DATEADD(DAY, 10,  @Today), DATEADD(DAY, 95, @Today), 'UPCOMING', DATEADD(DAY, -10, @NowUtc), @NowUtc),
    (9, 12, 5, N'Lớp Toán Logic Chuyên Sâu LOG-K3',  10, DATEADD(DAY, 14,  @Today), DATEADD(DAY, 98, @Today), 'UPCOMING', DATEADD(DAY, -10, @NowUtc), @NowUtc);
    SET IDENTITY_INSERT [dbo].[CLASSES] OFF;

    -- day_of_week chuẩn C#: 0=CN, 1=T2, 2=T3, 3=T4, 4=T5, 5=T6, 6=T7
    SET IDENTITY_INSERT [dbo].[CLASS_SCHEDULE] ON;
    INSERT INTO [dbo].[CLASS_SCHEDULE] (id, class_id, day_of_week, start_time, end_time, room, created_at, updated_at) VALUES
    (1,  1, 1, '17:30:00', '19:00:00', N'Phòng P101 (Tầng 1)', DATEADD(DAY, -40, @NowUtc), @NowUtc),
    (2,  1, 3, '17:30:00', '19:00:00', N'Phòng P101 (Tầng 1)', DATEADD(DAY, -40, @NowUtc), @NowUtc),
    (3,  2, 2, '17:30:00', '19:00:00', N'Phòng P102 (Tầng 1)', DATEADD(DAY, -40, @NowUtc), @NowUtc),
    (4,  2, 4, '17:30:00', '19:00:00', N'Phòng P102 (Tầng 1)', DATEADD(DAY, -40, @NowUtc), @NowUtc),
    (5,  3, 6, '08:30:00', '10:00:00', N'Phòng P201 (Tầng 2)', DATEADD(DAY, -40, @NowUtc), @NowUtc),
    (6,  3, 0, '08:30:00', '10:00:00', N'Phòng P201 (Tầng 2)', DATEADD(DAY, -40, @NowUtc), @NowUtc),
    (7,  4, 2, '18:00:00', '19:30:00', N'Phòng P103 (Tầng 1)', DATEADD(DAY, -22, @NowUtc), @NowUtc),
    (8,  4, 4, '18:00:00', '19:30:00', N'Phòng P103 (Tầng 1)', DATEADD(DAY, -22, @NowUtc), @NowUtc),
    (9,  5, 1, '18:00:00', '19:30:00', N'Phòng P202 (Tầng 2)', DATEADD(DAY, -22, @NowUtc), @NowUtc),
    (10, 5, 5, '18:00:00', '19:30:00', N'Phòng P202 (Tầng 2)', DATEADD(DAY, -22, @NowUtc), @NowUtc),
    (11, 6, 3, '14:30:00', '16:00:00', N'Phòng P203 (Tầng 2)', DATEADD(DAY, -22, @NowUtc), @NowUtc),
    (12, 6, 6, '14:30:00', '16:00:00', N'Phòng P203 (Tầng 2)', DATEADD(DAY, -22, @NowUtc), @NowUtc),
    (13, 7, 6, '10:15:00', '11:45:00', N'Phòng P101 (Tầng 1)', DATEADD(DAY, -10, @NowUtc), @NowUtc),
    (14, 7, 0, '10:15:00', '11:45:00', N'Phòng P101 (Tầng 1)', DATEADD(DAY, -10, @NowUtc), @NowUtc),
    (15, 8, 2, '19:15:00', '20:45:00', N'Phòng P202 (Tầng 2)', DATEADD(DAY, -10, @NowUtc), @NowUtc),
    (16, 8, 4, '19:15:00', '20:45:00', N'Phòng P202 (Tầng 2)', DATEADD(DAY, -10, @NowUtc), @NowUtc),
    (17, 9, 6, '15:00:00', '16:30:00', N'Phòng P201 (Tầng 2)', DATEADD(DAY, -10, @NowUtc), @NowUtc),
    (18, 9, 0, '15:00:00', '16:30:00', N'Phòng P201 (Tầng 2)', DATEADD(DAY, -10, @NowUtc), @NowUtc);
    SET IDENTITY_INSERT [dbo].[CLASS_SCHEDULE] OFF;

    -- =========================================================================
    -- 7. BẢNG INVOICE & CLASS_STUDENT (Quan hệ 1-1 chặt chẽ, đúng học phí Level)
    -- Phân bổ qua cả tháng trước (-34..-32 ngày) và tháng hiện tại (-16..-14 ngày)
    -- để biểu đồ Doanh thu & Tăng trưởng học viên trên Admin Dashboard có dữ liệu đa tháng
    -- =========================================================================
    PRINT N'>>> 5. Đang nạp hóa đơn và danh sách ghi danh học sinh...';
    SET IDENTITY_INSERT [dbo].[INVOICE] ON;
    INSERT INTO [dbo].[INVOICE] (id, parent_id, student_id, class_id, txn_ref, amount, status, payment_method, transaction_id, checkout_url, qr_code, created_at, expired_at, paid_at) VALUES
    -- Lớp 1 (FGM-L1 = 1,800,000đ): Học sinh 2, 4, 7, 11, 13
    (1,  1,  2,  1, 'INV-CHUAN-0001', 1800000, 'PAID', 'VNPAY', 'VNP20260001', NULL, NULL, DATEADD(DAY, -34, @NowUtc), NULL, DATEADD(DAY, -34, @NowUtc)),
    (2,  2,  4,  1, 'INV-CHUAN-0002', 1800000, 'PAID', 'VNPAY', 'VNP20260002', NULL, NULL, DATEADD(DAY, -34, @NowUtc), NULL, DATEADD(DAY, -34, @NowUtc)),
    (3,  5,  7,  1, 'INV-CHUAN-0003', 1800000, 'PAID', 'VNPAY', 'VNP20260003', NULL, NULL, DATEADD(DAY, -33, @NowUtc), NULL, DATEADD(DAY, -33, @NowUtc)),
    (4,  8,  11, 1, 'INV-CHUAN-0004', 1800000, 'PAID', 'CASH',  NULL,           NULL, NULL, DATEADD(DAY, -33, @NowUtc), NULL, DATEADD(DAY, -33, @NowUtc)),
    (5,  10, 13, 1, 'INV-CHUAN-0005', 1800000, 'PAID', 'VNPAY', 'VNP20260005', NULL, NULL, DATEADD(DAY, -32, @NowUtc), NULL, DATEADD(DAY, -32, @NowUtc)),
    -- Lớp 2 (SRB-L1 = 2,400,000đ): Học sinh 1, 3, 5, 8, 14
    (6,  1,  1,  2, 'INV-CHUAN-0006', 2400000, 'PAID', 'VNPAY', 'VNP20260006', NULL, NULL, DATEADD(DAY, -34, @NowUtc), NULL, DATEADD(DAY, -34, @NowUtc)),
    (7,  2,  3,  2, 'INV-CHUAN-0007', 2400000, 'PAID', 'VNPAY', 'VNP20260007', NULL, NULL, DATEADD(DAY, -34, @NowUtc), NULL, DATEADD(DAY, -34, @NowUtc)),
    (8,  3,  5,  2, 'INV-CHUAN-0008', 2400000, 'PAID', 'VNPAY', 'VNP20260008', NULL, NULL, DATEADD(DAY, -33, @NowUtc), NULL, DATEADD(DAY, -33, @NowUtc)),
    (9,  6,  8,  2, 'INV-CHUAN-0009', 2400000, 'PAID', 'CASH',  NULL,           NULL, NULL, DATEADD(DAY, -33, @NowUtc), NULL, DATEADD(DAY, -33, @NowUtc)),
    (10, 3,  14, 2, 'INV-CHUAN-0010', 2400000, 'PAID', 'VNPAY', 'VNP20260010', NULL, NULL, DATEADD(DAY, -32, @NowUtc), NULL, DATEADD(DAY, -32, @NowUtc)),
    -- Lớp 3 (LOG-L2 = 2,600,000đ): Học sinh 1, 6, 9, 12, 15
    (11, 1,  1,  3, 'INV-CHUAN-0011', 2600000, 'PAID', 'VNPAY', 'VNP20260011', NULL, NULL, DATEADD(DAY, -34, @NowUtc), NULL, DATEADD(DAY, -34, @NowUtc)),
    (12, 4,  6,  3, 'INV-CHUAN-0012', 2600000, 'PAID', 'VNPAY', 'VNP20260012', NULL, NULL, DATEADD(DAY, -34, @NowUtc), NULL, DATEADD(DAY, -34, @NowUtc)),
    (13, 7,  9,  3, 'INV-CHUAN-0013', 2600000, 'PAID', 'VNPAY', 'VNP20260013', NULL, NULL, DATEADD(DAY, -33, @NowUtc), NULL, DATEADD(DAY, -33, @NowUtc)),
    (14, 9,  12, 3, 'INV-CHUAN-0014', 2600000, 'PAID', 'VNPAY', 'VNP20260014', NULL, NULL, DATEADD(DAY, -33, @NowUtc), NULL, DATEADD(DAY, -33, @NowUtc)),
    (15, 4,  15, 3, 'INV-CHUAN-0015', 2600000, 'PAID', 'VNPAY', 'VNP20260015', NULL, NULL, DATEADD(DAY, -32, @NowUtc), NULL, DATEADD(DAY, -32, @NowUtc)),
    -- Lớp 4 (FGM-L2 = 2,100,000đ): Học sinh 4, 10, 13 (trong tháng hiện tại)
    (16, 2,  4,  4, 'INV-CHUAN-0016', 2100000, 'PAID', 'VNPAY', 'VNP20260016', NULL, NULL, DATEADD(DAY, -16, @NowUtc), NULL, DATEADD(DAY, -16, @NowUtc)),
    (17, 8,  10, 4, 'INV-CHUAN-0017', 2100000, 'PAID', 'VNPAY', 'VNP20260017', NULL, NULL, DATEADD(DAY, -16, @NowUtc), NULL, DATEADD(DAY, -16, @NowUtc)),
    (18, 10, 13, 4, 'INV-CHUAN-0018', 2100000, 'PAID', 'CASH',  NULL,           NULL, NULL, DATEADD(DAY, -15, @NowUtc), NULL, DATEADD(DAY, -15, @NowUtc)),
    -- Lớp 5 (SRB-L2 = 2,800,000đ): Học sinh 3, 6, 9 (trong tháng hiện tại)
    (19, 2,  3,  5, 'INV-CHUAN-0019', 2800000, 'PAID', 'VNPAY', 'VNP20260019', NULL, NULL, DATEADD(DAY, -16, @NowUtc), NULL, DATEADD(DAY, -16, @NowUtc)),
    (20, 4,  6,  5, 'INV-CHUAN-0020', 2800000, 'PAID', 'VNPAY', 'VNP20260020', NULL, NULL, DATEADD(DAY, -15, @NowUtc), NULL, DATEADD(DAY, -15, @NowUtc)),
    (21, 7,  9,  5, 'INV-CHUAN-0021', 2800000, 'PAID', 'VNPAY', 'VNP20260021', NULL, NULL, DATEADD(DAY, -14, @NowUtc), NULL, DATEADD(DAY, -14, @NowUtc)),
    -- Lớp 6 (LOG-L1 = 2,200,000đ): Học sinh 2, 5, 12 (trong tháng hiện tại)
    (22, 1,  2,  6, 'INV-CHUAN-0022', 2200000, 'PAID', 'VNPAY', 'VNP20260022', NULL, NULL, DATEADD(DAY, -16, @NowUtc), NULL, DATEADD(DAY, -16, @NowUtc)),
    (23, 3,  5,  6, 'INV-CHUAN-0023', 2200000, 'PAID', 'VNPAY', 'VNP20260023', NULL, NULL, DATEADD(DAY, -15, @NowUtc), NULL, DATEADD(DAY, -15, @NowUtc)),
    (24, 9,  12, 6, 'INV-CHUAN-0024', 2200000, 'PAID', 'VNPAY', 'VNP20260024', NULL, NULL, DATEADD(DAY, -14, @NowUtc), NULL, DATEADD(DAY, -14, @NowUtc)),
    -- Hóa đơn lịch sử đã hủy (CANCELLED)
    (25, 1,  1,  8, 'INV-CHUAN-0025', 3600000, 'CANCELLED', NULL, NULL, NULL, NULL, DATEADD(DAY, -15, @NowUtc), DATEADD(DAY, -13, @NowUtc), NULL),
    (26, 2,  4,  7, 'INV-CHUAN-0026', 2400000, 'CANCELLED', NULL, NULL, NULL, NULL, DATEADD(DAY, -12, @NowUtc), DATEADD(DAY, -10, @NowUtc), NULL);
    SET IDENTITY_INSERT [dbo].[INVOICE] OFF;

    SET IDENTITY_INSERT [dbo].[CLASS_STUDENT] ON;
    INSERT INTO [dbo].[CLASS_STUDENT] (id, class_id, student_id, invoice_id, joined_at, status) VALUES
    (1,  1, 2,  1,  DATEADD(DAY, -34, @NowUtc), 'ACTIVE'),
    (2,  1, 4,  2,  DATEADD(DAY, -34, @NowUtc), 'ACTIVE'),
    (3,  1, 7,  3,  DATEADD(DAY, -33, @NowUtc), 'ACTIVE'),
    (4,  1, 11, 4,  DATEADD(DAY, -33, @NowUtc), 'ACTIVE'),
    (5,  1, 13, 5,  DATEADD(DAY, -32, @NowUtc), 'ACTIVE'),
    (6,  2, 1,  6,  DATEADD(DAY, -34, @NowUtc), 'ACTIVE'),
    (7,  2, 3,  7,  DATEADD(DAY, -34, @NowUtc), 'ACTIVE'),
    (8,  2, 5,  8,  DATEADD(DAY, -33, @NowUtc), 'ACTIVE'),
    (9,  2, 8,  9,  DATEADD(DAY, -33, @NowUtc), 'ACTIVE'),
    (10, 2, 14, 10, DATEADD(DAY, -32, @NowUtc), 'ACTIVE'),
    (11, 3, 1,  11, DATEADD(DAY, -34, @NowUtc), 'ACTIVE'),
    (12, 3, 6,  12, DATEADD(DAY, -34, @NowUtc), 'ACTIVE'),
    (13, 3, 9,  13, DATEADD(DAY, -33, @NowUtc), 'ACTIVE'),
    (14, 3, 12, 14, DATEADD(DAY, -33, @NowUtc), 'ACTIVE'),
    (15, 3, 15, 15, DATEADD(DAY, -32, @NowUtc), 'ACTIVE'),
    (16, 4, 4,  16, DATEADD(DAY, -16, @NowUtc), 'ACTIVE'),
    (17, 4, 10, 17, DATEADD(DAY, -16, @NowUtc), 'ACTIVE'),
    (18, 4, 13, 18, DATEADD(DAY, -15, @NowUtc), 'ACTIVE'),
    (19, 5, 3,  19, DATEADD(DAY, -16, @NowUtc), 'ACTIVE'),
    (20, 5, 6,  20, DATEADD(DAY, -15, @NowUtc), 'ACTIVE'),
    (21, 5, 9,  21, DATEADD(DAY, -14, @NowUtc), 'ACTIVE'),
    (22, 6, 2,  22, DATEADD(DAY, -16, @NowUtc), 'ACTIVE'),
    (23, 6, 5,  23, DATEADD(DAY, -15, @NowUtc), 'ACTIVE'),
    (24, 6, 12, 24, DATEADD(DAY, -14, @NowUtc), 'ACTIVE');
    SET IDENTITY_INSERT [dbo].[CLASS_STUDENT] OFF;

    -- =========================================================================
    -- 8. BẢNG LESSON (36 buổi học khớp 100% với thứ trong tuần của CLASS_SCHEDULE)
    -- Độc lập @@DATEFIRST (mốc '1900-01-07' là Chủ Nhật = 0)
    -- 3 buổi quá khứ (COMPLETED) theo thứ tự thời gian & 3 buổi tương lai (>= +1 ngày)
    -- =========================================================================
    PRINT N'>>> 6. Đang nạp buổi học, điểm danh và đơn xin nghỉ phép...';
    DECLARE @TodayDow INT = DATEDIFF(DAY, '1900-01-07', @Today) % 7; -- 0=CN..6=T7
    DECLARE @ClassPair TABLE (class_id INT, d1 INT, d2 INT);
    INSERT INTO @ClassPair VALUES (1,1,3),(2,2,4),(3,6,0),(4,2,4),(5,1,5),(6,3,6);

    DECLARE @ClassSlots TABLE (
        class_id INT PRIMARY KEY,
        p1 DATE, p2 DATE, p3 DATE,
        f1 DATE, f2 DATE, f3 DATE
    );
    INSERT INTO @ClassSlots (class_id, p1, p2, p3, f1, f2, f3)
    SELECT
        p.class_id,
        DATEADD(DAY, -(CASE WHEN b1 < b2 THEN b1 ELSE b2 END + 14), @Today), -- Buổi 1: quá khứ (-20..-15 ngày)
        DATEADD(DAY, -(CASE WHEN b1 > b2 THEN b1 ELSE b2 END + 7),  @Today), -- Buổi 2: quá khứ (-14..-9 ngày)
        DATEADD(DAY, -(CASE WHEN b1 < b2 THEN b1 ELSE b2 END),      @Today), -- Buổi 3: quá khứ gần nhất (-6..-1 ngày)
        DATEADD(DAY,  (CASE WHEN f1 < f2 THEN f1 ELSE f2 END),      @Today), -- Buổi 4: sắp tới (>= +1 ngày)
        DATEADD(DAY,  (CASE WHEN f1 > f2 THEN f1 ELSE f2 END),      @Today), -- Buổi 5: sắp tới (+2..+7 ngày)
        DATEADD(DAY,  (CASE WHEN f1 < f2 THEN f1 ELSE f2 END + 7),  @Today)  -- Buổi 6: kiểm tra (+8..+13 ngày)
    FROM @ClassPair p
    CROSS APPLY (
        SELECT
            ((@TodayDow - p.d1 + 6) % 7) + 1 AS b1,
            ((@TodayDow - p.d2 + 6) % 7) + 1 AS b2,
            ((p.d1 - @TodayDow + 6) % 7) + 1 AS f1,
            ((p.d2 - @TodayDow + 6) % 7) + 1 AS f2
    ) o;

    SET IDENTITY_INSERT [dbo].[LESSON] ON;
    ;WITH LessonSeed (id, class_id, slot_no, title, start_min, end_min, status, is_importan) AS
    (
        -- Lớp 1: FingerMath Nhập môn (17:30 - 19:00 -> 1050..1140)
        SELECT 1,  1, 1, N'Buổi 1: Quy ước ngón tay phải 0-9 (Anh béo, Anh gầy)', 1050, 1140, 'COMPLETED', 0 UNION ALL
        SELECT 2,  1, 2, N'Buổi 2: Cộng trừ đơn giản trên bàn tay phải',          1050, 1140, 'COMPLETED', 0 UNION ALL
        SELECT 3,  1, 3, N'Buổi 3: Trò chơi phản xạ gập xòe ngón tay nhanh',     1050, 1140, 'COMPLETED', 0 UNION ALL
        SELECT 4,  1, 4, N'Buổi 4: Luyện tập phép cộng kết hợp nhiều số',        1050, 1140, 'SCHEDULED', 0 UNION ALL
        SELECT 5,  1, 5, N'Buổi 5: Mở rộng bàn tay trái hàng chục (10-50)',       1050, 1140, 'SCHEDULED', 0 UNION ALL
        SELECT 6,  1, 6, N'Buổi 6: Kiểm tra đánh giá giữa kỳ FingerMath',        1050, 1140, 'SCHEDULED', 1 UNION ALL

        -- Lớp 2: Soroban Cơ bản (17:30 - 19:00 -> 1050..1140)
        SELECT 7,  2, 1, N'Buổi 1: Làm quen bàn tính Soroban & hạt định vị',      1050, 1140, 'COMPLETED', 0 UNION ALL
        SELECT 8,  2, 2, N'Buổi 2: Cộng trừ không nhớ trên cột đơn vị',          1050, 1140, 'COMPLETED', 0 UNION ALL
        SELECT 9,  2, 3, N'Buổi 3: Công thức Anh bạn nhỏ cộng (+4, +3)',          1050, 1140, 'COMPLETED', 0 UNION ALL
        SELECT 10, 2, 4, N'Buổi 4: Công thức Anh bạn nhỏ cộng (+2, +1)',          1050, 1140, 'SCHEDULED', 0 UNION ALL
        SELECT 11, 2, 5, N'Buổi 5: Công thức Anh bạn nhỏ trừ (-4, -3, -2, -1)',  1050, 1140, 'SCHEDULED', 0 UNION ALL
        SELECT 12, 2, 6, N'Buổi 6: Thi đấu tốc độ gảy hạt Soroban giữa kỳ',      1050, 1140, 'SCHEDULED', 1 UNION ALL

        -- Lớp 3: Toán Logic Bar Model (08:30 - 10:00 -> 510..600)
        SELECT 13, 3, 1, N'Buổi 1: Nhận diện quy luật dãy số & hình học',        510,  600,  'COMPLETED', 0 UNION ALL
        SELECT 14, 3, 2, N'Buổi 2: Sơ đồ đoạn thẳng Bar Model bài toán Tổng-Hiệu', 510,  600,  'COMPLETED', 0 UNION ALL
        SELECT 15, 3, 3, N'Buổi 3: Bài toán Tổng - Tỉ bằng mô hình khối',        510,  600,  'COMPLETED', 0 UNION ALL
        SELECT 16, 3, 4, N'Buổi 4: Bài toán Hiệu - Tỉ & Giả thiết tạm',          510,  600,  'SCHEDULED', 0 UNION ALL
        SELECT 17, 3, 5, N'Buổi 5: Nguyên lý chuồng bồ câu (Dirichlet)',         510,  600,  'SCHEDULED', 0 UNION ALL
        SELECT 18, 3, 6, N'Buổi 6: Kiểm tra đánh giá tư duy Toán Logic giữa kỳ', 510,  600,  'SCHEDULED', 1 UNION ALL

        -- Lớp 4: FingerMath Cơ bản (18:00 - 19:30 -> 1080..1170)
        SELECT 19, 4, 1, N'Buổi 1: Ghép hai bàn tay biểu diễn số 0-99',         1080, 1170, 'COMPLETED', 0 UNION ALL
        SELECT 20, 4, 2, N'Buổi 2: Cộng trừ không nhớ 2 chữ số trên hai tay',    1080, 1170, 'COMPLETED', 0 UNION ALL
        SELECT 21, 4, 3, N'Buổi 3: Luyện tốc độ cộng trừ hỗn hợp phạm vi 99',    1080, 1170, 'COMPLETED', 0 UNION ALL
        SELECT 22, 4, 4, N'Buổi 4: Phản xạ tính nhẩm không nhìn tay',             1080, 1170, 'SCHEDULED', 0 UNION ALL
        SELECT 23, 4, 5, N'Buổi 5: Ôn tập tổng hợp phép tính hai bàn tay',       1080, 1170, 'SCHEDULED', 0 UNION ALL
        SELECT 24, 4, 6, N'Buổi 6: Kiểm tra định kỳ FingerMath Cấp độ 2',        1080, 1170, 'SCHEDULED', 1 UNION ALL

        -- Lớp 5: Soroban Trung cấp (18:00 - 19:30 -> 1080..1170)
        SELECT 25, 5, 1, N'Buổi 1: Ôn tập Anh bạn nhỏ mở rộng',                  1080, 1170, 'COMPLETED', 0 UNION ALL
        SELECT 26, 5, 2, N'Buổi 2: Công thức Anh bạn lớn cộng (+9, +8, +7)',      1080, 1170, 'COMPLETED', 0 UNION ALL
        SELECT 27, 5, 3, N'Buổi 3: Công thức Anh bạn lớn trừ (-9, -8, -7)',       1080, 1170, 'COMPLETED', 0 UNION ALL
        SELECT 28, 5, 4, N'Buổi 4: Kết hợp cầu 5 và cầu 10 đồng thời',           1080, 1170, 'SCHEDULED', 0 UNION ALL
        SELECT 29, 5, 5, N'Buổi 5: Thực hành gảy hạt 3 chữ số tốc độ cao',       1080, 1170, 'SCHEDULED', 0 UNION ALL
        SELECT 30, 5, 6, N'Buổi 6: Thi đánh giá năng lực Soroban Cấp độ 2',      1080, 1170, 'SCHEDULED', 1 UNION ALL

        -- Lớp 6: Toán Logic Khởi động (14:30 - 16:00 -> 870..960)
        SELECT 31, 6, 1, N'Buổi 1: Quy luật dãy số tăng giảm đều',               870,  960,  'COMPLETED', 0 UNION ALL
        SELECT 32, 6, 2, N'Buổi 2: Hình học trực quan - Đếm tam giác & vuông',   870,  960,  'COMPLETED', 0 UNION ALL
        SELECT 33, 6, 3, N'Buổi 3: Toán cân thăng bằng & Suy luận nhẹ nhàng',    870,  960,  'COMPLETED', 0 UNION ALL
        SELECT 34, 6, 4, N'Buổi 4: Câu đố que diêm & Di chuyển hình khối',       870,  960,  'SCHEDULED', 0 UNION ALL
        SELECT 35, 6, 5, N'Buổi 5: Bảng logic & Suy luận loại trừ',              870,  960,  'SCHEDULED', 0 UNION ALL
        SELECT 36, 6, 6, N'Buổi 6: Thử thách Tư duy Logic cuối chặng 1',         870,  960,  'SCHEDULED', 1
    )
    INSERT INTO [dbo].[LESSON] (id, class_id, title, lesson_date, start_time, end_time, status, is_importan)
    SELECT
        l.id,
        l.class_id,
        l.title,
        dt.lesson_date,
        DATEADD(MINUTE, l.start_min, CAST(dt.lesson_date AS DATETIME)),
        DATEADD(MINUTE, l.end_min,   CAST(dt.lesson_date AS DATETIME)),
        l.status,
        l.is_importan
    FROM LessonSeed AS l
    INNER JOIN @ClassSlots AS cs ON cs.class_id = l.class_id
    CROSS APPLY (
        SELECT CASE l.slot_no
            WHEN 1 THEN cs.p1
            WHEN 2 THEN cs.p2
            WHEN 3 THEN cs.p3
            WHEN 4 THEN cs.f1
            WHEN 5 THEN cs.f2
            ELSE cs.f3
        END AS lesson_date
    ) AS dt;
    SET IDENTITY_INSERT [dbo].[LESSON] OFF;

    -- Điểm danh đầy đủ cho các buổi COMPLETED (bao gồm PRESENT, LATE, EXCUSED, ABSENT)
    SET IDENTITY_INSERT [dbo].[ATTENDANCE] ON;
    INSERT INTO [dbo].[ATTENDANCE] (id, lesson_id, student_id, status, teacher_notes) VALUES
    -- Lớp 1 (buổi 1, 2, 3) - Học sinh 2, 4, 7, 11, 13
    (1,  1, 2,  'PRESENT', N'Bé Bảo Ngọc nhận diện nhanh quy ước ngón tay 0-9.'),
    (2,  1, 4,  'PRESENT', N'Thảo My thao tác tay phải rất dứt khoát.'),
    (3,  1, 7,  'PRESENT', N'Quỳnh Anh tập trung và hăng hái giơ tay.'),
    (4,  1, 11, 'LATE',    N'Quang Dũng đến muộn 10 phút do kẹt xe, sau đó theo kịp bài.'),
    (5,  1, 13, 'PRESENT', N'Bảo Trâm làm đúng hết các phép tính khởi động.'),
    (6,  2, 2,  'PRESENT', N'Thực hiện cộng trừ trên tay phải rất tốt.'),
    (7,  2, 4,  'EXCUSED', N'Nghỉ có phép (gia đình báo trước, đã duyệt đơn).'),
    (8,  2, 7,  'PRESENT', N'Tốc độ phản xạ tiến bộ rõ rệt.'),
    (9,  2, 11, 'PRESENT', N'Đến đúng giờ, làm tốt bài tập trên lớp.'),
    (10, 2, 13, 'PRESENT', N'Nắm chắc quy ước hạt 5 (ngón cái).'),
    (11, 3, 2,  'PRESENT', N'Bé phản xạ rất nhanh trong trò chơi tính nhẩm.'),
    (12, 3, 4,  'PRESENT', N'Đã bắt nhịp đầy đủ kiến thức buổi trước.'),
    (13, 3, 7,  'PRESENT', N'Hoàn thành xuất sắc 10/10 câu khởi động.'),
    (14, 3, 11, 'PRESENT', N'Tập trung tốt hơn rất nhiều.'),
    (15, 3, 13, 'PRESENT', N'Tự tin đọc đáp số trước lớp.'),
    -- Lớp 2 (buổi 7, 8, 9) - Học sinh 1, 3, 5, 8, 14
    (16, 7, 1,  'PRESENT', N'Minh Khôi cầm bút và gảy hạt đúng tư thế chuẩn Nhật Bản.'),
    (17, 7, 3,  'PRESENT', N'Hoàng Nam thao tác rất nhanh và chính xác.'),
    (18, 7, 5,  'PRESENT', N'Gia Hưng tập trung tốt suốt cả buổi học.'),
    (19, 7, 8,  'PRESENT', N'Tuấn Kiệt làm quen bàn tính nhanh.'),
    (20, 7, 14, 'LATE',    N'Minh Anh đến trễ 5 phút.'),
    (21, 8, 1,  'PRESENT', N'Thuần thục cộng trừ cột đơn vị không nhớ.'),
    (22, 8, 3,  'PRESENT', N'Đạt tốc độ cao nhất nhóm.'),
    (23, 8, 5,  'PRESENT', N'Làm đúng 100% phiếu thực hành tại lớp.'),
    (24, 8, 8,  'ABSENT',  N'Vắng không phép (đơn xin nghỉ gửi sát giờ học bị từ chối).'),
    (25, 8, 14, 'PRESENT', N'Tiến bộ rõ rệt ở cột hàng chục.'),
    (26, 9, 1,  'PRESENT', N'Hiểu và áp dụng tốt công thức Anh bạn nhỏ +4, +3.'),
    (27, 9, 3,  'PRESENT', N'Ảo tính tốt không cần nhìn bàn tính.'),
    (28, 9, 5,  'EXCUSED', N'Nghỉ có phép tham gia cuộc thi ở trường.'),
    (29, 9, 8,  'PRESENT', N'Nắm vững quy tắc qua hạt 5.'),
    (30, 9, 14, 'PRESENT', N'Hoàn thành bài tập trên lớp đúng hạn.'),
    -- Lớp 3 (buổi 13, 14, 15) - Học sinh 1, 6, 9, 12, 15
    (31, 13, 1,  'PRESENT', N'Minh Khôi tìm được quy luật dãy số rất nhanh.'),
    (32, 13, 6,  'PRESENT', N'Hải Đăng lập luận logic sắc bén.'),
    (33, 13, 9,  'PRESENT', N'Minh Trí rất tích cực phát biểu xây dựng bài.'),
    (34, 13, 12, 'PRESENT', N'Thảo Nguyên trình bày lời giải gọn gàng.'),
    (35, 13, 15, 'PRESENT', N'Gia Bảo hoàn thành tốt bài đếm hình trực quan.'),
    (36, 14, 1,  'PRESENT', N'Vẽ sơ đồ đoạn thẳng Bar Model chính xác.'),
    (37, 14, 6,  'PRESENT', N'Giải nhanh bài toán Tổng - Hiệu có lời văn.'),
    (38, 14, 9,  'PRESENT', N'Nêu được 2 cách giải khác nhau cho cùng 1 bài.'),
    (39, 14, 12, 'PRESENT', N'Hiểu rõ bản chất chia phần bằng nhau.'),
    (40, 14, 15, 'PRESENT', N'Rất chăm chỉ và hợp tác nhóm tốt.'),
    (41, 15, 1,  'PRESENT', N'Làm tốt chuyên đề Tổng - Tỉ.'),
    (42, 15, 6,  'PRESENT', N'Hoàn thành 100% bài luyện tập nâng cao.'),
    (43, 15, 9,  'PRESENT', N'Đạt điểm tối đa phần thi ngắn cuối giờ.'),
    (44, 15, 12, 'LATE',    N'Đến muộn 10 phút do trời mưa.'),
    (45, 15, 15, 'PRESENT', N'Giải đúng bài toán suy luận thực tế.'),
    -- Lớp 4, 5, 6 (mỗi lớp 1 buổi tiêu biểu có điểm danh để tính lương đầy đủ cho GV 2, 3, 4)
    (46, 19, 4,  'PRESENT', N'Thảo My biểu diễn thành thạo hai bàn tay 0-99.'),
    (47, 19, 10, 'PRESENT', N'Phương Linh thao tác rất đều tay.'),
    (48, 25, 3,  'PRESENT', N'Hoàng Nam làm chủ tốt công thức Anh bạn nhỏ mở rộng.'),
    (49, 25, 6,  'PRESENT', N'Hải Đăng phản xạ rất nhanh.'),
    (50, 31, 2,  'PRESENT', N'Bảo Ngọc nhận diện quy luật dãy số chính xác.'),
    (51, 31, 5,  'PRESENT', N'Gia Hưng rất tập trung.');
    SET IDENTITY_INSERT [dbo].[ATTENDANCE] OFF;

    -- Đơn xin nghỉ phép (2 PENDING ở các buổi SCHEDULED của Teacher123 + 1 APPROVED + 1 REJECTED)
    SET IDENTITY_INSERT [dbo].[LEAVE_REQUEST] ON;
    INSERT INTO [dbo].[LEAVE_REQUEST] (id, student_id, lesson_id, reason, status, created_at) VALUES
    (1, 2, 4,  N'Bé Bảo Ngọc bị sốt nhẹ, gia đình xin phép cho bé nghỉ 1 buổi để theo dõi sức khỏe.', 'PENDING',  DATEADD(HOUR, -6, @NowUtc)),
    (2, 1, 10, N'Gia đình có lịch về quê thăm ông bà vào cuối tuần này, xin phép cho bé nghỉ buổi 4.',  'PENDING',  DATEADD(HOUR, -4, @NowUtc)),
    (3, 4, 2,  N'Bé có lịch tiêm chủng định kỳ trùng giờ học.',                                       'APPROVED', DATEADD(DAY, -12, @NowUtc)),
    (4, 8, 8,  N'Gia đình gửi đơn sát giờ học khi chưa kịp sắp xếp.',                                'REJECTED', DATEADD(DAY, -10, @NowUtc));
    SET IDENTITY_INSERT [dbo].[LEAVE_REQUEST] OFF;

    -- =========================================================================
    -- 9. BẢNG QUESTION_BANK & QUESTION (6 ngân hàng, 24 câu hỏi chuẩn format)
    -- Chỉ dùng 4 loại app hỗ trợ: MULTIPLE_CHOICE, TRUE_FALSE, FILL_IN, TIMED_SEQUENCE
    -- =========================================================================
    PRINT N'>>> 7. Đang nạp ngân hàng câu hỏi và bài tập cho 3 khóa học...';
    SET IDENTITY_INSERT [dbo].[QUESTION_BANK] ON;
    INSERT INTO [dbo].[QUESTION_BANK] (id, course_id, name, description) VALUES
    (1, 1, N'Ngân hàng FingerMath - Cơ bản (0-99)',            N'Câu hỏi quy ước bàn tay phải/trái và cộng trừ không nhớ phạm vi 99'),
    (2, 1, N'Ngân hàng FingerMath - Phản xạ & Anh bạn nhỏ',    N'Câu hỏi công thức Anh bạn nhỏ và tính nhẩm đếm nhịp ngón tay'),
    (3, 2, N'Ngân hàng Soroban - Thao tác hạt & Anh bạn nhỏ',  N'Câu hỏi cấu tạo bàn tính Soroban, công thức hạt 5 và cộng trừ'),
    (4, 2, N'Ngân hàng Soroban - Anh bạn lớn & Ảo tính Anzan', N'Câu hỏi qua cầu 10, nhân chia và chuỗi tính nhẩm nhanh Flash Anzan'),
    (5, 3, N'Ngân hàng Toán Logic - Quy luật & Hình học',      N'Câu hỏi dãy số quy luật, đếm hình trực quan và cân thăng bằng'),
    (6, 3, N'Ngân hàng Toán Logic - Bar Model & Suy luận',     N'Câu hỏi sơ đồ đoạn thẳng, nguyên lý Dirichlet và toán suy luận');
    SET IDENTITY_INSERT [dbo].[QUESTION_BANK] OFF;

    SET IDENTITY_INSERT [dbo].[QUESTION] ON;
    INSERT INTO [dbo].[QUESTION] (id, bank_id, type, content, image_url, difficulty, answer) VALUES
    -- FingerMath (Bank 1 & 2)
    (1,  1, 'MULTIPLE_CHOICE',
        N'Trong phương pháp FingerMath, ngón CÁI của bàn tay PHẢI biểu diễn giá trị bao nhiêu?
A. 1
B. 5
C. 10
D. 50', NULL, 'EASY',
        N'B. 5
- Lời giải: Trên bàn tay phải (hàng đơn vị), ngón cái là "Anh béo" có giá trị bằng 5, bốn ngón còn lại mỗi ngón giá trị 1.'),

    (2,  1, 'TRUE_FALSE',
        N'Khẳng định: Khi giơ đồng thời ngón cái và 2 ngón dài (trỏ, giữa) trên bàn tay PHẢI, ta đang biểu diễn số 7.', NULL, 'EASY',
        N'Đúng
- Lời giải: Ngón cái (5) + 2 ngón dài (2) = 7.'),

    (3,  1, 'FILL_IN',
        N'Số 65 trên hai bàn tay FingerMath gồm tay trái biểu diễn 60 và tay phải biểu diễn bao nhiêu đơn vị?', NULL, 'EASY',
        N'5
- Hướng dẫn giải: Tay phải là hàng đơn vị, để biểu diễn 5 ta xòe ngón cái bàn tay phải.'),

    (4,  1, 'TIMED_SEQUENCE',
        N'Tính nhẩm theo nhịp: 2, +2, +5, -3', NULL, 'EASY',
        N'6
- Hướng dẫn giải: 2 + 2 = 4; 4 + 5 = 9; 9 - 3 = 6.'),

    (5,  2, 'MULTIPLE_CHOICE',
        N'Khi bàn tay phải đang có 4, muốn cộng thêm 2 theo công thức Anh bạn nhỏ thì thao tác đúng là gì?
A. Bung 5 và gập 3
B. Bung 5 và gập 2
C. Bung 10 và gập 8
D. Gập 5 và bung 3', NULL, 'MEDIUM',
        N'A. Bung 5 và gập 3
- Lời giải: Công thức Anh bạn nhỏ cộng 2: +2 = +5 - 3 (bung ngón cái, gập 3 ngón dài).'),

    (6,  2, 'FILL_IN',
        N'Thực hiện phép tính bằng FingerMath hai bàn tay: 42 + 25 - 11 = ?', NULL, 'MEDIUM',
        N'56
- Hướng dẫn giải: 42 + 25 = 67; 67 - 11 = 56.'),

    (7,  2, 'TRUE_FALSE',
        N'Khẳng định: Giá trị lớn nhất có thể biểu diễn bằng hai bàn tay theo chuẩn FingerMath là 99.', NULL, 'EASY',
        N'Đúng
- Lời giải: Tay trái biểu diễn tối đa 90 (9 chục), tay phải biểu diễn tối đa 9 (9 đơn vị), tổng là 99.'),

    (8,  2, 'TIMED_SEQUENCE',
        N'Tính nhẩm theo nhịp: 15, +20, -5, +12', NULL, 'MEDIUM',
        N'42
- Hướng dẫn giải: 15 + 20 = 35; 35 - 5 = 30; 30 + 12 = 42.'),

    -- Soroban (Bank 3 & 4)
    (9,  3, 'MULTIPLE_CHOICE',
        N'Trên bàn tính Soroban tiêu chuẩn, mỗi cột số có bao nhiêu hạt ở phía TRÊN thanh ngang?
A. 1 hạt (giá trị 5)
B. 2 hạt (giá trị 10)
C. 4 hạt (giá trị 1)
D. 5 hạt (giá trị 1)', NULL, 'EASY',
        N'A. 1 hạt (giá trị 5)
- Lời giải: Mỗi cột Soroban gồm 1 hạt trên (hạt trời, giá trị 5) và 4 hạt dưới (hạt đất, mỗi hạt giá trị 1).'),

    (10, 3, 'TRUE_FALSE',
        N'Khẳng định: Trong phép cộng không nhớ trên Soroban, ngón cái dùng để gảy các hạt dưới LÊN chạm thanh ngang.', NULL, 'EASY',
        N'Đúng
- Lời giải: Quy chuẩn cầm bút và gảy hạt Soroban: ngón cái đẩy hạt dưới lên, ngón trỏ gạt hạt dưới xuống và điều khiển hạt trên.'),

    (11, 3, 'FILL_IN',
        N'Áp dụng công thức Anh bạn nhỏ trên Soroban: Khi cột đơn vị đang là 3, để cộng thêm 4 ta gảy thêm hạt 5 và gạt bớt đi mấy hạt dưới?', NULL, 'MEDIUM',
        N'1
- Hướng dẫn giải: Vì +4 = +5 - 1 nên ta gảy hạt 5 xuống và gạt bớt 1 hạt dưới xuống.'),

    (12, 3, 'TIMED_SEQUENCE',
        N'Tính nhẩm theo nhịp: 12, +31, -22, +15', NULL, 'MEDIUM',
        N'36
- Hướng dẫn giải: 12 + 31 = 43; 43 - 22 = 21; 21 + 15 = 36.'),

    (13, 4, 'MULTIPLE_CHOICE',
        N'Theo công thức Anh bạn lớn của Soroban, để thực hiện phép tính +8 khi cột hiện tại không đủ hạt, ta thao tác thế nào?
A. Thêm 10 ở cột kế bên trái, bớt 2 ở cột hiện tại
B. Thêm 10 ở cột kế bên trái, bớt 8 ở cột hiện tại
C. Thêm 5 và bớt 3 ở cùng cột
D. Thêm 10 ở cột bên phải, bớt 2', NULL, 'MEDIUM',
        N'A. Thêm 10 ở cột kế bên trái, bớt 2 ở cột hiện tại
- Lời giải: Bạn lớn của 8 là 2 (vì 8 + 2 = 10), do đó +8 = +10 - 2.'),

    (14, 4, 'FILL_IN',
        N'Thực hiện ảo tính Anzan: 28 + 37 - 19 = ?', NULL, 'HARD',
        N'46
- Hướng dẫn giải: 28 + 37 = 65; 65 - 19 = 46.'),

    (15, 4, 'TRUE_FALSE',
        N'Khẳng định: Công thức Anh bạn lớn trừ -6 là bớt 10 ở cột hàng chục và thêm 4 ở cột hàng đơn vị.', NULL, 'MEDIUM',
        N'Đúng
- Lời giải: -6 = -10 + 4.'),

    (16, 4, 'TIMED_SEQUENCE',
        N'Tính nhẩm theo nhịp: 25, +18, -13, +27, -11', NULL, 'HARD',
        N'46
- Hướng dẫn giải: 25 + 18 = 43; 43 - 13 = 30; 30 + 27 = 57; 57 - 11 = 46.'),

    -- Toán Logic (Bank 5 & 6)
    (17, 5, 'MULTIPLE_CHOICE',
        N'Tìm số thích hợp điền vào dấu hỏi chấm theo quy luật dãy số: 2, 5, 11, 23, 47, ?
A. 71
B. 94
C. 95
D. 96', NULL, 'MEDIUM',
        N'C. 95
- Lời giải: Quy luật là số sau = số trước x 2 + 1. Vậy số cần tìm là 47 x 2 + 1 = 95.'),

    (18, 5, 'TRUE_FALSE',
        N'Khẳng định: Một hình vuông được chia thành 4 hình vuông nhỏ bằng nhau bằng 2 đường cắt thẳng đi qua trung điểm các cạnh đối diện. Khi đó tổng số hình vuông đếm được trong hình là 5.', NULL, 'EASY',
        N'Đúng
- Lời giải: Gồm 4 hình vuông nhỏ và 1 hình vuông lớn bao ngoài, tổng cộng 5 hình vuông.'),

    (19, 5, 'FILL_IN',
        N'Một cái cân thăng bằng có 1 quả dưa hấu bên đĩa trái. Bên đĩa phải có 2 quả cân 1kg và 1 quả cân 500g thì cân thăng bằng. Hỏi quả dưa hấu nặng bao nhiêu gam?', NULL, 'EASY',
        N'2500
- Hướng dẫn giải: 2 x 1000g + 500g = 2500 gam.'),

    (20, 5, 'TIMED_SEQUENCE',
        N'Tính nhẩm theo nhịp: 10, +15, -5, +30, -20', NULL, 'EASY',
        N'30
- Hướng dẫn giải: 10 + 15 = 25; 25 - 5 = 20; 20 + 30 = 50; 50 - 20 = 30.'),

    (21, 6, 'MULTIPLE_CHOICE',
        N'Trong hộp kín có 6 viên bi đỏ và 6 viên bi xanh. Không nhìn vào hộp, phải lấy ra ít nhất bao nhiêu viên bi để CHẮC CHẮN có 2 viên bi cùng màu?
A. 2 viên
B. 3 viên
C. 6 viên
D. 7 viên', NULL, 'MEDIUM',
        N'B. 3 viên
- Lời giải: Theo nguyên lý Dirichlet, có 2 màu nên trường hợp xấu nhất lấy 2 viên khác màu nhau; viên thứ 3 chắc chắn trùng màu với một trong hai viên đầu.'),

    (22, 6, 'FILL_IN',
        N'Áp dụng sơ đồ Bar Model: Tổng số kẹo của An và Bình là 36 viên. Số kẹo của An gấp 2 lần số kẹo của Bình. Hỏi An có bao nhiêu viên kẹo?', NULL, 'MEDIUM',
        N'24
- Hướng dẫn giải: Tổng số phần bằng nhau là 2 + 1 = 3 phần. Giá trị 1 phần là 36 : 3 = 12. An có 12 x 2 = 24 viên kẹo.'),

    (23, 6, 'TRUE_FALSE',
        N'Khẳng định: Nếu hôm nay là Thứ Tư, thì 15 ngày sau sẽ là Thứ Năm.', NULL, 'MEDIUM',
        N'Đúng
- Lời giải: 15 chia 7 dư 1. Thứ Tư cộng thêm 1 ngày là Thứ Năm.'),

    (24, 6, 'FILL_IN',
        N'Một ao sen cứ sau mỗi ngày số hoa nở lại tăng gấp đôi. Đến ngày thứ 20 thì hoa phủ kín mặt ao. Hỏi đến ngày thứ mấy hoa phủ kín một nửa mặt ao?', NULL, 'HARD',
        N'19
- Hướng dẫn giải: Do mỗi ngày tăng gấp đôi nên ngày trước đó bằng đúng một nửa ngày kế tiếp. Ngày 20 phủ kín 100% thì ngày 19 phủ kín 50%.');
    SET IDENTITY_INSERT [dbo].[QUESTION] OFF;

    -- =========================================================================
    -- 10. BẢNG ASSIGNMENT, QUESTION_ASSIGNMENT & STUDENT_ASSIGNMENT
    -- Bài 1, 2, 3: CLOSED (đã có bài nộp GRADED & SUBMITTED để GV chấm)
    -- Bài 4, 5, 6: OPEN   (đang mở hạn +7 ngày, status ASSIGNED để học sinh làm trên Mobile!)
    -- =========================================================================
    SET IDENTITY_INSERT [dbo].[ASSIGNMENT] ON;
    INSERT INTO [dbo].[ASSIGNMENT] (id, lesson_id, stage_id, title, start_time, deadline, time_limit_minutes, max_attempt, status) VALUES
    (1, 2,  'STAGE-FGM-01', N'BTVN FingerMath: Phép tính bàn tay phải 0-9',      DATEADD(DAY, -9, @NowUtc), DATEADD(DAY, -2, @NowUtc), 20, 2, 'CLOSED'),
    (2, 8,  'STAGE-SRB-01', N'BTVN Soroban: Cấu tạo bàn tính & Cộng trừ cơ bản', DATEADD(DAY, -9, @NowUtc), DATEADD(DAY, -2, @NowUtc), 25, 2, 'CLOSED'),
    (3, 14, 'STAGE-LOG-01', N'BTVN Toán Logic: Quy luật dãy số & Bar Model',     DATEADD(DAY, -9, @NowUtc), DATEADD(DAY, -2, @NowUtc), 30, 1, 'CLOSED'),
    (4, 3,  'STAGE-FGM-02', N'Thực hành FingerMath: Anh bạn nhỏ & Đếm nhịp',     DATEADD(DAY, -1, @NowUtc), DATEADD(DAY, 7,  @NowUtc), 20, 2, 'OPEN'),
    (5, 9,  'STAGE-SRB-02', N'Thực hành Soroban: Công thức qua hạt 5 & Ảo tính', DATEADD(DAY, -1, @NowUtc), DATEADD(DAY, 7,  @NowUtc), 25, 2, 'OPEN'),
    (6, 15, 'STAGE-LOG-02', N'Thử thách Toán Logic: Suy luận & Bar Model',       DATEADD(DAY, -1, @NowUtc), DATEADD(DAY, 7,  @NowUtc), 30, 1, 'OPEN');
    SET IDENTITY_INSERT [dbo].[ASSIGNMENT] OFF;

    SET IDENTITY_INSERT [dbo].[QUESTION_ASSIGNMENT] ON;
    INSERT INTO [dbo].[QUESTION_ASSIGNMENT] (id, assignment_id, question_id, order_index, point_value) VALUES
    -- Bài 1 (FingerMath CLOSED): Q1, Q2, Q3, Q4 (tổng 10 điểm)
    (1,  1, 1,  1, 2.5),
    (2,  1, 2,  2, 2.5),
    (3,  1, 3,  3, 2.5),
    (4,  1, 4,  4, 2.5),
    -- Bài 2 (Soroban CLOSED): Q9, Q10, Q11, Q12
    (5,  2, 9,  1, 2.5),
    (6,  2, 10, 2, 2.5),
    (7,  2, 11, 3, 2.5),
    (8,  2, 12, 4, 2.5),
    -- Bài 3 (Toán Logic CLOSED): Q17, Q18, Q19, Q20
    (9,  3, 17, 1, 2.5),
    (10, 3, 18, 2, 2.5),
    (11, 3, 19, 3, 2.5),
    (12, 3, 20, 4, 2.5),
    -- Bài 4 (FingerMath OPEN): Q5, Q6, Q7, Q8
    (13, 4, 5,  1, 2.5),
    (14, 4, 6,  2, 2.5),
    (15, 4, 7,  3, 2.5),
    (16, 4, 8,  4, 2.5),
    -- Bài 5 (Soroban OPEN): Q13, Q14, Q15, Q16
    (17, 5, 13, 1, 2.5),
    (18, 5, 14, 2, 2.5),
    (19, 5, 15, 3, 2.5),
    (20, 5, 16, 4, 2.5),
    -- Bài 6 (Toán Logic OPEN): Q21, Q22, Q23, Q24
    (21, 6, 21, 1, 2.5),
    (22, 6, 22, 2, 2.5),
    (23, 6, 23, 3, 2.5),
    (24, 6, 24, 4, 2.5);
    SET IDENTITY_INSERT [dbo].[QUESTION_ASSIGNMENT] OFF;

    SET IDENTITY_INSERT [dbo].[STUDENT_ASSIGNMENT] ON;
    INSERT INTO [dbo].[STUDENT_ASSIGNMENT] (id, assignment_id, student_id, score, status, teacher_feedback, completed_at) VALUES
    -- Bài 1 (Lớp 1: HS 2, 4, 7, 11, 13)
    (1,  1, 2,  10.0, 'GRADED',    N'Bảo Ngọc làm bài xuất sắc, thao tác ngón tay rất chuẩn!', DATEADD(DAY, -7, @NowUtc)),
    (2,  1, 4,  7.5,  'GRADED',    N'Thảo My làm tốt, cần chú ý thêm câu tính nhẩm theo nhịp.', DATEADD(DAY, -7, @NowUtc)),
    (3,  1, 7,  NULL, 'SUBMITTED', NULL, DATEADD(DAY, -6, @NowUtc)),
    (4,  1, 11, 7.5,  'GRADED',    N'Quang Dũng cố gắng phát huy nhé.', DATEADD(DAY, -6, @NowUtc)),
    (5,  1, 13, NULL, 'SUBMITTED', NULL, DATEADD(DAY, -6, @NowUtc)),
    -- Bài 2 (Lớp 2: HS 1, 3, 5, 8, 14)
    (6,  2, 1,  10.0, 'GRADED',    N'Minh Khôi nắm chắc kiến thức bàn tính Soroban!', DATEADD(DAY, -6, @NowUtc)),
    (7,  2, 3,  10.0, 'GRADED',    N'Hoàng Nam tính nhẩm cực nhanh và chính xác.', DATEADD(DAY, -6, @NowUtc)),
    (8,  2, 5,  NULL, 'SUBMITTED', NULL, DATEADD(DAY, -5, @NowUtc)),
    (9,  2, 8,  7.5,  'GRADED',    N'Tuấn Kiệt cần rèn thêm công thức Anh bạn nhỏ.', DATEADD(DAY, -5, @NowUtc)),
    (10, 2, 14, NULL, 'SUBMITTED', NULL, DATEADD(DAY, -5, @NowUtc)),
    -- Bài 3 (Lớp 3: HS 1, 6, 9, 12, 15)
    (11, 3, 1,  7.5,  'GRADED',    N'Minh Khôi suy luận tốt phần quy luật dãy số.', DATEADD(DAY, -5, @NowUtc)),
    (12, 3, 6,  10.0, 'GRADED',    N'Hải Đăng giải quyết vấn đề rất khoa học.', DATEADD(DAY, -5, @NowUtc)),
    (13, 3, 9,  NULL, 'SUBMITTED', NULL, DATEADD(DAY, -4, @NowUtc)),
    (14, 3, 12, 7.5,  'GRADED',    N'Thảo Nguyên làm cẩn thận, trình bày tốt.', DATEADD(DAY, -4, @NowUtc)),
    (15, 3, 15, NULL, 'SUBMITTED', NULL, DATEADD(DAY, -4, @NowUtc)),
    -- Bài 4 ĐANG MỞ (Lớp 1: HS 2, 4, 7, 11, 13 -> ASSIGNED để học sinh làm trên App!)
    (16, 4, 2,  NULL, 'ASSIGNED',  NULL, NULL),
    (17, 4, 4,  NULL, 'ASSIGNED',  NULL, NULL),
    (18, 4, 7,  NULL, 'ASSIGNED',  NULL, NULL),
    (19, 4, 11, NULL, 'ASSIGNED',  NULL, NULL),
    (20, 4, 13, NULL, 'ASSIGNED',  NULL, NULL),
    -- Bài 5 ĐANG MỞ (Lớp 2: HS 1, 3, 5, 8, 14 -> ASSIGNED)
    (21, 5, 1,  NULL, 'ASSIGNED',  NULL, NULL),
    (22, 5, 3,  NULL, 'ASSIGNED',  NULL, NULL),
    (23, 5, 5,  NULL, 'ASSIGNED',  NULL, NULL),
    (24, 5, 8,  NULL, 'ASSIGNED',  NULL, NULL),
    (25, 5, 14, NULL, 'ASSIGNED',  NULL, NULL),
    -- Bài 6 ĐANG MỞ (Lớp 3: HS 1, 6, 9, 12, 15 -> ASSIGNED)
    (26, 6, 1,  NULL, 'ASSIGNED',  NULL, NULL),
    (27, 6, 6,  NULL, 'ASSIGNED',  NULL, NULL),
    (28, 6, 9,  NULL, 'ASSIGNED',  NULL, NULL),
    (29, 6, 12, NULL, 'ASSIGNED',  NULL, NULL),
    (30, 6, 15, NULL, 'ASSIGNED',  NULL, NULL);
    SET IDENTITY_INSERT [dbo].[STUDENT_ASSIGNMENT] OFF;

    -- =========================================================================
    -- 11. BẢNG CONVERSATION & MESSAGE (Chat giữa Phụ huynh - Giáo viên & AI)
    -- =========================================================================
    PRINT N'>>> 8. Đang nạp lịch sử hội thoại chat và thông báo...';
    SET IDENTITY_INSERT [dbo].[CONVERSATION] ON;
    INSERT INTO [dbo].[CONVERSATION] (id, parent_id, teacher_id, chat_type, last_message, last_message_at, created_at) VALUES
    (1, 1, 1,    'HUMAN', N'Dạ cảm ơn thầy Khang nhiều ạ, tối nay em sẽ cho hai bé làm bài tập trên app.', DATEADD(HOUR, -3, @NowUtc), DATEADD(DAY, -15, @NowUtc)),
    (2, 2, 1,    'HUMAN', N'Chào phụ huynh, tuần này bé Hoàng Nam ảo tính Soroban rất nhanh và chính xác.', DATEADD(HOUR, -5, @NowUtc), DATEADD(DAY, -12, @NowUtc)),
    (3, 1, 4,    'HUMAN', N'Cô Thảo ơi cho em hỏi lịch kiểm tra giữa kỳ Toán Logic của Bảo Ngọc ạ.', DATEADD(HOUR, -8, @NowUtc), DATEADD(DAY, -10, @NowUtc)),
    (4, 1, NULL, 'AI',    N'Chào phụ huynh! Tôi có thể hỗ trợ giải đáp về FingerMath, Soroban và Toán Logic.', DATEADD(HOUR, -2, @NowUtc), DATEADD(DAY, -10, @NowUtc));
    SET IDENTITY_INSERT [dbo].[CONVERSATION] OFF;

    SET IDENTITY_INSERT [dbo].[MESSAGE] ON;
    INSERT INTO [dbo].[MESSAGE] (id, conversation_id, sender_type, sender_id, message_type, content, attachment_url, is_read, created_at) VALUES
    (1, 1, 'PARENT',  1,    'TEXT', N'Em chào thầy Khang, tuần này bé Minh Khôi học công thức Anh bạn nhỏ Soroban có ổn không ạ?', NULL, 1, DATEADD(HOUR, -6, @NowUtc)),
    (2, 1, 'TEACHER', 1,    'TEXT', N'Chào anh Huy, bé Minh Khôi nắm bài rất nhanh và thao tác hạt 5 chuẩn lắm ạ. Thầy vừa mở bài tập mới cho lớp rồi đấy ạ.', NULL, 1, DATEADD(HOUR, -4, @NowUtc)),
    (3, 1, 'PARENT',  1,    'TEXT', N'Dạ cảm ơn thầy Khang nhiều ạ, tối nay em sẽ cho hai bé làm bài tập trên app.', NULL, 0, DATEADD(HOUR, -3, @NowUtc)),
    (4, 2, 'PARENT',  2,    'TEXT', N'Thầy ơi bé Hoàng Nam về nhà rất thích làm phần tính nhẩm theo nhịp trên app ạ.', NULL, 1, DATEADD(HOUR, -7, @NowUtc)),
    (5, 2, 'TEACHER', 1,    'TEXT', N'Chào phụ huynh, tuần này bé Hoàng Nam ảo tính Soroban rất nhanh và chính xác.', NULL, 0, DATEADD(HOUR, -5, @NowUtc)),
    (6, 3, 'PARENT',  1,    'TEXT', N'Cô Thảo ơi cho em hỏi lịch kiểm tra giữa kỳ Toán Logic của Bảo Ngọc ạ.', NULL, 1, DATEADD(HOUR, -8, @NowUtc)),
    (7, 4, 'PARENT',  1,    'TEXT', N'Hướng dẫn giúp con tôi cách nhớ công thức Anh bạn nhỏ +4 trên bàn tính Soroban.', NULL, 1, DATEADD(HOUR, -3, @NowUtc)),
    (8, 4, 'AI',      NULL, 'TEXT', N'Chào phụ huynh! Công thức Anh bạn nhỏ của 4 là 1 (vì 4 + 1 = 5). Khi không đủ hạt dưới để cộng 4, phụ huynh gợi ý bé "Thêm 5 bớt 1" (+4 = +5 - 1) bằng cách gảy hạt 5 xuống và gạt 1 hạt dưới xuống cùng lúc nhé!', NULL, 1, DATEADD(HOUR, -2, @NowUtc));
    SET IDENTITY_INSERT [dbo].[MESSAGE] OFF;

    -- =========================================================================
    -- 12. BẢNG NOTIFICATION, OUTBOX, USER_INBOX & NOTIFICATION_SETTING
    -- Dùng đúng NotificationTypes chuẩn của hệ thống
    -- =========================================================================
    SET IDENTITY_INSERT [dbo].[NOTIFICATION] ON;
    INSERT INTO [dbo].[NOTIFICATION] (id, type, title, body, ref_id, created_by_account_id, created_at) VALUES
    (1, 'ANNOUNCEMENT', N'Chào mừng học kỳ mới Toán Tư Duy',
        N'Trung tâm chính thức khai giảng các lớp FingerMath, Soroban và Toán Logic với đầy đủ lộ trình 4 cấp độ.',
        'SEED-ANN-01', 1, DATEADD(DAY, -10, @NowUtc)),
    (2, 'ACADEMIC',     N'Bài tập mới từ giáo viên',
        N'Thầy Trần Minh Khang vừa giao bài tập thực hành mới cho lớp FingerMath, Soroban và Toán Logic. Các bé vào làm bài nhé!',
        'SEED-ACAD-01', 3, DATEADD(DAY, -1, @NowUtc)),
    (3, 'TUITION',      N'Xác nhận thanh toán học phí thành công',
        N'Hóa đơn học phí đã được thanh toán thành công qua VNPAY. Cảm ơn quý phụ huynh đã đồng hành cùng trung tâm.',
        'SEED-TUIT-01', 1, DATEADD(DAY, -5, @NowUtc)),
    (4, 'SYSTEM',       N'Nhắc nhở cập nhật chuyên cần lớp học',
        N'Quý thầy cô vui lòng hoàn tất điểm danh trong vòng 24 giờ sau khi kết thúc mỗi ca học.',
        'SEED-SYS-01', 1, DATEADD(DAY, -2, @NowUtc));
    SET IDENTITY_INSERT [dbo].[NOTIFICATION] OFF;

    INSERT INTO [dbo].[OUTBOX] (notification_id, audience_spec, status, attempts, available_at, created_at, processed_at, last_error) VALUES
    (1, N'{"targets":[{"kind":"ALL_PARENTS"}]}', 2, 1, DATEADD(DAY, -10, @NowUtc), DATEADD(DAY, -10, @NowUtc), DATEADD(DAY, -10, @NowUtc), NULL),
    (2, N'{"targets":[{"kind":"ALL_PARENTS"}]}', 2, 1, DATEADD(DAY, -1,  @NowUtc), DATEADD(DAY, -1,  @NowUtc), DATEADD(DAY, -1,  @NowUtc), NULL),
    (3, N'{"targets":[{"kind":"PARENTS"}]}',     2, 1, DATEADD(DAY, -5,  @NowUtc), DATEADD(DAY, -5,  @NowUtc), DATEADD(DAY, -5,  @NowUtc), NULL),
    (4, N'{"targets":[{"kind":"ALL_TEACHERS"}]}',2, 1, DATEADD(DAY, -2,  @NowUtc), DATEADD(DAY, -2,  @NowUtc), DATEADD(DAY, -2,  @NowUtc), NULL);

    -- Gửi thông báo 1, 2, 3 cho toàn bộ Phụ huynh
    INSERT INTO [dbo].[USER_INBOX] (notification_id, account_id, type, ref_id, is_read, created_at, read_at)
    SELECT n.id, p.account_id, n.type, n.ref_id,
           CASE WHEN n.id = 1 THEN 1 ELSE 0 END,
           n.created_at,
           CASE WHEN n.id = 1 THEN DATEADD(HOUR, 1, n.created_at) ELSE NULL END
    FROM [dbo].[NOTIFICATION] AS n
    CROSS JOIN [dbo].[PARENT_PROFILE] AS p
    WHERE n.id IN (1, 2, 3);

    -- Gửi thông báo 4 cho toàn bộ Giáo viên
    INSERT INTO [dbo].[USER_INBOX] (notification_id, account_id, type, ref_id, is_read, created_at, read_at)
    SELECT n.id, t.account_id, n.type, n.ref_id,
           0,
           n.created_at,
           NULL
    FROM [dbo].[NOTIFICATION] AS n
    CROSS JOIN [dbo].[TEACHER_PROFILE] AS t
    WHERE n.id = 4;

    -- Cài đặt thông báo mặc định cho toàn bộ tài khoản (đồng bộ Web & Mobile App)
    INSERT INTO [dbo].[NOTIFICATION_SETTING] (account_id, type, enabled, updated_at)
    SELECT a.id, s.type, s.enabled, @NowUtc
    FROM [dbo].[ACCOUNT] AS a
    CROSS JOIN (VALUES
        ('IN_APP_NOTIFICATION', CONVERT(bit, 1)),
        ('EMAIL_NOTIFICATION',  CONVERT(bit, 1)),
        ('PUSH_NOTIFICATION',   CONVERT(bit, 1)),
        ('SMS_ALERT',           CONVERT(bit, 0)),
        ('REPORT_WEEKLY',       CONVERT(bit, 1)),
        ('TUITION',             CONVERT(bit, 1)),
        ('ATTENDANCE',          CONVERT(bit, 1)),
        ('ACADEMIC',            CONVERT(bit, 1)),
        ('ANNOUNCEMENT',        CONVERT(bit, 1)),
        ('ACCOUNT',             CONVERT(bit, 1)),
        ('CHAT',                CONVERT(bit, 1))
    ) AS s(type, enabled)
    WHERE a.is_active = 1;

    -- =========================================================================
    -- 13. BẢNG SALARY_ADJUSTMENT & PAYROLL_SUMMARY (Tháng hiện tại)
    -- Dùng đúng chữ 'Bonus' và 'Penalty' khớp 100% với PayrollService.cs
    -- =========================================================================
    PRINT N'>>> 9. Đang tổng hợp thưởng phạt và bảng lương tháng hiện tại...';
    INSERT INTO [dbo].[SALARY_ADJUSTMENT] (teacher_id, type, amount, reason, applied_date) VALUES
    (1, N'Bonus',   500000.00, N'Thưởng hoàn thành xuất sắc kế hoạch giảng dạy cả 3 khóa học', @Today),
    (1, N'Penalty', 100000.00, N'Nộp báo cáo đánh giá định kỳ trễ 1 ngày',                      DATEADD(DAY, -1, @Today)),
    (2, N'Bonus',   300000.00, N'Hỗ trợ tổ chức buổi trải nghiệm FingerMath cuối tuần',        @Today),
    (3, N'Bonus',   400000.00, N'Hướng dẫn học sinh đạt thành tích cao phần ảo tính Soroban',  @Today);

    ;WITH EligibleSessions AS
    (
        SELECT c.teacher_id, COUNT(*) AS total_valid_sessions
        FROM [dbo].[LESSON] AS lesson
        INNER JOIN [dbo].[CLASSES] AS c ON c.id = lesson.class_id
        WHERE c.teacher_id IS NOT NULL
          AND MONTH(lesson.lesson_date) = @CurMonth
          AND YEAR(lesson.lesson_date) = @CurYear
          AND lesson.status = 'COMPLETED'
          AND EXISTS (SELECT 1 FROM [dbo].[ATTENDANCE] AS att WHERE att.lesson_id = lesson.id)
        GROUP BY c.teacher_id
    ),
    MonthlyAdjustments AS
    (
        SELECT teacher_id,
               SUM(CASE WHEN type = N'Penalty' THEN amount ELSE 0 END) AS total_penalty,
               SUM(CASE WHEN type = N'Bonus'   THEN amount ELSE 0 END) AS total_bonus
        FROM [dbo].[SALARY_ADJUSTMENT]
        WHERE MONTH(applied_date) = @CurMonth
          AND YEAR(applied_date) = @CurYear
        GROUP BY teacher_id
    )
    INSERT INTO [dbo].[PAYROLL_SUMMARY] (
        teacher_id, [month], [year], total_valid_sessions, base_salary,
        total_penalty, total_bonus, final_salary, email_status
    )
    SELECT t.id,
           @CurMonth,
           @CurYear,
           COALESCE(es.total_valid_sessions, 0),
           COALESCE(es.total_valid_sessions, 0) * cfg.base_rate_per_session,
           COALESCE(ma.total_penalty, 0),
           COALESCE(ma.total_bonus, 0),
           COALESCE(es.total_valid_sessions, 0) * cfg.base_rate_per_session
               + COALESCE(ma.total_bonus, 0)
               - COALESCE(ma.total_penalty, 0),
           N'NotSent'
    FROM [dbo].[TEACHER_PROFILE] AS t
    INNER JOIN [dbo].[TEACHER_SALARY_CONFIG] AS cfg ON cfg.teacher_id = t.id
    LEFT JOIN EligibleSessions AS es ON es.teacher_id = t.id
    LEFT JOIN MonthlyAdjustments AS ma ON ma.teacher_id = t.id;

    COMMIT TRANSACTION;
    PRINT N'=============================================================================';
    PRINT N'>>> NẠP DỮ LIỆU CHUẨN THÀNH CÔNG! (3 khóa: FingerMath, Soroban, Toán Logic)';
    PRINT N'=============================================================================';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
    DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
    DECLARE @ErrorState INT = ERROR_STATE();
    PRINT N'>>> LỖI KHI NẠP DỮ LIỆU: ' + @ErrorMessage;
    RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
END CATCH;

-- Bật lại toàn bộ FK và ép kiểm tra tính hợp lệ (WITH CHECK CHECK) trên mọi bảng
EXEC sp_MSforeachtable "ALTER TABLE ? WITH CHECK CHECK CONSTRAINT ALL";
