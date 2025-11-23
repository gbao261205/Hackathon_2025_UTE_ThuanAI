package Controller;

import Model.User;
import Model.User.Role;
import dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/admin/createUser")
public class CreateUserServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Không cho truy cập trực tiếp bằng GET, chuyển về dashboard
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

        String tenDayDu = request.getParameter("tenDayDu");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String roleStr = request.getParameter("role");

        if (tenDayDu == null || email == null || password == null || roleStr == null
                || tenDayDu.isBlank() || email.isBlank() || password.isBlank() || roleStr.isBlank()) {
            // Thiếu dữ liệu, quay lại /admin (có thể set thêm message nếu muốn)
            response.sendRedirect(request.getContextPath() + "/admin");
            return;
        }

        try {
            User newUser = new User();
            newUser.setTenDayDu(tenDayDu);
            newUser.setEmail(email);
            newUser.setMatKhau(password);           // TODO: nếu muốn thì hash mật khẩu trước khi lưu
            newUser.setRole(Role.valueOf(roleStr)); // roleStr: STUDENT/LECTURER/ADMIN

            userDAO.insertUser(newUser);

            // Sau khi tạo xong quay lại dashboard
            response.sendRedirect(request.getContextPath() + "/admin");

        } catch (IllegalArgumentException e) {
            // Role không hợp lệ
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin");
        } catch (SQLException e) {
            e.printStackTrace();
            throw new ServletException(e);
        }
    }
}
