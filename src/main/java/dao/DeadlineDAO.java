package dao;

import Model.DeadlineItem;
import util.DatabaseConnection; // Import đúng lớp kết nối

import java.sql.*;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;

public class DeadlineDAO { // Không kế thừa từ DBContext nữa

    public void addDeadlineItem(DeadlineItem deadlineItem) throws SQLException {
        String sql = "INSERT INTO DEADLINE_SCHEMA (title, description, deadline_time, student_id, course_id) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DatabaseConnection.getConnection(); // Sử dụng DatabaseConnection
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setString(1, deadlineItem.getTitle());
            ps.setString(2, deadlineItem.getDescription());
            ps.setTimestamp(3, Timestamp.valueOf(deadlineItem.getDeadlineTime()));
            ps.setInt(4, deadlineItem.getStudentId());
            // course_id có thể là null hoặc 0 nếu không gán cho môn học cụ thể
            if (deadlineItem.getCourseId() != 0) {
                ps.setInt(5, deadlineItem.getCourseId());
            } else {
                ps.setNull(5, Types.INTEGER);
            }

            ps.executeUpdate();

            try (ResultSet rs = ps.getGeneratedKeys()) {
                if (rs.next()) {
                    deadlineItem.setId(rs.getInt(1));
                }
            }
        }
    }

    // You might need other methods like findById, update, delete, etc.
    // For now, just add is sufficient for the current request.
}
