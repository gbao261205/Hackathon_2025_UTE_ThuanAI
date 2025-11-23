-- Simple schema & data init script for timetable app
-- Target: MySQL-compatible, cũng chạy tốt trên H2 với một vài điều chỉnh nhỏ nếu cần

-- =============================
-- 1. DROP TABLES (child -> parent)
-- =============================

DROP TABLE IF EXISTS `COURSE_SCHEDULE`;
DROP TABLE IF EXISTS `DEADLINE_SCHEDULE`;
DROP TABLE IF EXISTS `DOCUMENT`;
DROP TABLE IF EXISTS `NOTE`;
DROP TABLE IF EXISTS `ROOM_BOOKING`;
DROP TABLE IF EXISTS `STUDENT_COURSE`;
DROP TABLE IF EXISTS `COURSE`;
DROP TABLE IF EXISTS `ROOM`;
DROP TABLE IF EXISTS `USER`;

-- =============================
-- 2. CREATE TABLES (parent -> child)
-- =============================

CREATE TABLE `USER` (
    `id`         INT          NOT NULL AUTO_INCREMENT,
    `ten_day_du` VARCHAR(255) NOT NULL,
    `email`      VARCHAR(255) NOT NULL,
    `mat_khau`   VARCHAR(255) NOT NULL,
    `role`       ENUM('STUDENT','LECTURER','ADMIN') NOT NULL,
    `created_at` TIMESTAMP    NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_email` (`email`)
);

CREATE TABLE `COURSE` (
    `id`            INT          NOT NULL AUTO_INCREMENT,
    `ten_lop`       VARCHAR(255) NOT NULL,
    `giang_vien_id` INT          NOT NULL,
    `ma_lop`        VARCHAR(50)  NOT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_course_ma_lop` (`ma_lop`),
    KEY `idx_course_giang_vien` (`giang_vien_id`),
    CONSTRAINT `fk_course_giang_vien` FOREIGN KEY (`giang_vien_id`) REFERENCES `USER` (`id`)
);

CREATE TABLE `ROOM` (
    `id`                 INT          NOT NULL AUTO_INCREMENT,
    `ten_phong`          VARCHAR(100) NOT NULL,
    `giang_vien_quan_ly` INT          DEFAULT NULL,
    `suc_chua`           INT          DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_room_ten_phong` (`ten_phong`),
    KEY `idx_room_gv_quan_ly` (`giang_vien_quan_ly`),
    CONSTRAINT `fk_room_gv_quan_ly` FOREIGN KEY (`giang_vien_quan_ly`) REFERENCES `USER` (`id`)
);

CREATE TABLE `COURSE_SCHEDULE` (
    `id`             INT  NOT NULL AUTO_INCREMENT,
    `khoa_hoc_id`    INT  NOT NULL,
    `phong_id`       INT  DEFAULT NULL,
    `thu_trong_tuan` INT  NOT NULL,
    `gio_bat_dau`    TIME NOT NULL,
    `gio_ket_thuc`   TIME NOT NULL,
    `ngay_bat_dau`   DATE NOT NULL,
    `ngay_ket_thuc`  DATE NOT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_schedule_room` (`phong_id`, `thu_trong_tuan`, `gio_bat_dau`, `ngay_bat_dau`, `ngay_ket_thuc`),
    KEY `idx_schedule_khoa_hoc` (`khoa_hoc_id`),
    CONSTRAINT `fk_schedule_course` FOREIGN KEY (`khoa_hoc_id`) REFERENCES `COURSE` (`id`),
    CONSTRAINT `fk_schedule_room` FOREIGN KEY (`phong_id`) REFERENCES `ROOM` (`id`)
);

CREATE TABLE `DEADLINE_SCHEDULE` (
    `id`                 INT                                   NOT NULL AUTO_INCREMENT,
    `tieu_de`            VARCHAR(255)                          NOT NULL,
    `mo_ta`              TEXT,
    `thoi_gian_bat_dau`  DATETIME                              NOT NULL,
    `thoi_gian_ket_thuc` DATETIME                              DEFAULT NULL,
    `user_id`            INT                                   NOT NULL,
    `loai_su_kien`       ENUM('DEADLINE','TIMETABLE','OTHER')  NOT NULL,
    PRIMARY KEY (`id`),
    KEY `idx_deadline_user` (`user_id`),
    CONSTRAINT `fk_deadline_user` FOREIGN KEY (`user_id`) REFERENCES `USER` (`id`)
);

