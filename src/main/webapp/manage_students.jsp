<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="Model.User" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<%-- Security Check --%>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !User.Role.LECTURER.equals(user.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Quản lý Sinh viên</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <style>
        :root {
            --primary-color: #007bff;
            --danger-color: #dc3545;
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
            max-width: 1000px;
            margin: 20px auto;
            padding: 20px;
        }
        .header {
            margin-bottom: 20px;
        }
        .header h1 {
            color: var(--primary-color);
        }
        .form-section {
            background: var(--white);
            padding: 20px;
            border-radius: 8px;
            box-shadow: var(--shadow);
            margin-bottom: 20px;
        }
        .form-group {
            margin-bottom: 15px;
        }
        .form-group label {
            display: block;
            margin-bottom: 5px;
            font-weight: bold;
        }
        .form-group input {
            width: 100%;
            padding: 10px;
            border: 1px solid var(--border-color);
            border-radius: 5px;
            box-sizing: border-box;
        }
        .btn {
            padding: 10px 15px;
            border: none;
            border-radius: 5px;
            color: var(--white);
            cursor: pointer;
            font-size: 14px;
        }
        .btn-primary { background-color: var(--primary-color); }
        .btn-danger { background-color: var(--danger-color); }
        .table-container {
            background: var(--white);
            padding: 20px;
            border-radius: 8px;
            box-shadow: var(--shadow);
        }
        table {
            width: 100%;
            border-collapse: collapse;
        }
        th, td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid var(--border-color);
        }
        th {
            background-color: var(--light-bg);
        }
        .back-link {
            display: inline-block;
            margin-top: 20px;
            color: var(--primary-color);
            text-decoration: none;
        }
    </style>
</head>
<body>

<div class="container">
    <div class="header">
        <h1>Quản lý Sinh viên cho Khóa học: <c:out value="${requestScope.course.tenLop}"/></h1>
    </div>

    <div class="form-section">
        <h2>Thêm Sinh viên vào Khóa học</h2>
        <form action="${pageContext.request.contextPath}/lecturer/course/students" method="post">
            <input type="hidden" name="courseId" value="${requestScope.course.id}">
            <div class="form-group">
                <label for="studentEmail">Email của sinh viên</label>
                <%-- Thay đổi sang nhập email và cập nhật name/id --%>
                <input type="email" id="studentEmail" name="studentEmail" placeholder="nhapemail@sv.com" required>
            </div>
            <button type="submit" class="btn btn-primary"><i class="fas fa-user-plus"></i> Thêm Sinh viên</button>
        </form>

        <%-- Hiển thị thông báo từ session --%>
        <c:if test="${not empty sessionScope.successMessage}">
            <p style="color: green; margin-top: 10px;">${sessionScope.successMessage}</p>
            <c:remove var="successMessage" scope="session" />
        </c:if>
        <c:if test="${not empty sessionScope.errorMessage}">
            <p style="color: var(--danger-color); margin-top: 10px;">${sessionScope.errorMessage}</p>
            <c:remove var="errorMessage" scope="session" />
        </c:if>

    </div>

    <div class="table-container">
        <h2>Danh sách Sinh viên</h2>
        <table>
            <thead>
            <tr>
                <th>Mã số sinh viên</th>
                <th>Họ và Tên</th>
                <th>Email</th>
                <th>Hành động</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="student" items="${requestScope.studentList}">
                <tr>
                    <td><c:out value="${student.maSv}"/></td>
                    <td><c:out value="${student.tenDayDu}"/></td>
                    <td><c:out value="${student.email}"/></td>
                    <td>
                        <form action="${pageContext.request.contextPath}/lecturer/course/students/remove" method="post" onsubmit="return confirm('Bạn có chắc muốn xóa sinh viên này?');">
                            <input type="hidden" name="courseId" value="${requestScope.course.id}">
                            <input type="hidden" name="studentId" value="${student.id}">
                            <button type="submit" class="btn btn-danger"><i class="fas fa-trash-alt"></i> Xóa</button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty requestScope.studentList}">
                <tr>
                    <td colspan="4" style="text-align: center;">Chưa có sinh viên nào trong khóa học.</td>
                </tr>
            </c:if>
            </tbody>
        </table>
    </div>

    <a href="${pageContext.request.contextPath}/lecturer/courses" class="back-link"><i class="fas fa-arrow-left"></i> Quay lại Danh sách Khóa học</a>
</div>

</body>
</html>