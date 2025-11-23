package Controller;

import Model.Document;
import Model.User;
import dao.DocumentDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.File;
import java.io.IOException;
import java.nio.file.Paths;

@WebServlet("/lecturer/uploadFile")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024, // 1 MB
        maxFileSize = 1024 * 1024 * 50,      // 50 MB
        maxRequestSize = 1024 * 1024 * 100   // 100 MB
)
public class UploadFileServlet extends HttpServlet {

    private DocumentDAO documentDAO;

    @Override
    public void init() {
        documentDAO = new DocumentDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        // Security check
        if (user == null || user.getRole() != User.Role.LECTURER) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // Get parameters
        int courseId = Integer.parseInt(request.getParameter("courseId"));
        Part filePart = request.getPart("fileUpload");
        String fileName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();

        // Define path to save the file
        String uploadPath = getServletContext().getRealPath("") + File.separator + "uploads";
        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdir();
        }

        // Save the file on server
        String filePath = uploadPath + File.separator + fileName;
        filePart.write(filePath);

        // Create Document object to save to DB
        Document document = new Document();
        document.setTenFile(fileName);
        // The URL should be relative to the web app context
        document.setUrlLuuTru("uploads/" + fileName);
        document.setKhoaHocId(courseId);
        document.setGiangVienId((int) user.getId());

        // Add document to database
        documentDAO.addDocument(document);

        // Redirect back to the course details page to see the new file
        response.sendRedirect(request.getContextPath() + "/lecturer/course/details?id=" + courseId);
    }
}