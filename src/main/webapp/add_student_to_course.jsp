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
            --shadow: 0 4px 8px rgba(0,0,0,0.08);
        }
        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
            background-color: var(--light-bg);
            color: #333;
            margin: 0;
        }
        .container {
            max-width: 900px;
            margin: 20px auto;
            padding: 20px;
        }
        .header {
            padding-bottom: 20px;
            border-bottom: 1px solid var(--border-color);
            margin-bottom: 20px;
        }
        .header h1 {
            color: var(--primary-color);
            margin: 0;
        }
        .header .course-info {
            color: #6c757d;
        }
        .card {
            background: var(--white);
            border-radius: 8px;
            box-shadow: var(--shadow);
            margin-bottom: 20px;
            padding: 20px;
        }
        .card h2 {
            margin-top: 0;
            font-size: 1.5em;
            border-bottom: 1px solid var(--border-color);
            padding-bottom: 10px;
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
            text-decoration: none;
            font-size: 14px;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }
        .btn-primary { background-color: var(--primary-color); }
        .btn-primary:hover { background-color: #0056b3; }
        .btn-danger { background-color: var(--danger-color); }
        .btn-danger:hover { background-color: #c82333; }

        .student-list table {
            width: 100%;
            border-collapse: collapse;
        }
        .student-list th, .student-list td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid var(--border-color);
        }
        .student-list th {
            background-color: var(--light-bg);
        }
        .alert {
            padding: 15px;
            margin-bottom: 20px;
            border: 1px solid transparent;
            border-radius: 4px;
        }
        .alert-danger {
            color: #721c24;
            background-color: #f8d7da;
            border-color: #f5c6cb;
        }
        .alert-success {
            color: #155724;
            background-color: #d4edda;
            border-color: #c3e6cb;
        }
        .back-link {
            display: inline-block;
            margin-bottom: 20px;
            color: var(--primary-color);
            text-decoration: none;
        }
        .back-link:hover {
            text-decoration: underline;
        }
    </style>
</head>
<body>

<%@ include file="header/navbar.jsp" %>

<div class="container">
    <a href="${pageContext.request.contextPath}/lecturer/courses" class="back-link"><i class="fas fa-arrow-left"></i> Quay lại danh sách khóa học</a>

    <div class="header">
        <h1><i class="fas fa-user-cog"></i> Quản lý Sinh viên</h1>
        <div class="course-info">
            Khóa học: <strong><c:out value="${requestScope.course.tenLop}"/></strong>
            (Mã lớp: <c:out value="${requestScope.course.maLop}"/>)
        </div>
    </div>

    <%-- Form to add student --%>
    <div class="card">
        <h2>Thêm sinh viên mới</h2>
        <c:if test="${not empty sessionScope.errorMessage}">
            <div class="alert alert-danger"><c:out value="${sessionScope.errorMessage}"/></div>
            <c:remove var="errorMessage" scope="session"/>
        </c:if>
        <form action="${pageContext.request.contextPath}/lecturer/course/addStudent" method="post">
            <input type="hidden" name="courseId" value="${requestScope.course.id}">
            <div class="form-group">
                <label for="studentEmail">Email của sinh viên</label>
                <input type="email" id="studentEmail" name="studentEmail" required placeholder="nhap.email.sinhvien@email.com">
            </div>
            <button type="submit" class="btn btn-primary"><i class="fas fa-user-plus"></i> Thêm vào lớp</button>
        </form>
    </div>

    <%-- List of current students --%>
    <div class="card student-list">
        <h2>Danh sách sinh viên trong lớp</h2>
        <c:choose>
            <c:when test="${not empty requestScope.studentList}">
                <table>
                    <thead>
                    <tr>
                        <th>Họ và Tên</th>
                        <th>Email</th>
                        <th>Hành động</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="student" items="${requestScope.studentList}">
                        <tr>
                            <td><c:out value="${student.tenDayDu}"/></td>
                            <td><c:out value="${student.email}"/></td>
                            <td>
                                    <%-- TODO: Implement remove student functionality --%>
                                <a href="#" class="btn btn-danger"><i class="fas fa-user-minus"></i> Xóa</a>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </c:when>
            <c:otherwise>
                <p>Chưa có sinh viên nào trong khóa học này.</p>
            </c:otherwise>
        </c:choose>
    </div>
</div>

</body>
</html>