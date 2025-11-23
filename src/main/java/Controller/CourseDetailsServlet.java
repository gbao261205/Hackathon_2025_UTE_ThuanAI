package Controller;

import Model.Course;
import Model.Document;
import Model.User;
import dao.CourseDAO;
import dao.DocumentDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.util.List;

@WebServlet("/lecturer/course/details")
public class CourseDetailsServlet extends HttpServlet {

    private CourseDAO courseDAO;
    private DocumentDAO documentDAO;

    @Override
    public void init() {
        courseDAO = new CourseDAO();
        documentDAO = new DocumentDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null || user.getRole() != User.Role.LECTURER) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        int courseId = Integer.parseInt(request.getParameter("id"));

        Course course = courseDAO.findCourseById(courseId);
        List<Document> documents = documentDAO.getDocumentsByCourseId(courseId);

        request.setAttribute("course", course);
        request.setAttribute("documentList", documents);
        request.getRequestDispatcher("/course_details.jsp").forward(request, response);
    }
}