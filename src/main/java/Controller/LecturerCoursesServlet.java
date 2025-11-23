package Controller;

import dao.CourseDAO;
import Model.Course;
import Model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet(name = "LecturerCoursesServlet", urlPatterns = "/lecturer/courses")
public class LecturerCoursesServlet extends HttpServlet {
    private CourseDAO courseDAO;

    @Override
    public void init() {
        courseDAO = new CourseDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        // Security check: ensure user is a logged-in lecturer
        if (user == null || user.getRole() != User.Role.LECTURER) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // Fetch courses for the logged-in lecturer
        List<Course> courseList = courseDAO.getCoursesByLecturerId((int) user.getId());
        request.setAttribute("courseList", courseList);
        request.getRequestDispatcher("/lecturer_courses.jsp").forward(request, response);
    }
}