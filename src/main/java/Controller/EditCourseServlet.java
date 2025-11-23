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

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/admin/editCourse")
public class EditCourseServlet extends HttpServlet {
    private CourseDAO courseDAO;
    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        courseDAO = new CourseDAO();
        userDAO = new UserDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            Course course = courseDAO.findCourseById(id);
            List<User> lecturers = userDAO.selectAllUsers();
            request.setAttribute("course", course);
            request.setAttribute("lecturers", lecturers);
            request.getRequestDispatcher("/edit_course.jsp").forward(request, response);
        } catch (SQLException | NumberFormatException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            String tenLop = request.getParameter("tenLop");
            String maLop = request.getParameter("maLop");
            int giangVienId = Integer.parseInt(request.getParameter("giangVienId"));
            Course course = new Course(id, tenLop, giangVienId, maLop);
            courseDAO.updateCourse(course);
            response.sendRedirect(request.getContextPath() + "/admin");
        } catch (SQLException | NumberFormatException e) {
            throw new ServletException(e);
        }
    }
}
