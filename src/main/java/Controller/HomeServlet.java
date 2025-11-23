package Controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet(name = "HomeServlet", urlPatterns = {"", "/home"})
public class HomeServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);

        if (session != null) {
            // Lấy vai trò từ session, sử dụng key "userRole"
            String userRole = (String) session.getAttribute("userRole");
            if ("student".equals(userRole)) {
                response.sendRedirect(request.getContextPath() + "/student_dashboard.jsp");
                return;
            }
            // Có thể thêm các vai trò khác ở đây
            // else if ("lecturer".equals(userRole)) {
            //     response.sendRedirect(request.getContextPath() + "/lecturer_dashboard.jsp");
            //     return;
            // }
            // else if ("admin".equals(userRole)) {
            //     response.sendRedirect(request.getContextPath() + "/admin_dashboard.jsp");
            //     return;
            // }
        }

        request.getRequestDispatcher("/home.jsp").forward(request, response);
    }
}
