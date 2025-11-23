package dao;

import Model.Document;
import util.DatabaseConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DocumentDAO {

    public boolean addDocument(Document document) {
        String sql = "INSERT INTO DOCUMENT (ten_file, url_luu_tru, giang_vien_id, khoa_hoc_id) VALUES (?, ?, ?, ?)";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, document.getTenFile());
            ps.setString(2, document.getUrlLuuTru());
            ps.setInt(3, document.getGiangVienId());
            ps.setInt(4, document.getKhoaHocId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("Lỗi khi thêm tài liệu: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    public List<Document> getDocumentsByCourseId(int courseId) {
        List<Document> documents = new ArrayList<>();
        String sql = "SELECT id, ten_file, url_luu_tru, giang_vien_id, khoa_hoc_id, uploaded_at FROM DOCUMENT WHERE khoa_hoc_id = ? ORDER BY uploaded_at DESC";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, courseId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                int id = rs.getInt("id");
                String tenFile = rs.getString("ten_file");
                String urlLuuTru = rs.getString("url_luu_tru");
                Timestamp uploadedAt = rs.getTimestamp("uploaded_at");
                documents.add(new Document(id, tenFile, urlLuuTru, uploadedAt));
            }
        } catch (SQLException e) {
            System.err.println("Lỗi khi lấy tài liệu theo khóa học: " + e.getMessage());
            e.printStackTrace();
        }
        return documents;
    }
}