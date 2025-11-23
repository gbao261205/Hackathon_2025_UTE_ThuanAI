<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html>
<head>
    <title>Ghi Chú Của Tôi</title>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <style>
        :root {
            --primary-color: #667eea;
            --primary-dark: #5568d3;
            --background: #f8f9fa;
            --card-bg: #ffffff;
            --text-primary: #1a202c;
            --text-secondary: #718096;
            --border-color: #e2e8f0;
            --danger-color: #e53e3e;
            --danger-dark: #c53030;
            --shadow-sm: 0 2px 8px rgba(0, 0, 0, 0.05);
            --shadow-md: 0 4px 16px rgba(0, 0, 0, 0.08);
            --shadow-lg: 0 8px 32px rgba(0, 0, 0, 0.12);
            --border-radius: 16px;
            --transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Inter', 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
            background: var(--background);
            color: var(--text-primary);
            margin: 0;
        }
        .page-container {
            padding: 60px 40px;
            max-width: 1400px;
            margin: 0 auto;
        }
        .page-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 40px;
        }
        .page-header h1 {
            font-size: 3em;
            font-weight: 700;
        }
        .btn {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
            padding: 12px 24px;
            border-radius: 10px;
            font-weight: 600;
            font-size: 0.95em;
            transition: var(--transition);
            border: none;
            cursor: pointer;
        }
        .btn-primary {
            color: white;
            background: var(--primary-color);
            box-shadow: 0 2px 8px rgba(102, 126, 234, 0.3);
        }
        .btn-primary:hover {
            background: var(--primary-dark);
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
            transform: translateY(-2px);
        }
        .filter-bar {
            margin-bottom: 30px;
            display: flex;
            align-items: center;
            gap: 15px;
        }
        .filter-bar label {
            font-weight: 600;
        }
        .filter-bar select {
            padding: 10px 15px;
            border-radius: 8px;
            border: 1px solid var(--border-color);
            min-width: 250px;
        }
        .notes-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
            gap: 30px;
        }
        .note-card {
            background: var(--card-bg);
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-sm);
            transition: var(--transition);
            border: 1px solid var(--border-color);
            display: flex;
            flex-direction: column;
            overflow: hidden;
        }
        .note-card:hover {
            transform: translateY(-8px);
            box-shadow: var(--shadow-lg);
        }
        .note-content {
            padding: 28px;
            flex-grow: 1;
        }
        .note-content h3 {
            font-size: 1.4em;
            font-weight: 600;
            margin: 0 0 15px 0;
        }
        .note-content p {
            color: var(--text-secondary);
            display: -webkit-box;
            -webkit-line-clamp: 4;
            -webkit-box-orient: vertical;
            overflow: hidden;
            min-height: 76px; /* 4 lines * 19px line-height */
        }
        .note-footer {
            background: #fcfdff;
            padding: 15px 28px;
            border-top: 1px solid var(--border-color);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .note-meta {
            font-size: 0.85em;
            color: var(--text-secondary);
        }
        .note-actions {
            display: flex;
            gap: 10px;
        }
        .btn-sm {
            padding: 6px 12px;
            font-size: 0.8em;
            border-radius: 8px;
        }
        .btn-secondary {
            background: #eef2f7;
            color: var(--text-primary);
        }
        .btn-danger {
            background: #fff5f5;
            color: var(--danger-color);
        }
        .btn-danger:hover {
            background: var(--danger-color);
            color: white;
        }
        .empty-state {
            text-align: center;
            padding: 80px 20px;
            background: var(--card-bg);
            border-radius: var(--border-radius);
        }
    </style>
</head>
<body>
    <%@ include file="header/navbar.jsp" %>
    <div class="page-container">
        <div class="page-header">
            <h1>Ghi Chú Của Tôi</h1>
            <a href="${pageContext.request.contextPath}/student/note/edit" class="btn btn-primary">
                Tạo Ghi Chú Mới
            </a>
        </div>

        <!-- Filter Form -->
        <div class="filter-bar">
            <form action="${pageContext.request.contextPath}/student/notes" method="GET" onchange="this.submit()">
                <label for="courseId">Lọc theo môn học:</label>
                <select name="courseId" id="courseId">
                    <option value="" ${empty selectedCourseId ? 'selected' : ''}>Tất cả ghi chú</option>
                    <c:forEach var="course" items="${courses}">
                        <option value="${course.id}" ${selectedCourseId == course.id ? 'selected' : ''}>
                            ${course.tenLop}
                        </option>
                    </c:forEach>
                </select>
            </form>
        </div>

        <c:choose>
            <c:when test="${not empty notes}">
                <div class="notes-grid">
                    <c:forEach var="note" items="${notes}">
                        <div class="note-card">
                            <div class="note-content">
                                <h3><c:out value="${note.tieuDe}"/></h3>
                                <p><c:out value="${note.noiDung}"/></p>
                            </div>
                            <div class="note-footer">
                                <div class="note-meta">
                                    <fmt:formatDate value="${note.updatedAt}" pattern="dd/MM/yyyy"/>
                                </div>
                                <div class="note-actions">
                                    <a href="${pageContext.request.contextPath}/student/note/edit?id=${note.id}" class="btn btn-sm btn-secondary">Sửa</a>
                                    <form action="${pageContext.request.contextPath}/student/note/delete" method="POST" onsubmit="return confirm('Bạn có chắc chắn muốn xóa ghi chú này không?');">
                                        <input type="hidden" name="id" value="${note.id}">
                                        <button type="submit" class="btn btn-sm btn-danger">Xóa</button>
                                    </form>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <div class="empty-state">
                    <h3>Chưa có ghi chú nào</h3>
                    <p>Hãy bắt đầu tạo ghi chú đầu tiên của bạn.</p>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</body>
</html>
