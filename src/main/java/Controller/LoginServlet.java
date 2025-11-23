package Controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import Model.User;
import dao.UserDAO;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String email = request.getParameter("email");
        String matKhau = request.getParameter("password");

        try {
            User user = userDAO.selectUserByEmail(email);

            if (user != null && user.getMatKhau().equals(matKhau)) {
                // Login successful
                HttpSession session = request.getSession();
                session.setAttribute("user", user);
                session.setAttribute("userId", user.getId());
                session.setAttribute("userRole", user.getRole().name().toLowerCase());

                // Redirect based on role
                String role = user.getRole().name();
                if ("ADMIN".equals(role)) {
                    response.sendRedirect(request.getContextPath() + "/admin"); // Assuming an admin dashboard
                } else if ("LECTURER".equals(role)) {
                    response.sendRedirect(request.getContextPath() + "/lecturer_dashboard.jsp"); // Assuming a lecturer dashboard
                } else if ("STUDENT".equals(role)) {
                    response.sendRedirect(request.getContextPath() + "/student_dashboard.jsp");
                } else {
                    // Default redirect if role is not recognized
                    response.sendRedirect(request.getContextPath() + "/index.jsp");
                }
            } else {
                // Invalid email or password
                request.setAttribute("errorMessage", "Invalid email or password!");
                request.getRequestDispatcher("/login.jsp").forward(request, response);
            }

        } catch (SQLException e) {
            e.printStackTrace();
            // Forward to the generic error page
            request.setAttribute("jakarta.servlet.error.exception", e);
            request.setAttribute("jakarta.servlet.error.status_code", 500);
            request.getRequestDispatcher("/errorHandler").forward(request, response);
        }
    }
}
