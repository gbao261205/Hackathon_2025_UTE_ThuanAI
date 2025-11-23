package Controller;

import Model.Course;
import Model.User;
import dao.CourseDAO;
import dao.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/lecturer/course/addStudent")
public class AddStudentToCourseServlet extends HttpServlet {

    private UserDAO userDAO;
    private CourseDAO courseDAO;

    @Override
    public void init() {
        userDAO = new UserDAO();
        courseDAO = new CourseDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);

        // Security check
        if (session == null || session.getAttribute("user") == null || !User.Role.LECTURER.equals(((User)session.getAttribute("user")).getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            int courseId = Integer.parseInt(request.getParameter("courseId"));

            // Fetch course details and list of students
            Course course = courseDAO.findCourseById(courseId);
            List<User> studentList = courseDAO.getStudentsByCourseId(courseId);

            request.setAttribute("course", course);
            request.setAttribute("studentList", studentList);
            request.getRequestDispatcher("/add_student_to_course.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/lecturer/courses");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);

        // Security check
        if (session == null || session.getAttribute("user") == null || !User.Role.LECTURER.equals(((User)session.getAttribute("user")).getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String studentEmail = request.getParameter("studentEmail");
        String courseIdStr = request.getParameter("courseId");
        int courseId = Integer.parseInt(courseIdStr);

        try {
            // Find student by email
            User student = userDAO.selectUserByEmail(studentEmail);

            if (student != null && User.Role.STUDENT.equals(student.getRole())) {
                // Add student to the course
                courseDAO.addStudentToCourse(courseId, (int) student.getId());
            } else {
                // Handle case where email does not exist or user is not a student
                session.setAttribute("errorMessage", "Không tìm thấy sinh viên với email này hoặc người dùng không phải là sinh viên.");
            }
        } catch (SQLException e) {
            throw new ServletException("Database error while adding student to course", e);
        }

        // Redirect back to the student management page to show the updated list
        response.sendRedirect(request.getContextPath() + "/lecturer/course/addStudent?courseId=" + courseId);
    }
}