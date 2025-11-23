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

@WebServlet("/admin/editUser")
public class EditUserServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
    }

    // Hiển thị form edit
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("user") : null;

        if (currentUser == null || currentUser.getRole() != Role.ADMIN) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String idStr = request.getParameter("id");
        if (idStr == null) {
            response.sendRedirect(request.getContextPath() + "/admin");
            return;
        }

        try {
            long id = Long.parseLong(idStr);
            User userToEdit = userDAO.selectUser(id);
            if (userToEdit == null) {
                response.sendRedirect(request.getContextPath() + "/admin");
                return;
            }

            request.setAttribute("userToEdit", userToEdit);
            request.getRequestDispatcher("/edit_user.jsp").forward(request, response);

        } catch (NumberFormatException | SQLException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin");
        }
    }

    // Lưu update
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("user") : null;

        if (currentUser == null || currentUser.getRole() != Role.ADMIN) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String idStr = request.getParameter("id");
        String tenDayDu = request.getParameter("tenDayDu");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String roleStr = request.getParameter("role");

        try {
            long id = Long.parseLong(idStr);
            User user = userDAO.selectUser(id);
            if (user == null) {
                response.sendRedirect(request.getContextPath() + "/admin");
                return;
            }

            user.setTenDayDu(tenDayDu);
            user.setEmail(email);
            if (password != null && !password.isEmpty()) {
                user.setMatKhau(password);
            }
            user.setRole(Role.valueOf(roleStr));

            userDAO.updateUser(user);

        } catch (Exception e) {
            e.printStackTrace();
        }

        response.sendRedirect(request.getContextPath() + "/admin");
    }
}
