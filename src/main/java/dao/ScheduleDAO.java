package dao;

import Model.ScheduleItem;
import Model.DeadlineItem;
import util.DatabaseConnection;

import java.sql.*;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.ZoneId;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.List;
import java.util.Date;

public class ScheduleDAO {

    // Phương thức để lấy kết nối cơ sở dữ liệu từ DatabaseConnection utility
    private Connection getConnection() throws SQLException {
        System.out.println("ScheduleDAO: Attempting to get database connection.");
        try {
            Connection conn = DatabaseConnection.getConnection();
            System.out.println("ScheduleDAO: Successfully connected to database.");
            return conn;
        } catch (SQLException e) {
            System.err.println("ScheduleDAO: Failed to get database connection.");
            throw e;
        }
    }

    public List<ScheduleItem> getCourseSchedules(long userId, int month, int year) {
        List<ScheduleItem> schedules = new ArrayList<>();
        // Chỉ lấy lịch học của các khóa học mà sinh viên đã đăng ký trong STUDENT_COURSE
        String sql = "SELECT cs.id, c.id as course_id, c.ten_lop, r.ten_phong, cs.thu_trong_tuan, cs.gio_bat_dau, cs.gio_ket_thuc, cs.ngay_bat_dau, cs.ngay_ket_thuc " +
                     "FROM COURSE_SCHEDULE cs " +
                     "JOIN COURSE c ON cs.khoa_hoc_id = c.id " +
                     "LEFT JOIN ROOM r ON cs.phong_id = r.id " +
                     "JOIN STUDENT_COURSE sc ON c.id = sc.khoa_hoc_id " +
                     "WHERE sc.sinh_vien_id = ?";

        System.out.println("ScheduleDAO: getCourseSchedules called for userId=" + userId + ", month=" + month + ", year=" + year);
        System.out.println("ScheduleDAO: SQL for Course Schedules: " + sql);

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setLong(1, userId);
            ResultSet rs = ps.executeQuery();

            LocalDate firstDayOfMonth = LocalDate.of(year, month, 1);
            LocalDate lastDayOfMonth = firstDayOfMonth.with(TemporalAdjusters.lastDayOfMonth());
            System.out.println("ScheduleDAO: Month range: " + firstDayOfMonth + " to " + lastDayOfMonth);

            int rowCount = 0;
            while (rs.next()) {
                rowCount++;
                int id = rs.getInt("id");
                int courseId = rs.getInt("course_id");
                String courseName = rs.getString("ten_lop");
                String roomName = rs.getString("ten_phong");
                int dayOfWeekInt = rs.getInt("thu_trong_tuan");
                Time rawStartTime = rs.getTime("gio_bat_dau");
                Time rawEndTime = rs.getTime("gio_ket_thuc");
                Date rawStartDate = rs.getDate("ngay_bat_dau");
                Date rawEndDate = rs.getDate("ngay_ket_thuc");

                LocalTime localStartTime = rawStartTime.toLocalTime();
                LocalTime localEndTime = rawEndTime.toLocalTime();
                LocalDate scheduleStartDate = (rawStartDate != null) ? new java.sql.Date(rawStartDate.getTime()).toLocalDate() : firstDayOfMonth;
                LocalDate scheduleEndDate = (rawEndDate != null) ? new java.sql.Date(rawEndDate.getTime()).toLocalDate() : lastDayOfMonth;

                // Chuyển đổi int dayOfWeekInt sang DayOfWeek của Java
                DayOfWeek javaDayOfWeek;
                if (dayOfWeekInt == 8) { // Chủ Nhật trong DB là 8
                    javaDayOfWeek = DayOfWeek.SUNDAY;
                } else { // Thứ 2 -> Thứ 7
                    javaDayOfWeek = DayOfWeek.of(dayOfWeekInt - 1);
                }
                System.out.println("ScheduleDAO: Processing course: " + courseName + ", CourseID: " + courseId + ", DayOfWeek (DB): " + dayOfWeekInt + ", (Java): " + javaDayOfWeek + ", range: " + scheduleStartDate + " -> " + scheduleEndDate);

                // Xác định khoảng ngày thực tế để render trong tháng (giao giữa khoảng lịch và tháng được chọn)
                LocalDate renderStart = scheduleStartDate.isAfter(firstDayOfMonth) ? scheduleStartDate : firstDayOfMonth;
                LocalDate renderEnd = scheduleEndDate.isBefore(lastDayOfMonth) ? scheduleEndDate : lastDayOfMonth;
                if (renderStart.isAfter(renderEnd)) {
                    // Không có gì để hiển thị trong tháng này
                    continue;
                }

                // Lặp qua các ngày trong khoảng render để tìm ngày trùng với thu_trong_tuan
                for (LocalDate date = renderStart; !date.isAfter(renderEnd); date = date.plusDays(1)) {
                    if (date.getDayOfWeek() == javaDayOfWeek) {
                        // Tạo LocalDateTime cho startTime và endTime
                        LocalDateTime startDateTime = LocalDateTime.of(date, localStartTime);
                        LocalDateTime endDateTime = LocalDateTime.of(date, localEndTime);

                        // Chuyển đổi LocalDateTime sang java.util.Date
                        Date startTime = Date.from(startDateTime.atZone(ZoneId.systemDefault()).toInstant());
                        Date endTime = Date.from(endDateTime.atZone(ZoneId.systemDefault()).toInstant());

                        // Gán màu dựa trên courseId để cùng môn học có cùng màu
                        String color = getColorClassByCourseId(courseId);
                        ScheduleItem item = new ScheduleItem(id, courseId, courseName, roomName, startTime, endTime, color, date);
                        schedules.add(item);
                        System.out.println("ScheduleDAO: Added ScheduleItem: " + item.getCourseName() + " on " + item.getDate() + " from " + item.getStartTime() + " to " + item.getEndTime() + " with color " + color);
                    }
                }
            }
            System.out.println("ScheduleDAO: getCourseSchedules - Total rows from DB: " + rowCount + ", Total ScheduleItems generated: " + schedules.size());
        } catch (SQLException e) {
            System.err.println("ScheduleDAO: SQLException in getCourseSchedules: " + e.getMessage());
            e.printStackTrace();
            // Xử lý ngoại lệ phù hợp
        }
        return schedules;
    }

    public List<DeadlineItem> getDeadlines(long userId, int month, int year) {
        List<DeadlineItem> deadlines = new ArrayList<>();
        // Chỉ lấy các cột có tồn tại trong DEADLINE_SCHEMA; không join COURSE vì không có khoa_hoc_id
        // Đã sửa SQL để lấy student_id và course_id
        String sql = "SELECT ds.id, ds.title, ds.description, ds.deadline_time, ds.student_id, ds.course_id " +
                     "FROM DEADLINE_SCHEMA ds " + // Đổi tên bảng từ DEADLINE_SCHEDULE sang DEADLINE_SCHEMA
                     "WHERE ds.student_id = ? AND MONTH(ds.deadline_time) = ? AND YEAR(ds.deadline_time) = ? " +
                     "ORDER BY ds.deadline_time";

        System.out.println("ScheduleDAO: getDeadlines called for userId=" + userId + ", month=" + month + ", year=" + year);
        System.out.println("ScheduleDAO: SQL for Deadlines: " + sql);

        try (Connection conn = getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setLong(1, userId);
            ps.setInt(2, month);
            ps.setInt(3, year);
            System.out.println("ScheduleDAO: Executing query for Deadlines with userId=" + userId + ", month=" + month + ", year=" + year);
            ResultSet rs = ps.executeQuery();

            int rowCount = 0;
            while (rs.next()) {
                rowCount++;
                int id = rs.getInt("id");
                String title = rs.getString("title");
                String description = rs.getString("description");
                Timestamp rawDeadlineTime = rs.getTimestamp("deadline_time");
                int studentId = rs.getInt("student_id");
                int courseId = rs.getInt("course_id"); // Lấy course_id

                // Chuyển đổi Timestamp sang LocalDateTime
                LocalDateTime deadlineTime = rawDeadlineTime.toLocalDateTime();

                // Tạo DeadlineItem với constructor mới
                DeadlineItem item = new DeadlineItem(id, title, description, deadlineTime, studentId, courseId);
                deadlines.add(item);
                System.out.println("ScheduleDAO: Added DeadlineItem: " + item.getTitle() + " at " + deadlineTime);
            }
            System.out.println("ScheduleDAO: getDeadlines - Total rows from DB: " + rowCount + ", Total DeadlineItems generated: " + deadlines.size());
        } catch (SQLException e) {
            System.err.println("ScheduleDAO: SQLException in getDeadlines: " + e.getMessage());
            e.printStackTrace();
        }
        return deadlines;
    }

    // Phương thức trợ giúp để gán màu dựa trên courseId
    // Cùng courseId sẽ có cùng màu
    private String getColorClassByCourseId(int courseId) {
        String[] colors = {"class-blue", "class-green", "class-purple", "class-orange", "class-pink"};
        // Sử dụng modulo để đảm bảo cùng courseId luôn có cùng màu
        int colorIndex = Math.abs(courseId) % colors.length;
        return colors[colorIndex];
    }
}
