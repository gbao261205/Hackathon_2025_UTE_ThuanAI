package dao;

import Model.Note;
import util.DatabaseConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class NoteDAO {

    public List<Note> findNotesByStudentId(int studentId) {
        List<Note> notes = new ArrayList<>();
        String sql = "SELECT id, tieu_de, noi_dung, sinh_vien_id, created_at, updated_at, course_id " +
                "FROM NOTE WHERE sinh_vien_id = ? ORDER BY updated_at DESC";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            pstmt.setInt(1, studentId);
            ResultSet rs = pstmt.executeQuery();

            while (rs.next()) {
                notes.add(mapResultSetToNote(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return notes;
    }

    public Note findNoteById(int noteId) {
        Note note = null;
        String sql = "SELECT * FROM NOTE WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, noteId);
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                note = mapResultSetToNote(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return note;
    }

    public boolean addNote(Note note) {
        String sql = "INSERT INTO NOTE (tieu_de, noi_dung, sinh_vien_id, course_id) VALUES (?, ?, ?, ?)";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, note.getTieuDe());
            pstmt.setString(2, note.getNoiDung());
            pstmt.setInt(3, note.getSinhVienId());
            if (note.getCourse_id() != 0) {
                pstmt.setInt(4, note.getCourse_id());
            } else {
                pstmt.setNull(4, Types.INTEGER);
            }
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean updateNote(Note note) {
        String sql = "UPDATE NOTE SET tieu_de = ?, noi_dung = ?, updated_at = CURRENT_TIMESTAMP, course_id = ? WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, note.getTieuDe());
            pstmt.setString(2, note.getNoiDung());
            if (note.getCourse_id() != 0) {
                pstmt.setInt(3, note.getCourse_id());
            } else {
                pstmt.setNull(3, Types.INTEGER);
            }
            pstmt.setInt(4, note.getId());
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean deleteNote(int noteId) {
        String sql = "DELETE FROM NOTE WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, noteId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    private Note mapResultSetToNote(ResultSet rs) throws SQLException {
        return new Note(
                rs.getInt("id"),
                rs.getString("tieu_de"),
                rs.getString("noi_dung"),
                rs.getInt("sinh_vien_id"),
                rs.getTimestamp("created_at"),
                rs.getTimestamp("updated_at"),
                rs.getInt("course_id")
        );
    }

    // ================== 1) Note theo môn cụ thể ==================
    /**
     * Lấy danh sách note của một sinh viên cho một môn học cụ thể.
     * Tương ứng: WHERE sinh_vien_id = ? AND course_id = ?
     */
    public List<Note> findNotesByStudentAndCourse(int sinhVienId, int courseId) throws SQLException {
        List<Note> notes = new ArrayList<>();

        String sql = "SELECT id, tieu_de, noi_dung, sinh_vien_id, course_id, " +
                "       created_at, updated_at " +
                "FROM NOTE " +
                "WHERE sinh_vien_id = ? AND course_id = ? " +
                "ORDER BY created_at DESC";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, sinhVienId);
            ps.setInt(2, courseId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int id = rs.getInt("id");
                    String tieuDe = rs.getString("tieu_de");
                    String noiDung = rs.getString("noi_dung");
                    int svId = rs.getInt("sinh_vien_id");
                    int cId = rs.getInt("course_id");

                    Timestamp createdTs = rs.getTimestamp("created_at");
                    Timestamp updatedTs = rs.getTimestamp("updated_at");

                    Date createdAt = createdTs != null ? new Date(createdTs.getTime()) : null;
                    Date updatedAt = updatedTs != null ? new Date(updatedTs.getTime()) : null;

                    Note note = new Note(id, tieuDe, noiDung, svId, createdAt, updatedAt, cId);
                    notes.add(note);
                }
            }
        }

        return notes;
    }

    // ================== 2) Note chung (không gán môn) ==================
    /**
     * Lấy danh sách note CHUNG của một sinh viên (không gắn với môn nào).
     * Tương ứng: WHERE sinh_vien_id = ? AND course_id IS NULL
     */
    public List<Note> findCommonNotesByStudent(int sinhVienId) throws SQLException {
        List<Note> notes = new ArrayList<>();

        String sql = "SELECT id, tieu_de, noi_dung, sinh_vien_id, course_id, " +
                "       created_at, updated_at " +
                "FROM NOTE " +
                "WHERE sinh_vien_id = ? AND course_id IS NULL " +
                "ORDER BY created_at DESC";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, sinhVienId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int id = rs.getInt("id");
                    String tieuDe = rs.getString("tieu_de");
                    String noiDung = rs.getString("noi_dung");
                    int svId = rs.getInt("sinh_vien_id");

                    // course_id IS NULL → mình cho courseID = 0 trong object
                    int cId = rs.getInt("course_id");
                    if (rs.wasNull()) {
                        cId = 0;
                    }

                    Timestamp createdTs = rs.getTimestamp("created_at");
                    Timestamp updatedTs = rs.getTimestamp("updated_at");

                    Date createdAt = createdTs != null ? new Date(createdTs.getTime()) : null;
                    Date updatedAt = updatedTs != null ? new Date(updatedTs.getTime()) : null;

                    Note note = new Note(id, tieuDe, noiDung, svId, createdAt, updatedAt, cId);
                    notes.add(note);
                }
            }
        }

        return notes;
    }
}
