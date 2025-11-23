<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 0;
            background-color: #f4f4f4;
        }
        .container {
            max-width: 1100px;
            margin: 80px auto 40px;
            background: #fff;
            padding: 20px 25px;
            box-shadow: 0 0 8px rgba(0,0,0,0.1);
        }
        h2 {
            margin-top: 0;
            color: #333;
        }
        h3 {
            margin-bottom: 10px;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            margin: 10px 0 5px;
        }
        th, td {
            border: 1px solid #ddd;
            padding: 8px 10px;
            text-align: left;
        }
        th {
            background-color: #f0f0f0;
        }
        .section {
            margin-top: 25px;
        }
        .pagination {
            margin-top: 8px;
            text-align: right;
        }
        .pagination form {
            display: inline-block;
            margin-left: 5px;
        }
        .pagination button {
            padding: 4px 8px;
            border-radius: 3px;
            border: 1px solid #ccc;
            background: #eee;
            cursor: pointer;
        }
        .pagination button:disabled {
            opacity: 0.5;
            cursor: default;
        }
        .page-info {
            margin-right: 5px;
            font-size: 13px;
            color: #555;
        }

        /* Form tạo mới */
        .create-form {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
            align-items: center;
            margin-bottom: 10px;
            background: #fafafa;
            padding: 10px;
            border-radius: 4px;
            border: 1px solid #e0e0e0;
        }
        .create-form label {
            font-size: 13px;
            margin-right: 4px;
        }
        .create-form input,
        .create-form select {
            padding: 4px 6px;
            border: 1px solid #ccc;
            border-radius: 3px;
            font-size: 13px;
        }
        .create-form button {
            padding: 5px 10px;
            border-radius: 3px;
            border: none;
            background: #4CAF50;
            color: #fff;
            cursor: pointer;
        }
        .create-form button:hover {
            background: #45a049;
        }
        .field-group {
            display: flex;
            align-items: center;
            gap: 4px;
        }
        .action-btn {
            padding: 4px 8px;
            border: none;
            border-radius: 3px;
            cursor: pointer;
            font-size: 12px;
            margin-right: 4px;
        }
        .edit-btn {
            background: #2196F3;
            color: #fff;
        }
        .delete-btn {
            background: #f44336;
            color: #fff;
        }
    </style>
