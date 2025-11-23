package Controller;

import Model.Note;
import Model.User;
import Model.Course;
import dao.NoteDAO;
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

@WebServlet(name = "NoteActionServlet",
        urlPatterns = {"/student/note/edit", "/student/note/save"})
public class NoteActionServlet extends HttpServlet {

    private NoteDAO noteDAO;
    private CourseDAO courseDAO;

    @Override
    public void init() {
        noteDAO = new NoteDAO();
        courseDAO = new CourseDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        // Chỉ cho sinh viên vào trang ghi chú
        if (user == null || user.getRole() != User.Role.STUDENT) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        int studentId = (int) user.getId();

        // Lấy danh sách môn mà sinh viên này đã đăng ký -> cho dropdown
        try {
            List<Course> courseList = courseDAO.findCoursesByStudentId(studentId);
            request.setAttribute("courseList", courseList);
        } catch (Exception e) {
            e.printStackTrace();
            // nếu lỗi thì vẫn cho vào form, chỉ là dropdown rỗng
        }

        // Nếu đi từ trang chi tiết môn: /student/note/edit?courseId=...
        Integer selectedCourseId = null;
        String courseIdParam = request.getParameter("courseId");
        if (courseIdParam != null && !courseIdParam.isBlank()) {
            try {
                selectedCourseId = Integer.parseInt(courseIdParam);
            } catch (NumberFormatException ignored) {
            }
        }
        request.setAttribute("selectedCourseId", selectedCourseId);

        String noteIdStr = request.getParameter("id");
        if (noteIdStr == null) {
            noteIdStr = request.getParameter("noteId");
        }
        
        Note note = null;

        if (noteIdStr != null && !noteIdStr.isEmpty()) {
            try {
                int noteId = Integer.parseInt(noteIdStr);
                note = noteDAO.findNoteById(noteId);

                // đảm bảo note thuộc về sinh viên hiện tại
                if (note != null && note.getSinhVienId() != studentId) {
                    note = null; // hoặc redirect 403 tuỳ bạn
                }
            } catch (NumberFormatException e) {
                // id không hợp lệ -> coi như tạo note mới
            }
        }

        request.setAttribute("note", note);
        request.getRequestDispatcher("/note_form.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null || user.getRole() != User.Role.STUDENT) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        int studentId = (int) user.getId();

        String idStr = request.getParameter("id");
        String tieuDe = request.getParameter("tieuDe");
        String noiDung = request.getParameter("noiDung");
        String courseIdStr = request.getParameter("course_id");

        // Xử lý courseId: rỗng -> ghi chú chung (0)
        int courseId = 0;
        if (courseIdStr != null && !courseIdStr.isBlank()) {
            try {
                courseId = Integer.parseInt(courseIdStr);
            } catch (NumberFormatException e) {
                courseId = 0;
            }
        }

        try {
            if (idStr == null || idStr.isEmpty()) {
                // Tạo note mới
                Note newNote = new Note(
                        0,               // id tạm, DB auto-increment
                        tieuDe,
                        noiDung,
                        studentId,
                        null,            // createdAt - để DB tự set CURRENT_TIMESTAMP
                        null,            // updatedAt
                        courseId         // courseID (0 = note chung)
                );
                noteDAO.addNote(newNote);
            } else {
                // Cập nhật note
                int noteId = Integer.parseInt(idStr);
                Note existingNote = new Note(
                        noteId,
                        tieuDe,
                        noiDung,
                        studentId,
                        null,
                        null,
                        courseId
                );
                noteDAO.updateNote(existingNote);
            }

        } catch (Exception e) {
            e.printStackTrace();
            // có thể set error message rồi forward lại form nếu muốn
        }

        // Nếu note thuộc 1 môn cụ thể -> quay lại trang chi tiết môn
        if (courseId > 0) {
            response.sendRedirect(request.getContextPath() + "/student/course_details?id=" + courseId);
        } else {
            // Note chung -> quay lại danh sách ghi chú
            response.sendRedirect(request.getContextPath() + "/student/notes");
        }
    }
}
