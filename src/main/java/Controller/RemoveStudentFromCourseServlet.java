package Controller;

import dao.CourseDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(name = "RemoveStudentFromCourseServlet", urlPatterns = {"/lecturer/course/students/remove"})
public class RemoveStudentFromCourseServlet extends HttpServlet {

    private final CourseDAO courseDAO = new CourseDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String courseIdStr = request.getParameter("courseId");
        String studentIdStr = request.getParameter("studentId");

        if (courseIdStr == null || studentIdStr == null) {
            response.sendRedirect(request.getContextPath() + "/lecturer/courses");
            return;
        }

        try {
            int courseId = Integer.parseInt(courseIdStr);
            int studentId = Integer.parseInt(studentIdStr);

            courseDAO.removeStudentFromCourse(courseId, studentId);

            response.sendRedirect(request.getContextPath() + "/lecturer/course/students?courseId=" + courseId);
        } catch (NumberFormatException e) {
            // Log the error and redirect
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/lecturer/courses");
        } catch (Exception e) {
            // Handle other potential exceptions from the DAO
            e.printStackTrace();
            // Redirect to an error page or back to the management page with an error message
            response.sendRedirect(request.getContextPath() + "/lecturer/course/students?courseId=" + courseIdStr + "&error=true");
        }
    }
}