package dao;

import Model.Course;
import Model.User;
import Model.User.Role;
import util.DatabaseConnection;

import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class UserDAO {

    private static final String INSERT_USER_SQL =
            "INSERT INTO USER (ten_day_du, email, mat_khau, role, created_at) VALUES (?, ?, ?, ?, ?)";

    private static final String SELECT_USER_BY_ID =
            "SELECT id, ten_day_du, email, mat_khau, role, created_at FROM USER WHERE id = ?";

    private static final String SELECT_USER_BY_EMAIL =
            "SELECT id, ten_day_du, email, mat_khau, role, created_at FROM USER WHERE email = ?";

    private static final String SELECT_ALL_USERS =
            "SELECT id, ten_day_du, email, mat_khau, role, created_at FROM USER";

    private static final String UPDATE_USER_SQL =
            "UPDATE USER SET ten_day_du = ?, email = ?, mat_khau = ?, role = ? WHERE id = ?";

    private static final String DELETE_USER_SQL =
            "DELETE FROM USER WHERE id = ?";

    // Lấy connection từ DatabaseConnection util
    private Connection getConnection() throws SQLException {
        return DatabaseConnection.getConnection();
    }

    // ====== CREATE ======
    public void insertUser(User user) throws SQLException {
        try (Connection connection = getConnection();
             PreparedStatement ps = connection.prepareStatement(INSERT_USER_SQL)) {

            ps.setString(1, user.getTenDayDu());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getMatKhau());
            ps.setString(4, user.getRole().name());

            LocalDateTime created = user.getCreatedAt() != null
                    ? user.getCreatedAt()
                    : LocalDateTime.now();
            ps.setTimestamp(5, Timestamp.valueOf(created));

            ps.executeUpdate();
        }
    }

    // ====== READ (by id) ======
    public User selectUser(long id) throws SQLException {
        User user = null;
        try (Connection connection = getConnection();
             PreparedStatement ps = connection.prepareStatement(SELECT_USER_BY_ID)) {

            ps.setLong(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    user = mapResultSetToUser(rs);
                }
            }
        }
        return user;
    }

    // ====== READ (by email) ======
    public User selectUserByEmail(String email) throws SQLException {
        User user = null;
        try (Connection connection = getConnection();
             PreparedStatement ps = connection.prepareStatement(SELECT_USER_BY_EMAIL)) {

            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    user = mapResultSetToUser(rs);
                }
            }
        }
        return user;
    }

    // ====== READ (all) ======
    public List<User> selectAllUsers() throws SQLException {
        List<User> users = new ArrayList<>();
        try (Connection connection = getConnection();
             PreparedStatement ps = connection.prepareStatement(SELECT_ALL_USERS);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                users.add(mapResultSetToUser(rs));
            }
        }
        return users;
    }

    // ====== UPDATE ======
    public boolean updateUser(User user) throws SQLException {
        boolean rowUpdated;
        try (Connection connection = getConnection();
             PreparedStatement ps = connection.prepareStatement(UPDATE_USER_SQL)) {

            ps.setString(1, user.getTenDayDu());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getMatKhau());
            ps.setString(4, user.getRole().name());
            ps.setLong(5, user.getId());

            rowUpdated = ps.executeUpdate() > 0;
        }
        return rowUpdated;
    }

    // ====== DELETE ======
    public boolean deleteUser(long id) throws SQLException {
        Connection connection = null;
        try {
            connection = getConnection();
            connection.setAutoCommit(false);

            // Find all courses taught by this user (if they are a lecturer)
            String selectCoursesSql = "SELECT id FROM COURSE WHERE giang_vien_id = ?";
            List<Integer> courseIds = new ArrayList<>();
            try (PreparedStatement ps = connection.prepareStatement(selectCoursesSql)) {
                ps.setLong(1, id);
                try (ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        courseIds.add(rs.getInt("id"));
                    }
                }
            }

            // For each course, delete related notes and student enrollments
            for (int courseId : courseIds) {
                String deleteNotesSql = "DELETE FROM NOTE WHERE course_id = ?";
                try (PreparedStatement ps = connection.prepareStatement(deleteNotesSql)) {
                    ps.setInt(1, courseId);
                    ps.executeUpdate();
                }

                String deleteStudentCoursesSql = "DELETE FROM STUDENT_COURSE WHERE khoa_hoc_id = ?";
                try (PreparedStatement ps = connection.prepareStatement(deleteStudentCoursesSql)) {
                    ps.setInt(1, courseId);
                    ps.executeUpdate();
                }
            }

            // Delete the courses taught by the user
            String deleteCoursesSql = "DELETE FROM COURSE WHERE giang_vien_id = ?";
            try (PreparedStatement ps = connection.prepareStatement(deleteCoursesSql)) {
                ps.setLong(1, id);
                ps.executeUpdate();
            }

            // Delete all notes created by this user
            String deleteNotesSql = "DELETE FROM NOTE WHERE sinh_vien_id = ?";
            try (PreparedStatement ps = connection.prepareStatement(deleteNotesSql)) {
                ps.setLong(1, id);
                ps.executeUpdate();
            }

            // Delete all course enrollments for this user
            String deleteStudentCoursesSql = "DELETE FROM STUDENT_COURSE WHERE sinh_vien_id = ?";
            try (PreparedStatement ps = connection.prepareStatement(deleteStudentCoursesSql)) {
                ps.setLong(1, id);
                ps.executeUpdate();
            }

            // Finally, delete the user
            try (PreparedStatement ps = connection.prepareStatement(DELETE_USER_SQL)) {
                ps.setLong(1, id);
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

    // ====== Helper: map ResultSet -> User ======
    private User mapResultSetToUser(ResultSet rs) throws SQLException {
        long id = rs.getLong("id");
        String tenDayDu = rs.getString("ten_day_du");
        String email = rs.getString("email");
        String matKhau = rs.getString("mat_khau");
        String roleStr = rs.getString("role");
        Timestamp createdTs = rs.getTimestamp("created_at");

        User user = new User();
        user.setId(id);
        user.setTenDayDu(tenDayDu);
        user.setEmail(email);
        user.setMatKhau(matKhau);
        user.setRole(Role.valueOf(roleStr));
        if (createdTs != null) {
            user.setCreatedAt(createdTs.toLocalDateTime());
        }

        return user;
    }
    // ====== COUNT (all users) ======
    public int countUsers() throws SQLException {
        int count = 0;
        String sql = "SELECT COUNT(*) FROM USER";

        try (Connection connection = getConnection();
             PreparedStatement ps = connection.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                count = rs.getInt(1); // cột COUNT(*)
            }
        }
        return count;
    }

    // ====== READ (paginated) ======
    public List<User> selectUsersPaginated(int page, int pageSize) throws SQLException {
        List<User> users = new ArrayList<>();

        if (page < 1) {
            page = 1;
        }
        int offset = (page - 1) * pageSize;

        String sql = "SELECT id, ten_day_du, email, mat_khau, role, created_at " +
                "FROM USER " +
                "ORDER BY created_at DESC " +
                "LIMIT ? OFFSET ?";

        try (Connection connection = getConnection();
             PreparedStatement ps = connection.prepareStatement(sql)) {

            ps.setInt(1, pageSize);
            ps.setInt(2, offset);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    users.add(mapResultSetToUser(rs));
                }
            }
        }

        return users;
    }


}
