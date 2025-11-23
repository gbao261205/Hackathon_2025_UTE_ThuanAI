# Dự án Hackathon 2025 HCMUTE - Đại học thông minh - Nâng tầm giáo dục

## Giới thiệu

Đây là dự án tham gia cuộc thi Hackathon 2025 do trường Đại học Sư phạm Kỹ thuật TP.HCM tổ chức với chủ đề "Đại học thông minh - Nâng tầm giáo dục". Dự án tập trung vào việc xây dựng một hệ thống quản lý học tập và tương tác thông minh giữa giảng viên và sinh viên, nhằm nâng cao hiệu quả dạy và học trong môi trường đại học.

## Đội thi

Dự án được thực hiện bởi đội thi gồm 4 thành viên:

*   Nguyễn Gia Bảo
*   Hồ Lê Tín Nghĩa
*   Phan Văn Tài
*   Nguyễn Trần Nhật Nam

## Tính năng chính

Hệ thống cung cấp các tính năng chính sau:

### 1. Quản lý khóa học

*   **Giảng viên:**
    *   Tạo và quản lý các khóa học của mình.
    *   Thêm/xóa sinh viên khỏi khóa học.
    *   Xem danh sách sinh viên trong khóa học.
*   **Sinh viên:**
    *   Xem danh sách các khóa học đã đăng ký.
    *   Xem chi tiết thông tin về khóa học.

### 2. Ghi chú thông minh

*   Tạo, xem, sửa, xóa các ghi chú cá nhân.
*   Gán ghi chú vào một khóa học cụ thể để dễ dàng quản lý.
*   Sử dụng các lệnh đặc biệt (ví dụ: `@task`, `@reminder`) để tạo nhanh các công việc cần làm hoặc lời nhắc.
*   Hệ thống sẽ tự động gợi ý các lệnh khi người dùng gõ `@`.


### 3. Lịch biểu và thời khóa biểu

*   Tự động hiển thị thời khóa biểu của sinh viên và giảng viên dựa trên các khóa học đã đăng ký.
*   Tích hợp các lời nhắc từ ghi chú thông minh vào lịch biểu.


### 4. Phân quyền người dùng

*   Hệ thống có 3 vai trò chính:
    *   **Admin:** Quản lý toàn bộ hệ thống, bao gồm quản lý người dùng và khóa học.
    *   **Giảng viên (Lecturer):** Quản lý các khóa học và sinh viên của mình.
    *   **Sinh viên (Student):** Sử dụng các tính năng học tập như xem khóa học, tạo ghi chú, xem lịch biểu.

## Công nghệ sử dụng

*   **Ngôn ngữ:** Java
*   **Backend:**
    *   Java Servlet
    *   JSP (JavaServer Pages)
    *   JSTL (JavaServer Pages Standard Tag Library)
    *   WebSocket (cho tính năng gợi ý thông minh)
*   **Frontend:**
    *   HTML/CSS
    *   JSP
*   **Cơ sở dữ liệu:** MySQL
*   **Server:** Apache Tomcat
*   **Quản lý dự án:** Maven

## Cài đặt và triển khai

1.  **Clone project:**
    ```bash
    git clone https://github.com/gbao261205/Hackathon_2025_UTE.git
    ```
2.  **Cấu hình cơ sở dữ liệu:**
    *   Tạo một database trong MySQL.
    *   Cấu hình thông tin kết nối database trong file `DatabaseConnection.java`.
3.  **Build dự án:**
    *   Sử dụng Maven để build dự án:
        ```bash
        mvn clean install
        ```
4.  **Deploy lên server:**
    *   Deploy file `.war` đã được build ở bước trên lên server Apache Tomcat.
    *   Trang Deploy của nhóm: https://hackathon-2025-ute.onrender.com/

## Hướng phát triển

*   Tích hợp AI để phân tích nội dung ghi chú và đưa ra các gợi ý học tập hữu ích.
*   Xây dựng ứng dụng di động (Mobile App) để tăng tính tiện lợi.
*   Phát triển tính năng thảo luận, diễn đàn cho từng khóa học.
*   Tích hợp hệ thống thông báo (notification) real-time.
