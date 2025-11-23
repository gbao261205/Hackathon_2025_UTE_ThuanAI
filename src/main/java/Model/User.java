package Model;

import java.time.LocalDateTime;

public class User {

    private long id;
    private String tenDayDu;
    private String email;
    private String matKhau;
    private Role role;
    private LocalDateTime createdAt;

    // ===== Enum role giống enum trong DB =====
    public enum Role {
        STUDENT,
        LECTURER,
        ADMIN
    }

    // ===== Constructors =====
    public User() {
    }

    public User(long id, String tenDayDu, String email, String matKhau, Role role, LocalDateTime createdAt) {
        this.id = id;
        this.tenDayDu = tenDayDu;
        this.email = email;
        this.matKhau = matKhau;
        this.role = role;
        this.createdAt = createdAt;
    }

    public User(String tenDayDu, String email, String matKhau, Role role) {
        this.tenDayDu = tenDayDu;
        this.email = email;
        this.matKhau = matKhau;
        this.role = role;
    }

    // ===== Getters & Setters =====
    public long getId() {
        return id;
    }

    public void setId(long id) {
        this.id = id;
    }

    public String getTenDayDu() {
        return tenDayDu;
    }

    public void setTenDayDu(String tenDayDu) {
        this.tenDayDu = tenDayDu;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getMatKhau() {
        return matKhau;
    }

    public void setMatKhau(String matKhau) {
        this.matKhau = matKhau;
    }

    public Role getRole() {
        return role;
    }

    public void setRole(Role role) {
        this.role = role;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    // (optional) toString để debug
    @Override
    public String toString() {
        return "User{" +
                "id=" + id +
                ", tenDayDu='" + tenDayDu + '\'' +
                ", email='" + email + '\'' +
                ", role=" + role +
                ", createdAt=" + createdAt +
                '}';
    }
}
