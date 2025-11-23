package Model;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.Date; // Sử dụng java.util.Date cho startTime và endTime để tương thích với <fmt:formatDate>

public class ScheduleItem {
    private int id;
    private int courseId; // ID của môn học để gán màu nhất quán
    private String courseName;
    private String roomName;
    private Date startTime; // Kết hợp từ gio_bat_dau và ngày cụ thể
    private Date endTime;   // Kết hợp từ gio_ket_thuc và ngày cụ thể
    private String color;   // Màu sắc hiển thị trên lịch (ví dụ: "class-blue")
    private LocalDate date; // Ngày cụ thể của sự kiện trong tháng

    public ScheduleItem(int id, int courseId, String courseName, String roomName, Date startTime, Date endTime, String color, LocalDate date) {
        this.id = id;
        this.courseId = courseId;
        this.courseName = courseName;
        this.roomName = roomName;
        this.startTime = startTime;
        this.endTime = endTime;
        this.color = color;
        this.date = date;
    }

    // Getters and Setters
    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public int getCourseId() {
        return courseId;
    }

    public void setCourseId(int courseId) {
        this.courseId = courseId;
    }

    public String getCourseName() {
        return courseName;
    }

    public void setCourseName(String courseName) {
        this.courseName = courseName;
    }

    public String getRoomName() {
        return roomName;
    }

    public void setRoomName(String roomName) {
        this.roomName = roomName;
    }

    public Date getStartTime() {
        return startTime;
    }

    public void setStartTime(Date startTime) {
        this.startTime = startTime;
    }

    public Date getEndTime() {
        return endTime;
    }

    public void setEndTime(Date endTime) {
        this.endTime = endTime;
    }

    public String getColor() {
        return color;
    }

    public void setColor(String color) {
        this.color = color;
    }

    public LocalDate getDate() {
        return date;
    }

    public void setDate(LocalDate date) {
        this.date = date;
    }
}
