package Model;

import java.sql.Timestamp;

public class Document {
    private int id;
    private String tenFile;
    private String urlLuuTru;
    private int giangVienId;
    private int khoaHocId;
    private Timestamp uploadedAt;

    // Constructors
    public Document() {
    }

    public Document(int id, String tenFile, String urlLuuTru, Timestamp uploadedAt) {
        this.id = id;
        this.tenFile = tenFile;
        this.urlLuuTru = urlLuuTru;
        this.uploadedAt = uploadedAt;
    }

    // Getters and Setters
    public int getId() {
        return id;
    }
    public void setId(int id) {
        this.id = id;
    }

    public String getTenFile() {
        return tenFile;
    }

    public void setTenFile(String tenFile) {
        this.tenFile = tenFile;
    }

    public String getUrlLuuTru() {
        return urlLuuTru;
    }

    public void setUrlLuuTru(String urlLuuTru) {
        this.urlLuuTru = urlLuuTru;
    }

    public int getGiangVienId() {
        return giangVienId;
    }

    public void setGiangVienId(int giangVienId) {
        this.giangVienId = giangVienId;
    }

    public int getKhoaHocId() {
        return khoaHocId;
    }

    public void setKhoaHocId(int khoaHocId) {
        this.khoaHocId = khoaHocId;
    }

    public Timestamp getUploadedAt() {
        return uploadedAt;
    }

    public void setUploadedAt(Timestamp uploadedAt) {
        this.uploadedAt = uploadedAt;
    }
}
