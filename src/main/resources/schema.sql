-- 1. Bảng USER (Người dùng)
CREATE TABLE IF NOT EXISTS `USER`
(
    `id`         INT PRIMARY KEY AUTO_INCREMENT,
    `ten_day_du` VARCHAR(255)                          NOT NULL,
    `email`      VARCHAR(255) UNIQUE                   NOT NULL,
    `mat_khau`   VARCHAR(255)                          NOT NULL, -- Sẽ được hash
    `role`       ENUM ('STUDENT', 'LECTURER', 'ADMIN') NOT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Bảng COURSE (Lớp học phần/Môn học)
CREATE TABLE IF NOT EXISTS `COURSE`
(
    `id`            INT PRIMARY KEY AUTO_INCREMENT,
    `ten_lop`       VARCHAR(255)       NOT NULL,
    `giang_vien_id` INT                NOT NULL,
    `ma_lop`        VARCHAR(50) UNIQUE NOT NULL,
    FOREIGN KEY (`giang_vien_id`) REFERENCES `USER` (`id`)
);

-- 3. Bảng STUDENT_COURSE (Liên kết Sinh viên - Lớp học)
CREATE TABLE IF NOT EXISTS `STUDENT_COURSE`
(
    `sinh_vien_id`      INT NOT NULL,
    `khoa_hoc_id`       INT NOT NULL,
    `ngay_tham_gia`     DATE DEFAULT (CURRENT_DATE),
    `ngay_bat_dau_hoc`  DATE, -- Ngày bắt đầu học môn học
    `ngay_ket_thuc_hoc` DATE, -- Ngày kết thúc học môn học
    PRIMARY KEY (`sinh_vien_id`, `khoa_hoc_id`),
    FOREIGN KEY (`sinh_vien_id`) REFERENCES `USER` (`id`),
    FOREIGN KEY (`khoa_hoc_id`) REFERENCES `COURSE` (`id`)
);

-- 4. Bảng DOCUMENT (Tài liệu học tập)
CREATE TABLE IF NOT EXISTS `DOCUMENT`
(
    `id`               INT PRIMARY KEY AUTO_INCREMENT,
    `ten_file`         VARCHAR(512)  NOT NULL,
    `url_luu_tru`      VARCHAR(1024) NOT NULL,
    `giang_vien_id`    INT           NOT NULL,
    `khoa_hoc_id`      INT           NOT NULL,
    `vector_embedding` LONGTEXT, -- Dùng LONGTEXT để lưu JSON vector
    `uploaded_at`      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`giang_vien_id`) REFERENCES `USER` (`id`),
    FOREIGN KEY (`khoa_hoc_id`) REFERENCES `COURSE` (`id`)
);

-- 5. Bảng NOTE (Ghi chú cá nhân)
CREATE TABLE IF NOT EXISTS `NOTE`
(
    `id`               INT PRIMARY KEY AUTO_INCREMENT,
    `tieu_de`          VARCHAR(512),
    `noi_dung`         TEXT NOT NULL,
    `sinh_vien_id`     INT  NOT NULL,
    `vector_embedding` LONGTEXT, -- Dùng LONGTEXT để lưu JSON vector
    `created_at`       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at`       TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`sinh_vien_id`) REFERENCES `USER` (`id`)
);

-- 6. Bảng DEADLINE_SCHEDULE (Thời khóa biểu/Deadline)
CREATE TABLE IF NOT EXISTS `DEADLINE_SCHEDULE`
(
    `id`                 INT PRIMARY KEY AUTO_INCREMENT,
    `tieu_de`            VARCHAR(255)                            NOT NULL,
    `mo_ta`              TEXT,
    `thoi_gian_bat_dau`  DATETIME                                NOT NULL,
    `thoi_gian_ket_thuc` DATETIME,
    `user_id`            INT                                     NOT NULL,
    `loai_su_kien`       ENUM ('DEADLINE', 'TIMETABLE', 'OTHER') NOT NULL,
    FOREIGN KEY (`user_id`) REFERENCES `USER` (`id`)
);

-- 7. Bảng ROOM (Phòng học/Phòng Lab)
CREATE TABLE IF NOT EXISTS `ROOM`
(
    `id`                 INT PRIMARY KEY AUTO_INCREMENT,
    `ten_phong`          VARCHAR(100) UNIQUE NOT NULL,
    `giang_vien_quan_ly` INT,
    `suc_chua`           INT,
    FOREIGN KEY (`giang_vien_quan_ly`) REFERENCES `USER` (`id`)
);

-- 8. Bảng ROOM_BOOKING (Đăng ký mượn phòng)
CREATE TABLE IF NOT EXISTS `ROOM_BOOKING`
(
    `id`                 INT PRIMARY KEY AUTO_INCREMENT,
    `phong_id`           INT                                      NOT NULL,
    `sinh_vien_id`       INT                                      NOT NULL,
    `thoi_gian_bat_dau`  DATETIME                                 NOT NULL,
    `thoi_gian_ket_thuc` DATETIME                                 NOT NULL,
    `ly_do`              TEXT                                     NOT NULL,
    `trang_thai`         ENUM ('PENDING', 'APPROVED', 'REJECTED') NOT NULL DEFAULT 'PENDING',
    `nguoi_xet_duyet_id` INT,
    FOREIGN KEY (`phong_id`) REFERENCES `ROOM` (`id`),
    FOREIGN KEY (`sinh_vien_id`) REFERENCES `USER` (`id`),
    FOREIGN KEY (`nguoi_xet_duyet_id`) REFERENCES `USER` (`id`)
);

-- 9. Bảng COURSE_SCHEDULE (Lịch học chi tiết của môn học)
CREATE TABLE IF NOT EXISTS `COURSE_SCHEDULE`
(
    `id`             INT PRIMARY KEY AUTO_INCREMENT,
    `khoa_hoc_id`    INT  NOT NULL, -- Liên kết với môn học (để biết môn gì, mã lớp gì)
    `phong_id`       INT,           -- Liên kết với bảng ROOM (để biết phòng nào)
    `thu_trong_tuan` INT  NOT NULL, -- Lưu số: 2 (Thứ 2) đến 8 (Chủ nhật)
    `gio_bat_dau`    TIME NOT NULL, -- Giờ bắt đầu (VD: 07:00:00)
    `gio_ket_thuc`   TIME NOT NULL, -- Giờ kết thúc (VD: 09:00:00)

    FOREIGN KEY (`khoa_hoc_id`) REFERENCES `COURSE` (`id`),
    FOREIGN KEY (`phong_id`) REFERENCES `ROOM` (`id`),

    -- Đảm bảo một phòng không thể có 2 lớp học cùng 1 giờ 1 ngày (Optional)
    CONSTRAINT `unique_schedule_room` UNIQUE (`phong_id`, `thu_trong_tuan`, `gio_bat_dau`)
);
