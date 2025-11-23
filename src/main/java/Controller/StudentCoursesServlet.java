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
import java.util.List;

@WebServlet("/student/courses")
public class StudentCoursesServlet extends HttpServlet {

    private CourseDAO courseDAO;

    @Override
    public void init() {
        courseDAO = new CourseDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        // Security check: Ensure a student is logged in
        if (user == null || user.getRole() != User.Role.STUDENT) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        // Lấy danh sách khóa học từ DAO, ép kiểu ID người dùng từ long sang int
        List<Course> courses = courseDAO.findCoursesByStudentId((int) user.getId());

        // Đặt danh sách khóa học làm thuộc tính request
        request.setAttribute("courses", courses);

        // Chuyển tiếp yêu cầu đến trang JSP để hiển thị
        request.getRequestDispatcher("/student_courses.jsp").forward(request, response);
    }
}
