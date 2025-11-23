package dao;

import Model.Course;
import Model.User;
import util.DatabaseConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class CourseDAO {

    /**
     * Tìm tất cả các khóa học mà một sinh viên đã đăng ký.
     * @param studentId ID của sinh viên.
     * @return Danh sách các đối tượng Course.
     */
    public List<Course> findCoursesByStudentId(int studentId) {
        List<Course> courses = new ArrayList<>();
        String sql = "SELECT c.id, c.ten_lop, c.ma_lop, c.giang_vien_id " +
                     "FROM STUDENT_COURSE sc " +
                     "JOIN COURSE c ON sc.khoa_hoc_id = c.id " +
                     "WHERE sc.sinh_vien_id = ?";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, studentId);
            ResultSet rs = pstmt.executeQuery();

            while (rs.next()) {
                int id = rs.getInt("id");
                String tenLop = rs.getString("ten_lop");
                String maLop = rs.getString("ma_lop");
                int giangVienId = rs.getInt("giang_vien_id");

                courses.add(new Course(id, tenLop, giangVienId, maLop));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return courses;
    }

    /**
     * Tìm một khóa học cụ thể bằng ID của nó.
     * @param courseId ID của khóa học.
     * @return một đối tượng Course hoặc null nếu không tìm thấy.
     */
    public Course findCourseById(int courseId) {
        Course course = null;
        String sql = "SELECT c.id, c.ten_lop, c.ma_lop, c.giang_vien_id " +
                     "FROM COURSE c " +
                     "WHERE c.id = ?";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, courseId);
            ResultSet rs = pstmt.executeQuery();

            if (rs.next()) {
                int id = rs.getInt("id");
                String tenLop = rs.getString("ten_lop");
                String maLop = rs.getString("ma_lop");
                int giangVienId = rs.getInt("giang_vien_id");

                course = new Course(id, tenLop, giangVienId, maLop);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return course;
    }
    /**
     * Lấy tất cả các khóa học trong hệ thống.
     * @return danh sách Course.
     */
    public List<Course> findAllCourses() {
        List<Course> courses = new ArrayList<>();
        String sql = "SELECT c.id, c.ten_lop, c.ma_lop, c.giang_vien_id " +
                     "FROM COURSE c";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {

            while (rs.next()) {
                int id = rs.getInt("id");
                String tenLop = rs.getString("ten_lop");
                String maLop = rs.getString("ma_lop");
                int giangVienId = rs.getInt("giang_vien_id");

                courses.add(new Course(id, tenLop, giangVienId, maLop));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return courses;
    }

    public boolean addCourse(Course course) {
        String sql = "INSERT INTO COURSE (ten_lop, giang_vien_id, ma_lop) VALUES (?, ?, ?)";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, course.getTenLop());
            ps.setInt(2, course.getGiangVienId());
            ps.setString(3, course.getMaLop());

            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Lỗi khi thêm khóa học: " + e.getMessage());
            e.printStackTrace();
            return false;
        }

    }

    public List<Course> getCoursesByLecturerId(int lecturerId) {
        List<Course> courses = new ArrayList<>();
        String sql = "SELECT * FROM COURSE WHERE giang_vien_id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, lecturerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    courses.add(mapResultSetToCourse(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi khi lấy khóa học theo ID giảng viên: " + e.getMessage());
            e.printStackTrace();
        }
        return courses;
    }

    public boolean addStudentToCourse(int courseId, int studentId) {
        String sql = "INSERT INTO STUDENT_COURSE (khoa_hoc_id, sinh_vien_id, ngay_tham_gia) VALUES (?, ?, NOW())";
        // Sử dụng try-with-resources để đảm bảo kết nối luôn được đóng
        try (Connection conn = DatabaseConnection.getConnection()) {
            // Tắt auto-commit để quản lý transaction thủ công
            conn.setAutoCommit(false);

            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, courseId);
                ps.setInt(2, studentId);
                int result = ps.executeUpdate();

                // Commit transaction để lưu thay đổi vào DB
                conn.commit();
                return result > 0;
            } catch (SQLException e) {
                // Nếu có lỗi, hoàn tác lại transaction
                conn.rollback();
                System.err.println("Lỗi khi thêm sinh viên, đã rollback transaction: " + e.getMessage());
                e.printStackTrace();
                return false;
            }
        } catch (SQLException e) {
            System.err.println("Lỗi khi thêm sinh viên vào khóa học: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    public List<User> getStudentsByCourseId(int courseId) {
        List<User> students = new ArrayList<>();
        String sql = "SELECT u.* FROM USER u JOIN STUDENT_COURSE sc ON u.id = sc.sinh_vien_id WHERE sc.khoa_hoc_id = ? AND u.role = 'STUDENT'";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, courseId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    students.add(mapResultSetToUser(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("Lỗi khi lấy danh sách sinh viên theo khóa học: " + e.getMessage());
            e.printStackTrace();
        }
        return students;
    }



    public boolean removeStudentFromCourse(int courseId, int studentId) {
        String sql = "DELETE FROM STUDENT_COURSE WHERE khoa_hoc_id = ? AND sinh_vien_id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, courseId);
            ps.setInt(2, studentId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Lỗi khi xóa sinh viên khỏi khóa học: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }


    private Course mapResultSetToCourse(ResultSet rs) throws SQLException {
        Course course = new Course();
        course.setId(rs.getInt("id"));
        course.setTenLop(rs.getString("ten_lop"));
        course.setGiangVienId(rs.getInt("giang_vien_id"));
        course.setMaLop(rs.getString("ma_lop"));
        return course;
    }

    private User mapResultSetToUser(ResultSet rs) throws SQLException {
        User user = new User();
        user.setId(rs.getLong("id"));
        user.setTenDayDu(rs.getString("ten_day_du"));
        user.setEmail(rs.getString("email"));
        // Assuming 'mat_khau' is not needed for display, or can be set to null/empty
        // user.setMatKhau(rs.getString("mat_khau"));
        user.setRole(User.Role.valueOf(rs.getString("role").toUpperCase()));
        // Assuming 'created_at' column exists and is a TIMESTAMP
        // user.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
        return user;
    }

    public boolean updateCourse(Course course) throws SQLException {
        String sql = "UPDATE COURSE SET ten_lop = ?, ma_lop = ?, giang_vien_id = ? WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, course.getTenLop());
            ps.setString(2, course.getMaLop());
            ps.setInt(3, course.getGiangVienId());
            ps.setInt(4, course.getId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean deleteCourse(int id) throws SQLException {
        Connection connection = null;
        try {
            connection = DatabaseConnection.getConnection();
            connection.setAutoCommit(false);

            // Xóa các ghi chú liên quan
            String deleteNotesSql = "DELETE FROM NOTE WHERE course_id = ?";
            try (PreparedStatement ps = connection.prepareStatement(deleteNotesSql)) {
                ps.setInt(1, id);
                ps.executeUpdate();
            }

            // Xóa các bản ghi trong STUDENT_COURSE
            String deleteStudentCoursesSql = "DELETE FROM STUDENT_COURSE WHERE khoa_hoc_id = ?";
            try (PreparedStatement ps = connection.prepareStatement(deleteStudentCoursesSql)) {
                ps.setInt(1, id);
                ps.executeUpdate();
            }

            // Xóa khóa học
            String deleteCourseSql = "DELETE FROM COURSE WHERE id = ?";
            try (PreparedStatement ps = connection.prepareStatement(deleteCourseSql)) {
                ps.setInt(1, id);
                int affectedRows = ps.executeUpdate();
                connection.commit();
                return affectedRows > 0;
            }

        } catch (SQLException e) {
            if (connection != null) {
                connection.rollback();
            }
            throw e;
        } finally {
            if (connection != null) {
                connection.setAutoCommit(true);
                connection.close();
            }
        }
    }
}
