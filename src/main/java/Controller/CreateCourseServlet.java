package Controller;

import Model.User;
import Model.User.Role;
import util.DatabaseConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

@WebServlet("/admin/createCourse")
public class CreateCourseServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Không cho truy cập trực tiếp bằng GET
        response.sendRedirect(request.getContextPath() + "/admin");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // Kiểm tra quyền ADMIN
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        User currentUser = (User) session.getAttribute("user");
        if (currentUser == null || currentUser.getRole() != Role.ADMIN) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String tenLop = request.getParameter("tenLop");
        String maLop = request.getParameter("maLop");
        String giangVienIdStr = request.getParameter("giangVienId");

        if (tenLop == null || maLop == null || giangVienIdStr == null
                || tenLop.isBlank() || maLop.isBlank() || giangVienIdStr.isBlank()) {
            response.sendRedirect(request.getContextPath() + "/admin");
            return;
        }

        try {
            int giangVienId = Integer.parseInt(giangVienIdStr);

            String sql = "INSERT INTO COURSE (ten_lop, giang_vien_id, ma_lop) VALUES (?, ?, ?)";

            try (Connection conn = DatabaseConnection.getConnection();
                 PreparedStatement pstmt = conn.prepareStatement(sql)) {

                pstmt.setString(1, tenLop);
                pstmt.setInt(2, giangVienId);
                pstmt.setString(3, maLop);

                pstmt.executeUpdate();
            }

            // Tạo khóa học xong quay lại dashboard
            response.sendRedirect(request.getContextPath() + "/admin");

        } catch (NumberFormatException e) {
            // giangVienId không phải số
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin");
        } catch (SQLException e) {
            e.printStackTrace();
            throw new ServletException(e);
        }
    }
}
