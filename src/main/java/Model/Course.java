package Model;

public class Course {
    private int id;
    private String tenLop; // Matches 'ten_lop' in DB
    private int giangVienId; // Matches 'giang_vien_id' in DB
    private String maLop;   // Matches 'ma_lop' in DB
    private String lecturerName; // Not in DB, used for display

    // Constructor updated to match the new structure
    public Course(int id, String tenLop, int giangVienId, String maLop) {
        this.id = id;
        this.tenLop = tenLop;
        this.giangVienId = giangVienId;
        this.maLop = maLop;
    }

    public Course(int id, String tenLop, String maLop, String lecturerName) {
        this.id = id;
        this.tenLop = tenLop;
        this.maLop = maLop;
        this.lecturerName = lecturerName;
    }

    public Course() {

    }

    // Getters and Setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getTenLop() {
        return tenLop;
    }

    public void setTenLop(String tenLop) {
        this.tenLop = tenLop;
    }

    public int getGiangVienId() {
        return giangVienId;
    }

    public void setGiangVienId(int giangVienId) {
        this.giangVienId = giangVienId;
    }

    public String getMaLop() {
        return maLop;
    }

    public void setMaLop(String maLop) {
        this.maLop = maLop;
    }

    public String getLecturerName() {
        return lecturerName;
    }

    public void setLecturerName(String lecturerName) {
        this.lecturerName = lecturerName;
    }
}
