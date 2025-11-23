package Controller;

import Model.Course;
import Model.Document;
import Model.Note;
import Model.User;
import dao.CourseDAO;
import dao.DocumentDAO;
import dao.NoteDAO;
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

@WebServlet("/student/course_details")
public class StudentCourseDetailsServlet extends HttpServlet {

    private CourseDAO courseDAO;
    private DocumentDAO documentDAO;
    private UserDAO userDAO;
    private NoteDAO noteDAO;   // ✅ thêm NoteDAO

    @Override
    public void init() {
        courseDAO = new CourseDAO();
        documentDAO = new DocumentDAO();
        userDAO = new UserDAO();
        noteDAO = new NoteDAO();   // ✅ khởi tạo
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User student = (session != null) ? (User) session.getAttribute("user") : null;

        // Security check: ensure user is a logged-in student
        if (student == null || student.getRole() != User.Role.STUDENT) {
            // Nên dùng servlet login thay vì login.jsp nếu bạn đã có LoginServlet
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        try {
            String idParam = request.getParameter("id");
            if (idParam == null) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Thiếu tham số id khóa học.");
                return;
            }

            int courseId = Integer.parseInt(idParam);

            // ========== LẤY THÔNG TIN KHÓA HỌC ==========
            Course course = courseDAO.findCourseById(courseId);
            if (course == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy khóa học.");
                return;
            }

            // Lấy tên giảng viên
            User lecturer = userDAO.selectUser(course.getGiangVienId());
            if (lecturer != null) {
                course.setLecturerName(lecturer.getTenDayDu());
            }
            request.setAttribute("course", course);

            // (Nếu bạn có mô tả khoá học ở đâu đó thì set, còn không có thể để chuỗi trống)
            request.setAttribute("courseDescription", "");

            // ========== LẤY TÀI LIỆU ==========
            List<Document> documents = documentDAO.getDocumentsByCourseId(courseId);
            request.setAttribute("documents", documents);

            // ========== LẤY GHI CHÚ CHO MÔN NÀY ==========
            // Dùng hàm đã viết trong NoteDAO: findNotesByStudentAndCourse(sinhVienId, courseId)
            List<Note> courseNotes =
                    noteDAO.findNotesByStudentAndCourse((int) student.getId(), courseId);
            request.setAttribute("courseNotes", courseNotes);

            // Forward đúng tên file JSP của bạn
            request.getRequestDispatcher("/student_courses_details.jsp")
                    .forward(request, response);

        } catch (NumberFormatException e) {
            // Handle invalid course ID format
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Course ID không hợp lệ.");
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }
}
