package Model;

import java.time.LocalDateTime; // Sử dụng LocalDateTime

public class DeadlineItem {
    private int id;
    private String title;
    private String description;
    private LocalDateTime deadlineTime; // Đổi từ Date deadlineDate sang LocalDateTime deadlineTime
    private int studentId; // Thêm studentId
    private int courseId; // Thêm courseId

    // Constructor mặc định
    public DeadlineItem() {
    }

    // Constructor với các trường cần thiết (không có ID)
    public DeadlineItem(String title, String description, LocalDateTime deadlineTime, int studentId, int courseId) {
        this.title = title;
        this.description = description;
        this.deadlineTime = deadlineTime;
        this.studentId = studentId;
        this.courseId = courseId;
    }

    // Constructor đầy đủ
    public DeadlineItem(int id, String title, String description, LocalDateTime deadlineTime, int studentId, int courseId) {
        this.id = id;
        this.title = title;
        this.description = description;
        this.deadlineTime = deadlineTime;
        this.studentId = studentId;
        this.courseId = courseId;
    }

    // Getters and Setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public LocalDateTime getDeadlineTime() { // Đổi tên getter
        return deadlineTime;
    }

    public void setDeadlineTime(LocalDateTime deadlineTime) { // Đổi tên setter
        this.deadlineTime = deadlineTime;
    }

    public int getStudentId() {
        return studentId;
    }

    public void setStudentId(int studentId) {
        this.studentId = studentId;
    }

    public int getCourseId() {
        return courseId;
    }

    public void setCourseId(int courseId) {
        this.courseId = courseId;
    }
}
