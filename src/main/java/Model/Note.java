package Model;

import java.util.Date;

public class Note {
    private int id;
    private String tieuDe;
    private String noiDung;
    private int sinhVienId;
    private Date createdAt;
    private Date updatedAt;
    private int course_id;
    
    public Note(int id, String tieuDe, String noiDung, int sinhVienId, Date createdAt, Date updatedAt, int course_id) {
        this.id = id;
        this.tieuDe = tieuDe;
        this.noiDung = noiDung;
        this.sinhVienId = sinhVienId;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
        this.course_id = course_id;
    }

    // Getters and Setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getTieuDe() {
        return tieuDe;
    }

    public void setTieuDe(String tieuDe) {
        this.tieuDe = tieuDe;
    }

    public String getNoiDung() {
        return noiDung;
    }

    public void setNoiDung(String noiDung) {
        this.noiDung = noiDung;
    }

    public int getSinhVienId() {
        return sinhVienId;
    }

    public void setSinhVienId(int sinhVienId) {
        this.sinhVienId = sinhVienId;
    }

    public Date getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Date createdAt) {
        this.createdAt = createdAt;
    }

    public Date getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(Date updatedAt) {
        this.updatedAt = updatedAt;
    }

    public int getCourse_id() {
        return course_id;
    }

    public void setCourse_id(int courseID) {
        this.course_id = courseID;
    }
}
