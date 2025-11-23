<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Edit User</title>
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
        <h2>Edit User</h2>
        <form action="${pageContext.request.contextPath}/admin/editUser" method="post">
            <input type="hidden" name="id" value="${userToEdit.id}">
            <div class="form-group">
                <label for="tenDayDu">Họ tên:</label>
                <input type="text" id="tenDayDu" name="tenDayDu" value="${userToEdit.tenDayDu}" required>
            </div>
            <div class="form-group">
                <label for="email">Email:</label>
                <input type="email" id="email" name="email" value="${userToEdit.email}" required>
            </div>
            <div class="form-group">
                <label for="password">Mật khẩu (để trống nếu không muốn thay đổi):</label>
                <input type="password" id="password" name="password">
            </div>
            <div class="form-group">
                <label for="role">Role:</label>
                <select id="role" name="role" required>
                    <option value="STUDENT" ${userToEdit.role == 'STUDENT' ? 'selected' : ''}>STUDENT</option>
                    <option value="LECTURER" ${userToEdit.role == 'LECTURER' ? 'selected' : ''}>LECTURER</option>
                    <option value="ADMIN" ${userToEdit.role == 'ADMIN' ? 'selected' : ''}>ADMIN</option>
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
