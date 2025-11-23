package Controller;

import Model.Course;
import Model.User;
import dao.CourseDAO;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet(name = "ManageCourseStudentsServlet", urlPatterns = "/lecturer/course/students")
public class ManageCourseStudentsServlet extends HttpServlet {

    private final CourseDAO courseDAO = new CourseDAO();

    @Override
    public void init() {
        // DAO is already initialized
    }

    /**
     * Hiển thị trang quản lý sinh viên của một khóa học.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);

        // Security check: Ensure a lecturer is logged in
        if (session == null || session.getAttribute("user") == null || !User.Role.LECTURER.equals(((User) session.getAttribute("user")).getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?error=unauthorized");
            return;
        }

        String courseIdStr = request.getParameter("courseId");
        if (courseIdStr == null || courseIdStr.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/lecturer/courses?error=invalid_course_id");
            return;
        }

        try {
            int courseId = Integer.parseInt(courseIdStr);
            Course course = courseDAO.findCourseById(courseId);
            if (course == null) {
                response.sendRedirect(request.getContextPath() + "/lecturer/courses?error=course_not_found");
                return;
            }

            List<User> studentList = courseDAO.getStudentsByCourseId(courseId);

            request.setAttribute("course", course);
            request.setAttribute("studentList", studentList);

            request.getRequestDispatcher("/lecturer/manage-students.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/lecturer/courses?error=invalid_course_id_format");
        } catch (Exception e) {
            // Log the exception for debugging
            e.printStackTrace();
            // Forward to a generic error page for the user
            throw new ServletException("Error retrieving student management data", e);
        }
    }

}