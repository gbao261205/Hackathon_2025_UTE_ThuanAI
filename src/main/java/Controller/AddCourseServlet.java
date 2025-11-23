package Controller;

import Model.Course;
import Model.User;
import dao.CourseDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet(name = "AddCourseServlet", urlPatterns = {"/lecturer/course/add"})
public class AddCourseServlet extends HttpServlet {

    private final CourseDAO courseDAO = new CourseDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/add_courses.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);

        // Security check: Ensure a lecturer is logged in
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");
        if (!User.Role.LECTURER.equals(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=unauthorized");
            return;
        }

        // Get form data
        String tenLop = request.getParameter("courseName");
        String maLop = request.getParameter("courseCode");

        // Basic validation
        if (tenLop == null || tenLop.trim().isEmpty() || maLop == null || maLop.trim().isEmpty()) {
            request.setAttribute("errorMessage", "Vui lòng điền đầy đủ thông tin.");
            try {
                request.getRequestDispatcher("/add_courses.jsp").forward(request, response);
            } catch (ServletException e) {
                // Log the exception or handle it appropriately
                response.sendRedirect(request.getContextPath() + "/lecturer/courses?error=forward_failed");
            }
            return;
        }

        // Create a new Course object
        Course newCourse = new Course();
        newCourse.setTenLop(tenLop);
        newCourse.setMaLop(maLop);
        newCourse.setGiangVienId((int) user.getId());

        // Add the course to the database
        try {
            courseDAO.addCourse(newCourse);
            response.sendRedirect(request.getContextPath() + "/lecturer/courses?success=course_added");
        } catch (Exception e) {
            // Log the exception or handle it appropriately
            request.setAttribute("errorMessage", "Lỗi khi thêm khóa học: " + e.getMessage());
            try {
                request.getRequestDispatcher("/add_courses.jsp").forward(request, response);
            } catch (ServletException se) {
                // Log the exception or handle it appropriately
                response.sendRedirect(request.getContextPath() + "/lecturer/courses?error=add_failed_and_forward_failed");
            }
        }
    }
}