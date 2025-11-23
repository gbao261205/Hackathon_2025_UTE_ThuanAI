package Controller;

import Model.User;
import Model.User.Role;
import Model.Course;
import dao.UserDAO;
import dao.CourseDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/admin")
public class AdminServlet extends HttpServlet {

    private UserDAO userDAO;
    private CourseDAO courseDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        userDAO = new UserDAO();
        courseDAO = new CourseDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // Kiểm tra đăng nhập + quyền admin
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        User currentUser = (User) session.getAttribute("user");
        if (currentUser == null || currentUser.getRole() != Role.ADMIN) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        try {
            // Lấy dữ liệu
            List<User> userList = userDAO.selectAllUsers();
            List<Course> courseList = courseDAO.findAllCourses();

            // Lấy tên giảng viên cho mỗi khóa học
            for (Course course : courseList) {
                User lecturer = userDAO.selectUser(course.getGiangVienId());
                if (lecturer != null) {
                    course.setLecturerName(lecturer.getTenDayDu());
                }
            }

            int pageSize = 10;

            // --------- USER PAGINATION ---------
            int userCount = userList.size();
            int userTotalPages = (userCount + pageSize - 1) / pageSize; // làm tròn lên
            if (userTotalPages == 0) userTotalPages = 1;

            int userPage = 1;
            String userPageParam = request.getParameter("userPage");
            if (userPageParam != null) {
                try {
                    userPage = Integer.parseInt(userPageParam);
                } catch (NumberFormatException ignored) {}
            }
            if (userPage < 1) userPage = 1;
            if (userPage > userTotalPages) userPage = userTotalPages;

            // --------- COURSE PAGINATION ---------
            int courseCount = courseList.size();
            int courseTotalPages = (courseCount + pageSize - 1) / pageSize;
            if (courseTotalPages == 0) courseTotalPages = 1;

            int coursePage = 1;
            String coursePageParam = request.getParameter("coursePage");
            if (coursePageParam != null) {
                try {
                    coursePage = Integer.parseInt(coursePageParam);
                } catch (NumberFormatException ignored) {}
            }
            if (coursePage < 1) coursePage = 1;
            if (coursePage > courseTotalPages) coursePage = courseTotalPages;

            // Gửi sang JSP
            request.setAttribute("userList", userList);
            request.setAttribute("courseList", courseList);

            request.setAttribute("pageSize", pageSize);
            request.setAttribute("userPage", userPage);
            request.setAttribute("userTotalPages", userTotalPages);
            request.setAttribute("coursePage", coursePage);
            request.setAttribute("courseTotalPages", courseTotalPages);

            request.getRequestDispatcher("/adminDashBoard.jsp").forward(request, response);

        } catch (SQLException e) {
            e.printStackTrace();
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