CREATE TABLE `DOCUMENT` (
    `id`               INT           NOT NULL AUTO_INCREMENT,
    `ten_file`         VARCHAR(512)  NOT NULL,
    `url_luu_tru`      VARCHAR(1024) NOT NULL,
    `giang_vien_id`    INT           NOT NULL,
    `khoa_hoc_id`      INT           NOT NULL,
    `vector_embedding` LONGTEXT,
    `uploaded_at`      TIMESTAMP     NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_doc_giang_vien` (`giang_vien_id`),
    KEY `idx_doc_khoa_hoc` (`khoa_hoc_id`),
    CONSTRAINT `fk_doc_giang_vien` FOREIGN KEY (`giang_vien_id`) REFERENCES `USER` (`id`),
    CONSTRAINT `fk_doc_course` FOREIGN KEY (`khoa_hoc_id`) REFERENCES `COURSE` (`id`)
);

CREATE TABLE `NOTE` (
    `id`               INT           NOT NULL AUTO_INCREMENT,
    `tieu_de`          VARCHAR(512)  DEFAULT NULL,
    `noi_dung`         TEXT          NOT NULL,
    `sinh_vien_id`     INT           NOT NULL,
    `course_id`        INT           DEFAULT NULL,
    `vector_embedding` LONGTEXT,
    `created_at`       TIMESTAMP     NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at`       TIMESTAMP     NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_note_sinh_vien` (`sinh_vien_id`),
    KEY `idx_note_course` (`course_id`),
    CONSTRAINT `fk_note_course` FOREIGN KEY (`course_id`) REFERENCES `COURSE` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT `fk_note_sinh_vien` FOREIGN KEY (`sinh_vien_id`) REFERENCES `USER` (`id`)
);

CREATE TABLE `ROOM_BOOKING` (
    `id`                 INT                                    NOT NULL AUTO_INCREMENT,
    `phong_id`           INT                                    NOT NULL,
    `sinh_vien_id`       INT                                    NOT NULL,
    `thoi_gian_bat_dau`  DATETIME                               NOT NULL,
    `thoi_gian_ket_thuc` DATETIME                               NOT NULL,
    `ly_do`              TEXT                                   NOT NULL,
    `trang_thai`         ENUM('PENDING','APPROVED','REJECTED')  NOT NULL DEFAULT 'PENDING',
    `nguoi_xet_duyet_id` INT                                    DEFAULT NULL,
    PRIMARY KEY (`id`),
    KEY `idx_booking_phong` (`phong_id`),
    KEY `idx_booking_sinh_vien` (`sinh_vien_id`),
    KEY `idx_booking_nguoi_xet_duyet` (`nguoi_xet_duyet_id`),
    CONSTRAINT `fk_booking_phong` FOREIGN KEY (`phong_id`) REFERENCES `ROOM` (`id`),
    CONSTRAINT `fk_booking_sinh_vien` FOREIGN KEY (`sinh_vien_id`) REFERENCES `USER` (`id`),
    CONSTRAINT `fk_booking_nguoi_xet_duyet` FOREIGN KEY (`nguoi_xet_duyet_id`) REFERENCES `USER` (`id`)
);

CREATE TABLE `STUDENT_COURSE` (
    `sinh_vien_id`  INT  NOT NULL,
    `khoa_hoc_id`   INT  NOT NULL,
    `ngay_tham_gia` DATE NOT NULL,
    PRIMARY KEY (`sinh_vien_id`, `khoa_hoc_id`),
    KEY `idx_sc_khoa_hoc` (`khoa_hoc_id`),
    CONSTRAINT `fk_sc_sinh_vien` FOREIGN KEY (`sinh_vien_id`) REFERENCES `USER` (`id`),
    CONSTRAINT `fk_sc_khoa_hoc` FOREIGN KEY (`khoa_hoc_id`) REFERENCES `COURSE` (`id`)
);

-- =============================
-- 3. INSERT SAMPLE DATA (parent -> child)
-- =============================

INSERT INTO `USER` (`id`, `ten_day_du`, `email`, `mat_khau`, `role`, `created_at`) VALUES
    (1, 'GS. Trần Văn An', 'le1@gmail.com', '123', 'LECTURER', '2025-11-15 11:02:38'),
    (2, 'PGS. Lê Thị Bình', 'le2@gmail.com', '123', 'LECTURER', '2025-11-15 11:02:38'),
    (3, 'Nguyễn Văn B', 'st1@gmail.com', '123', 'STUDENT', '2025-11-15 11:02:38'),
    (4, 'Trần Thị C', 'st2@gmail.com', '123', 'STUDENT', '2025-11-15 11:02:38'),
    (5, 'Nguyễn Admin', 'admin@gmail.com', '123', 'ADMIN', '2025-11-15 18:12:00'),
    (6, 'Phan Văn Tài', 'pvtai@gmail.com', '123', 'STUDENT', '2025-11-15 20:13:28'),
    (7, 'Hồ Lê Tín Nghĩa', 'hltn@gmail.com', '123', 'STUDENT', '2025-11-15 20:19:55');

INSERT INTO `COURSE` (`id`, `ten_lop`, `giang_vien_id`, `ma_lop`) VALUES
    (1, 'Cơ sở dữ liệu', 2, 'DB101'),
    (2, 'Mạng máy tính', 2, 'CN202'),
    (3, 'Lập trình Web', 2, 'WEB303'),
    (4, 'Thuật toán', 2, 'ALGO404'),
    (101, 'Lập trình Web Nâng cao', 1, 'IT4440.1'),
    (102, 'Cơ sở dữ liệu', 2, 'IT3090.2'),
    (103, 'Mạng máy tính nâng cao', 2, 'MMT123213'),
    (104, 'Mạng Máy tính Nâng cao', 2, 'MMT231513');

INSERT INTO `ROOM` (`id`, `ten_phong`, `giang_vien_quan_ly`, `suc_chua`) VALUES
    (1, 'Phòng Lab A1-301', 2, 50),
    (2, 'Phòng họp B2-102', 3, 20),
    (3, 'Phòng tự học C1-Reading', NULL, 100);


SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO `COURSE_SCHEDULE` (`id`, `khoa_hoc_id`, `phong_id`, `thu_trong_tuan`, `gio_bat_dau`, `gio_ket_thuc`, `ngay_bat_dau`, `ngay_ket_thuc`) VALUES
    (9, 1, 1, 2, '07:00:00', '09:00:00', '2025-09-01', '2025-12-31'),
    (10, 1, 1, 5, '13:30:00', '15:30:00', '2025-09-01', '2025-12-31'),
    (11, 2, 1, 3, '07:00:00', '09:00:00', '2025-09-01', '2025-12-31'),
    (12, 2, 1, 6, '09:30:00', '11:30:00', '2025-09-01', '2025-12-31'),
    (13, 3, 2, 2, '13:30:00', '15:30:00', '2025-09-01', '2025-12-31'),
    (14, 3, 2, 4, '07:00:00', '09:00:00', '2025-09-01', '2025-12-31'),
    (15, 4, 2, 3, '13:30:00', '15:30:00', '2025-09-01', '2025-12-31'),
    (16, 4, 2, 5, '07:00:00', '09:00:00', '2025-09-01', '2025-12-31');

INSERT INTO `DEADLINE_SCHEDULE` (`id`, `tieu_de`, `mo_ta`, `thoi_gian_bat_dau`, `thoi_gian_ket_thuc`, `user_id`, `loai_su_kien`) VALUES
    (1, 'Lập trình Web Nâng cao', 'Phòng học: A1-203', '2025-09-08 07:30:00', '2025-09-08 10:00:00', 1, 'TIMETABLE'),
    (2, 'Lập trình Web Nâng cao', 'Phòng học: A1-203', '2025-09-08 07:30:00', '2025-09-08 10:00:00', 3, 'TIMETABLE'),
    (3, 'Lập trình Web Nâng cao', 'Phòng học: A1-203', '2025-09-08 07:30:00', '2025-09-08 10:00:00', 4, 'TIMETABLE'),
    (4, 'Cơ sở dữ liệu', 'Phòng học: D5-301', '2025-09-09 09:30:00', '2025-09-09 12:00:00', 2, 'TIMETABLE'),
    (5, 'Cơ sở dữ liệu', 'Phòng học: D5-301', '2025-09-09 09:30:00', '2025-09-09 12:00:00', 3, 'TIMETABLE'),
    (6, 'Thực hành Lập trình Web', 'Phòng Lab: C1-101', '2025-09-10 13:30:00', '2025-09-10 16:00:00', 1, 'TIMETABLE'),
    (7, 'Thực hành Lập trình Web', 'Phòng Lab: C1-101', '2025-09-10 13:30:00', '2025-09-10 16:00:00', 3, 'TIMETABLE'),
    (8, 'Thực hành Lập trình Web', 'Phòng Lab: C1-101', '2025-09-10 13:30:00', '2025-09-10 16:00:00', 4, 'TIMETABLE'),
    (9, 'Nộp bài tập Java', 'Hoàn thành các bài tập Java chương 1-3', '2025-02-28 17:00:00', '2025-02-28 17:00:00', 1, 'DEADLINE'),
    (10, 'Nộp báo cáo CSDL', 'Báo cáo về thiết kế cơ sở dữ liệu', '2025-03-15 17:00:00', '2025-03-15 17:00:00', 1, 'DEADLINE'),
    (11, 'Thi giữa kỳ Web', 'Thi kiểm tra giữa kỳ môn Lập trình Web', '2025-04-10 09:00:00', '2025-04-10 11:00:00', 1, 'TIMETABLE'),
    (12, 'Thi cuối kỳ Java', 'Thi cuối kỳ môn Lập trình Java', '2025-05-20 07:00:00', '2025-05-20 09:00:00', 1, 'TIMETABLE'),
    (13, 'Nộp bài tập Java', 'Hoàn thành các bài tập Java chương 1-3', '2025-02-28 17:00:00', '2025-02-28 17:00:00', 2, 'DEADLINE'),
    (14, 'Dự án nhóm CSDL', 'Hoàn thành dự án cơ sở dữ liệu', '2025-04-05 17:00:00', '2025-04-05 17:00:00', 2, 'DEADLINE'),
    (15, 'Nộp bài tập lớn Cơ sở dữ liệu', 'Hoàn thiện ERD và cài đặt database', '2025-11-20 23:59:00', '2025-11-20 23:59:00', 1, 'DEADLINE'),
    (16, 'Deadline bài tập Mạng máy tính', 'Nộp bài tập chương 3: TCP/IP', '2025-11-25 17:00:00', '2025-11-25 17:00:00', 1, 'DEADLINE'),
    (17, 'Thi giữa kỳ Lập trình Web', 'Thi trực tuyến', '2025-11-28 09:00:00', '2025-11-28 11:00:00', 1, 'TIMETABLE'),
    (18, 'Nộp đồ án cuối kỳ', 'Hoàn thành website quản lý sinh viên', '2025-12-15 23:59:00', '2025-12-15 23:59:00', 1, 'DEADLINE'),
    (19, 'Seminar nhóm', 'Thuyết trình về REST API', '2025-12-05 14:00:00', '2025-12-05 16:00:00', 1, 'TIMETABLE'),
    (20, 'Nộp bài tập Database', 'Query optimization và indexing', '2025-11-22 23:59:00', '2025-11-22 23:59:00', 3, 'DEADLINE'),
    (21, 'Thi cuối kỳ Cơ sở dữ liệu', 'Phòng thi: A1-301', '2025-12-20 07:30:00', '2025-12-20 09:30:00', 3, 'TIMETABLE');

INSERT INTO `NOTE` (`id`, `tieu_de`, `noi_dung`, `sinh_vien_id`, `course_id`, `vector_embedding`, `created_at`, `updated_at`) VALUES
    (1, 'Ghi chú buổi 1 - Lập trình Web', 'Học về HTML, CSS và JavaScript cơ bản. Cần xem lại về Flexbox', 4, NULL, NULL, '2025-11-15 09:33:06', '2025-11-15 10:41:54'),
    (2, 'Ý tưởng đồ án CSDL', 'Đề tài: Xây dựng hệ thống quản lý thư viện. Các bảng cần có: Book, Member, Loan.', 4, NULL, NULL, '2025-11-15 09:33:06', '2025-11-15 09:33:06'),
    (3, 'Thuật toán A*', 'A* là một thuật toán tìm kiếm tốt nhất, sử dụng hàm heuristic để ước tính chi phí. f(n) = g(n) + h(n).', 5, NULL, NULL, '2025-11-15 09:33:06', '2025-11-15 09:33:06'),
    (4, 'TEST', 'test tính năng', 4, NULL, NULL, '2025-11-15 10:42:09', '2025-11-15 10:42:09'),
    (5, 'test', 'test chức năng', 3, NULL, NULL, '2025-11-15 11:13:08', '2025-11-15 11:13:08');

INSERT INTO `ROOM_BOOKING` (`id`, `phong_id`, `sinh_vien_id`, `thoi_gian_bat_dau`, `thoi_gian_ket_thuc`, `ly_do`, `trang_thai`, `nguoi_xet_duyet_id`) VALUES
    (1, 2, 5, '2025-11-28 10:00:00', '2025-11-28 12:00:00', 'Họp nhóm chuẩn bị cho seminar Trí tuệ Nhân tạo.', 'PENDING', 3);

SET FOREIGN_KEY_CHECKS = 0;
INSERT INTO `STUDENT_COURSE` (`sinh_vien_id`, `khoa_hoc_id`, `ngay_tham_gia`) VALUES
    (3, 1, '2025-09-01'),
    (3, 2, '2025-09-01'),
    (4, 1, '2025-09-01'),
    (4, 3, '2025-09-01'),
    (6, 2, '2025-09-01'),
    (6, 3, '2025-09-01'),
    (7, 3, '2025-09-01'),
    (7, 4, '2025-09-01');
SET FOREIGN_KEY_CHECKS = 1;

-- `DOCUMENT` currently has no initial data in the original dump; keep table empty for now.
