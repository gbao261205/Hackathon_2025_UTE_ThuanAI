<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="Model.User" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<%-- Security Check --%>
<%
    User user = (User) session.getAttribute("user");
    // Safe check for user role to prevent NullPointerException
    if (user == null || !User.Role.LECTURER.equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Khóa học</title>
    <!-- Font Awesome for icons -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <style>
        :root {
            --primary-color: #007bff;
            --secondary-color: #6c757d;
            --success-color: #28a745;
            --light-bg: #f8f9fa;
            --white: #fff;
            --border-color: #dee2e6;
            --shadow: 0 4px 8px rgba(0,0,0,0.1);
        }
        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
            background-color: var(--light-bg);
            color: #333;
            margin: 0;
        }
        .container {
            max-width: 1200px;
            margin: 20px auto;
            padding: 20px;
        }
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding-bottom: 20px;
            border-bottom: 1px solid var(--border-color);
            margin-bottom: 20px;
        }
        .header h1 {
            color: var(--primary-color);
            margin: 0;
        }
        .user-info {
            display: flex;
            align-items: center;
        }
        .user-info span {
            margin-right: 15px;
        }
        .btn {
            padding: 10px 15px;
            border: none;
            border-radius: 5px;
            color: var(--white);
            cursor: pointer;
            text-decoration: none;
            font-size: 14px;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }
        .btn-primary { background-color: var(--primary-color); }
        .btn-primary:hover { background-color: #0056b3; }
        .btn-logout { background-color: var(--secondary-color); }
        .btn-logout:hover { background-color: #5a6268; }

        .toolbar {
            margin-bottom: 20px;
        }
        .course-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            gap: 20px;
        }
        .course-card {
            background: var(--white);
            border-radius: 8px;
            box-shadow: var(--shadow);
            overflow: hidden;
            display: flex;
            flex-direction: column;
        }
        .card-header {
            background-color: var(--primary-color);
            color: var(--white);
            padding: 15px;
        }
        .card-header h3 { margin: 0; font-size: 1.2em; }
        .card-header span { font-size: 0.9em; opacity: 0.8; }
        .card-body {
            padding: 15px;
            flex-grow: 1;
        }
        .card-actions {
            padding: 15px;
            background-color: var(--light-bg);
            border-top: 1px solid var(--border-color);
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }
        .action-btn {
            background: none;
            border: 1px solid var(--border-color);
            color: var(--secondary-color);
            padding: 8px 12px;
            border-radius: 5px;
            cursor: pointer;
            font-size: 13px;
        }
        .action-btn:hover { background-color: #e9ecef; }
        .no-courses {
            text-align: center;
            padding: 40px;
            background: var(--white);
            border-radius: 8px;
            box-shadow: var(--shadow);
        }

        /* Modal Styles */
        .modal {
            display: none;
            position: fixed;
            z-index: 1000;
            left: 0; top: 0;
            width: 100%; height: 100%;
            background-color: rgba(0,0,0,0.5);
            justify-content: center;
            align-items: center;
        }
        .modal-content {
            background: var(--white);
            padding: 25px;
            border-radius: 8px;
            width: 90%;
            max-width: 500px;
            position: relative;
        }
        .modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px solid var(--border-color);
            padding-bottom: 10px;
            margin-bottom: 20px;
        }
        .close-btn {
            font-size: 24px;
            font-weight: bold;
            cursor: pointer;
        }
        .form-group {
            margin-bottom: 15px;
        }
        .form-group label {
            display: block;
            margin-bottom: 5px;
            font-weight: bold;
        }
        .form-group input, .form-group textarea {
            width: 100%;
            padding: 10px;
            border: 1px solid var(--border-color);
            border-radius: 5px;
            box-sizing: border-box;
        }
    </style>
</head>
<body>

<%@ include file="header/navbar.jsp" %>

<div class="container">
    <div class="header">
        <h1><i class="fas fa-book"></i> Khóa học của tôi</h1>
    </div>

    <div class="toolbar">
        <a href="${pageContext.request.contextPath}/lecturer/course/add" class="btn btn-primary"><i class="fas fa-plus"></i> Thêm Khóa học mới</a>
    </div>

    <c:choose>
        <c:when test="${not empty requestScope.courseList}">
            <div class="course-grid">
                <c:forEach var="course" items="${requestScope.courseList}">
                    <div class="course-card">
                        <div class="card-header">
                            <h3><c:out value="${course.tenLop}"/></h3>
                            <span>Mã lớp: <c:out value="${course.maLop}"/></span>
                        </div>
                        <div class="card-body">
                            <p>Quản lý sinh viên và tài liệu cho khóa học này.</p>
                        </div>
                        <div class="card-actions">
                            <a href="${pageContext.request.contextPath}/lecturer/course/addStudent?courseId=${course.id}" class="action-btn"><i class="fas fa-user-plus"></i> Quản lý SV</a>
                            <button class="action-btn" onclick="openUploadModal(${course.id})"><i class="fas fa-upload"></i> Tải tài liệu</button>
                            <a href="${pageContext.request.contextPath}/lecturer/course/details?id=${course.id}" class="action-btn"><i class="fas fa-eye"></i> Xem chi tiết</a>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:when>
        <c:otherwise>
            <div class="no-courses">
                <h2>Chưa có khóa học nào</h2>
                <p>Bạn chưa được phân công hoặc chưa tạo khóa học nào. Hãy bắt đầu bằng cách thêm một khóa học mới.</p>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<!-- Modal: Tải lên Tài liệu -->
<div id="uploadFileModal" class="modal">
    <div class="modal-content">
        <div class="modal-header">
            <h2>Tải lên Tài liệu</h2>
            <span class="close-btn" onclick="closeModal('uploadFileModal')">&times;</span>
        </div>
        <form action="${pageContext.request.contextPath}/lecturer/uploadFile" method="post" enctype="multipart/form-data">
            <input type="hidden" id="uploadFileCourseId" name="courseId">
            <div class="form-group">
                <label for="fileUpload">Chọn tệp tài liệu</label>
                <input type="file" id="fileUpload" name="fileUpload" required>
            </div>
            <button type="submit" class="btn btn-primary"><i class="fas fa-cloud-upload-alt"></i> Tải lên</button>
        </form>
    </div>
</div>

<script>
    function openUploadModal(courseId) {
        document.getElementById('uploadFileCourseId').value = courseId;
        document.getElementById('uploadFileModal').style.display = 'flex';
    }

    function closeModal(modalId) {
        document.getElementById(modalId).style.display = 'none';
    }

    // Close modal if user clicks outside of the modal content
    window.onclick = function(event) {
        if (event.target.classList.contains('modal')) {
            event.target.style.display = 'none';
        }
    }
</script>

</body>
</html>