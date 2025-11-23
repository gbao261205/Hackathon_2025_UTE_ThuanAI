<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Edit Course</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 0;
            background-color: #f4f4f4;
        }
        .container {
            max-width: 600px;
            margin: 80px auto 40px;
            background: #fff;
            padding: 20px 25px;
            box-shadow: 0 0 8px rgba(0,0,0,0.1);
        }
        h2 {
            margin-top: 0;
            color: #333;
        }
        .form-group {
            margin-bottom: 15px;
        }
        .form-group label {
            display: block;
            margin-bottom: 5px;
        }
        .form-group input, .form-group select {
            width: 100%;
            padding: 8px;
            border: 1px solid #ccc;
            border-radius: 4px;
        }
        .form-actions {
            margin-top: 20px;
        }
        .form-actions button {
            padding: 10px 15px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
        }
        .form-actions .save-btn {
            background-color: #4CAF50;
            color: #fff;
        }
        .form-actions .cancel-btn {
            background-color: #f44336;
            color: #fff;
            margin-left: 10px;
        }
    </style>
</head>
<body>
    <jsp:include page="/header/navbar.jsp" />

    <div class="container">
        <h2>Edit Course</h2>
        <form action="${pageContext.request.contextPath}/admin/editCourse" method="post">
            <input type="hidden" name="id" value="${course.id}">
            <div class="form-group">
                <label for="tenLop">Tên lớp:</label>
                <input type="text" id="tenLop" name="tenLop" value="${course.tenLop}" required>
            </div>
            <div class="form-group">
                <label for="maLop">Mã lớp:</label>
                <input type="text" id="maLop" name="maLop" value="${course.maLop}" required>
            </div>
            <div class="form-group">
                <label for="giangVienId">Giảng viên:</label>
                <select id="giangVienId" name="giangVienId" required>
                    <c:forEach var="lecturer" items="${lecturers}">
                        <c:if test="${lecturer.role == 'LECTURER'}">
                            <option value="${lecturer.id}" ${lecturer.id == course.giangVienId ? 'selected' : ''}>${lecturer.tenDayDu}</option>
                        </c:if>
                    </c:forEach>
                </select>
            </div>
            <div class="form-actions">
                <button type="submit" class="save-btn">Lưu</button>
                <a href="${pageContext.request.contextPath}/admin" class="cancel-btn">Hủy</a>
            </div>
        </form>
    </div>
</body>
</html>
