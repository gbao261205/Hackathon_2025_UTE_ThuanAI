<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="Model.User" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>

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
    <title>Chi tiết Khóa học</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <style>
        :root {
            --primary-color: #007bff;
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
            max-width: 1000px;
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
        .document-list table {
            width: 100%;
            border-collapse: collapse;
        }
        .document-list th, .document-list td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid var(--border-color);
        }
        .document-list th {
            background-color: var(--light-bg);
        }
        .btn {
            padding: 8px 12px;
            border: none;
            border-radius: 5px;
            color: var(--white);
            cursor: pointer;
            text-decoration: none;
            font-size: 14px;
        }
        .btn-primary { background-color: var(--primary-color); }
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
        <h1><i class="fas fa-info-circle"></i> Chi tiết Khóa học</h1>
        <div class="course-info">
            Khóa học: <strong><c:out value="${requestScope.course.tenLop}"/></strong>
            (Mã lớp: <c:out value="${requestScope.course.maLop}"/>)
        </div>
    </div>

    <div class="card document-list">
        <h2><i class="fas fa-folder-open"></i> Tài liệu của khóa học</h2>
        <c:choose>
            <c:when test="${not empty requestScope.documentList}">
                <table>
                    <thead>
                    <tr>
                        <th>Tên File</th>
                        <th>Ngày Tải Lên</th>
                        <th>Hành động</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="doc" items="${requestScope.documentList}">
                        <tr>
                            <td><i class="fas fa-file-alt"></i> <c:out value="${doc.tenFile}"/></td>
                            <td><fmt:formatDate value="${doc.uploadedAt}" pattern="dd/MM/yyyy HH:mm"/></td>
                            <td><a href="${pageContext.request.contextPath}/${doc.urlLuuTru}" class="btn btn-primary" target="_blank"><i class="fas fa-eye"></i> Xem</a></td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </c:when>
            <c:otherwise>
                <p>Chưa có tài liệu nào được tải lên cho khóa học này.</p>
            </c:otherwise>
        </c:choose>
    </div>
</div>

</body>
</html>