package Controller;

import Model.Course;
import Model.Note;
import Model.User;
import dao.CourseDAO;
import dao.NoteDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

@WebServlet(name = "StudentNotesServlet", urlPatterns = "/student/notes")
public class StudentNotesServlet extends HttpServlet {

    private NoteDAO noteDAO;
    private CourseDAO courseDAO;

    @Override
    public void init() {
        noteDAO = new NoteDAO();
        courseDAO = new CourseDAO();
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null || user.getRole() != User.Role.STUDENT) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        int studentId = (int) user.getId();
        String courseIdFilter = request.getParameter("courseId");

        List<Note> notes = new ArrayList<>();
        List<Course> courses = new ArrayList<>();

        try {
            // Lấy danh sách môn học của sinh viên để hiển thị trong bộ lọc
            courses = courseDAO.findCoursesByStudentId(studentId);

            if (courseIdFilter == null || courseIdFilter.isEmpty() || "all".equals(courseIdFilter)) {
                // Lấy tất cả ghi chú
                notes = noteDAO.findNotesByStudentId(studentId);
            } else {
                // Lấy ghi chú theo môn học cụ thể
                try {
                    int courseId = Integer.parseInt(courseIdFilter);
                    notes = noteDAO.findNotesByStudentAndCourse(studentId, courseId);
                } catch (NumberFormatException e) {
                    // Nếu courseId không hợp lệ, không hiển thị ghi chú nào hoặc tất cả
                    notes = noteDAO.findNotesByStudentId(studentId);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            // Xử lý lỗi SQL, có thể chuyển hướng đến trang lỗi
            request.setAttribute("errorMessage", "Lỗi khi tải dữ liệu ghi chú.");
        }

        request.setAttribute("notes", notes);
        request.setAttribute("courses", courses); // Dùng cho dropdown filter
        request.setAttribute("selectedCourseId", courseIdFilter); // Giữ lại giá trị đã chọn

        request.getRequestDispatcher("/notes.jsp").forward(request, response);
    }
}