</head>
<body>

    <jsp:include page="/header/navbar.jsp" />

    <div class="container">
        <h2>Admin Dashboard</h2>

        <c:set var="pageSize" value="${pageSize}" />

        <!-- =============== DANH SÁCH USER + FORM THÊM USER =============== -->
        <div class="section">
            <h3>Danh sách người dùng</h3>

            <!-- Form tạo user mới -->
            <form class="create-form"
                  action="${pageContext.request.contextPath}/admin/createUser"
                  method="post">
                <div class="field-group">
                    <label for="tenDayDu">Họ tên:</label>
                    <input type="text" id="tenDayDu" name="tenDayDu" required>
                </div>
                <div class="field-group">
                    <label for="email">Email:</label>
                    <input type="email" id="email" name="email" required>
                </div>
                <div class="field-group">
                    <label for="password">Mật khẩu:</label>
                    <input type="password" id="password" name="password" required>
                </div>
                <div class="field-group">
                    <label for="role">Role:</label>
                    <select id="role" name="role" required>
                        <option value="STUDENT">STUDENT</option>
                        <option value="LECTURER">LECTURER</option>
                        <option value="ADMIN">ADMIN</option>
                    </select>
                </div>
                <button type="submit">Thêm người dùng</button>
            </form>

            <c:set var="userPage" value="${userPage}" />
            <c:set var="userTotalPages" value="${userTotalPages}" />
            <c:set var="userCount" value="${fn:length(userList)}" />

            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Họ tên</th>
                        <th>Email</th>
                        <th>Role</th>
                        <th>Ngày tạo</th>
                        <th>Hành động</th>
                    </tr>
                </thead>
                <tbody>
                <c:if test="${userCount == 0}">
                    <tr>
                        <td colspan="6">Không có người dùng nào.</td>
                    </tr>
                </c:if>

                <c:forEach var="u" items="${userList}" varStatus="st">
                    <c:if test="${st.index >= (userPage-1)*pageSize && st.index < userPage*pageSize}">
                        <tr>
                            <td>${u.id}</td>
                            <td>${u.tenDayDu}</td>
                            <td>${u.email}</td>
                            <td>${u.role}</td>
                            <td>${u.createdAt}</td>
                            <td>
                                <!-- Nút sửa user -->
                                <form action="${pageContext.request.contextPath}/admin/editUser"
                                      method="get"
                                      style="display:inline;">
                                    <input type="hidden" name="id" value="${u.id}">
                                    <button type="submit" class="action-btn edit-btn">Sửa</button>
                                </form>

                                <!-- Nút xóa user -->
                                <form action="${pageContext.request.contextPath}/admin/deleteUser"
                                      method="post"
                                      style="display:inline;"
                                      onsubmit="return confirm('Bạn chắc chắn muốn xóa user này?');">
                                    <input type="hidden" name="id" value="${u.id}">
                                    <button type="submit" class="action-btn delete-btn">Xóa</button>
                                </form>
                            </td>
                        </tr>

                    </c:if>
                </c:forEach>
                </tbody>
            </table>

            <div class="pagination">
                <span class="page-info">
                    Trang ${userPage} / ${userTotalPages}
                </span>

                <form method="get">
                    <input type="hidden" name="userPage" value="${userPage-1}" />
                    <input type="hidden" name="coursePage" value="${coursePage}" />
                    <button type="submit" ${userPage <= 1 ? "disabled" : ""}>Trang trước</button>
                </form>

                <form method="get">
                    <input type="hidden" name="userPage" value="${userPage+1}" />
                    <input type="hidden" name="coursePage" value="${coursePage}" />
                    <button type="submit" ${userPage >= userTotalPages ? "disabled" : ""}>Trang sau</button>
                </form>
            </div>
        </div>

        <!-- =============== DANH SÁCH KHÓA HỌC + FORM THÊM KHÓA HỌC =============== -->
        <div class="section">
            <h3>Danh sách khóa học</h3>

            <!-- Form tạo khóa học mới -->
            <form class="create-form"
                  action="${pageContext.request.contextPath}/admin/createCourse"
                  method="post">
                <div class="field-group">
                    <label for="tenLop">Tên lớp:</label>
                    <input type="text" id="tenLop" name="tenLop" required>
                </div>
                <div class="field-group">
                    <label for="maLop">Mã lớp:</label>
                    <input type="text" id="maLop" name="maLop" required>
                </div>
                <div class="field-group">
                    <label for="giangVienId">Giảng viên:</label>
                    <select id="giangVienId" name="giangVienId" required>
                        <option value="">-- Chọn giảng viên --</option>
                        <c:forEach var="u" items="${userList}">
                            <c:if test="${u.role == 'LECTURER'}">
                                <option value="${u.id}">${u.tenDayDu}</option>
                            </c:if>
                        </c:forEach>
                    </select>
                </div>
                <button type="submit">Thêm khóa học</button>
            </form>

            <c:set var="coursePage" value="${coursePage}" />
            <c:set var="courseTotalPages" value="${courseTotalPages}" />
            <c:set var="courseCount" value="${fn:length(courseList)}" />

            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Tên lớp</th>
                        <th>Mã lớp</th>
                        <th>Giảng viên</th>
                        <th>Hành động</th>
                    </tr>
                </thead>
                <tbody>
                <c:if test="${courseCount == 0}">
                    <tr>
                        <td colspan="5">Không có khóa học nào.</td>
                    </tr>
                </c:if>

                <c:forEach var="c" items="${courseList}" varStatus="st">
                    <c:if test="${st.index >= (coursePage-1)*pageSize && st.index < coursePage*pageSize}">
                        <tr>
                            <td>${c.id}</td>
                            <td>${c.tenLop}</td>
                            <td>${c.maLop}</td>
                            <td>${c.lecturerName}</td>
                            <td>
                                <!-- Nút sửa course -->
                                <form action="${pageContext.request.contextPath}/admin/editCourse"
                                      method="get"
                                      style="display:inline;">
                                    <input type="hidden" name="id" value="${c.id}">
                                    <button type="submit" class="action-btn edit-btn">Sửa</button>
                                </form>

                                <!-- Nút xóa course -->
                                <form action="${pageContext.request.contextPath}/admin/deleteCourse"
                                      method="post"
                                      style="display:inline;"
                                      onsubmit="return confirm('Bạn chắc chắn muốn xóa khóa học này?');">
                                    <input type="hidden" name="id" value="${c.id}">
                                    <button type="submit" class="action-btn delete-btn">Xóa</button>
                                </form>
                            </td>
                        </tr>
                    </c:if>
                </c:forEach>
                </tbody>
            </table>

            <div class="pagination">
                <span class="page-info">
                    Trang ${coursePage} / ${courseTotalPages}
                </span>

                <form method="get">
                    <input type="hidden" name="coursePage" value="${coursePage-1}" />
                    <input type="hidden" name="userPage" value="${userPage}" />
                    <button type="submit" ${coursePage <= 1 ? "disabled" : ""}>Trang trước</button>
                </form>

                <form method="get">
                    <input type="hidden" name="coursePage" value="${coursePage+1}" />
                    <input type="hidden" name="userPage" value="${userPage}" />
                    <button type="submit" ${coursePage >= courseTotalPages ? "disabled" : ""}>Trang sau</button>
                </form>
            </div>
        </div>
    </div>
</body>
</html>
