package Controller;

import Model.Note;
import Model.User;
import dao.NoteDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet(name = "DeleteNoteServlet", urlPatterns = "/student/note/delete")
public class DeleteNoteServlet extends HttpServlet {

    private NoteDAO noteDAO;

    @Override
    public void init() {
        noteDAO = new NoteDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null || user.getRole() != User.Role.STUDENT) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String noteIdStr = request.getParameter("id");
        if (noteIdStr != null && !noteIdStr.isEmpty()) {
            try {
                int noteId = Integer.parseInt(noteIdStr);
                int studentId = (int) user.getId();

                // Security check: Make sure the note belongs to the current user
                Note note = noteDAO.findNoteById(noteId);
                if (note != null && note.getSinhVienId() == studentId) {
                    noteDAO.deleteNote(noteId);
                } else {
                    // Log this attempt or handle it gracefully
                    System.out.println("Attempt to delete note not belonging to user. UserID: " + studentId + ", NoteID: " + noteId);
                }
            } catch (NumberFormatException e) {
                // Handle invalid ID
                e.printStackTrace();
            }
        }
        response.sendRedirect(request.getContextPath() + "/student/notes");
    }
}
