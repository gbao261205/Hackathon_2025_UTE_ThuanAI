<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html>
<head>
    <title>Chi Tiết Khóa Học - <c:out value="${course.tenLop}"/></title>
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
            --shadow-sm: 0 2px 8px rgba(0, 0, 0, 0.05);
            --shadow-md: 0 4px 16px rgba(0, 0, 0, 0.08);
            --border-radius: 16px;
            --transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }

        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
        }

        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Inter', 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
            margin: 0;
            background: var(--background);
            color: var(--text-primary);
            line-height: 1.6;
        }

        .page-container {
            padding: 0;
            max-width: 1400px;
            margin: 0 auto;
            animation: fadeIn 0.6s ease-out;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(20px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .course-header {
            background: var(--card-bg);
            padding: 60px 40px;
            border-bottom: 1px solid var(--border-color);
        }

        .course-header h1 {
            font-size: 3em;
            font-weight: 700;
            color: var(--text-primary);
            margin-bottom: 10px;
            letter-spacing: -0.02em;
        }

        .course-header .course-code {
            font-family: 'SF Mono', 'Fira Code', 'monospace';
            font-size: 1.1em;
            color: var(--primary-color);
            margin-bottom: 20px;
            font-weight: 500;
        }

        .course-header p {
            font-size: 1.1em;
            color: var(--text-secondary);
            max-width: 800px;
            margin-bottom: 25px;
        }

        .lecturer-info {
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 1.1em;
            font-weight: 500;
            color: var(--text-primary);
        }

        .lecturer-info svg {
            width: 24px;
            height: 24px;
            color: var(--primary-color);
        }

        .main-content {
            padding: 50px 40px;
        }

        .section-title {
            font-size: 2em;
            font-weight: 700;
            margin-bottom: 30px;
        }

        .document-list {
            background: var(--card-bg);
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-sm);
            overflow: hidden;
            border: 1px solid var(--border-color);
        }

        .document-item {
            display: flex;
            align-items: center;
            padding: 20px 25px;
            border-bottom: 1px solid var(--border-color);
            transition: background-color 0.2s ease;
        }

        .document-item:last-child {
            border-bottom: none;
        }

        .document-item:hover {
            background-color: #f7faff;
        }

        .file-icon {
            width: 48px;
            height: 48px;
            margin-right: 20px;
            flex-shrink: 0;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .file-icon svg {
            width: 32px;
            height: 32px;
        }

        .document-info {
            flex-grow: 1;
        }

        .document-info h3 {
            font-size: 1.1em;
            font-weight: 600;
            color: var(--text-primary);
            margin: 0 0 5px 0;
        }

        .document-meta {
            font-size: 0.9em;
            color: var(--text-secondary);
        }

        .download-button {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background-color: var(--background);
            color: var(--text-secondary);
            text-decoration: none;
            transition: var(--transition);
        }

        .download-button:hover {
            background-color: var(--primary-color);
            color: #fff;
            transform: scale(1.1);
        }

        .download-button svg {
            width: 20px;
            height: 20px;
        }

        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--text-secondary);
        }

        .empty-state h3 {
            font-size: 1.3em;
            color: var(--text-primary);
            margin-bottom: 10px;
        }

        /* ============ GHI CHÚ ============ */
        .notes-section {
            margin-top: 50px;
        }

        .notes-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
            flex-wrap: wrap;
            gap: 10px;
        }

        .notes-actions {
            display: flex;
            gap: 10px;
            align-items: center;
            flex-wrap: wrap;
        }

        .btn {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 10px 18px;
            border-radius: 999px;
            font-size: 0.9em;
            font-weight: 600;
            border: none;
            cursor: pointer;
            text-decoration: none;
            transition: var(--transition);
        }

        .btn-primary {
            background: var(--primary-color);
            color: #fff;
            box-shadow: 0 2px 8px rgba(102, 126, 234, 0.3);
        }

        .btn-primary:hover {
            background: var(--primary-dark);
            transform: translateY(-1px);
        }

        .note-select {
            padding: 8px 12px;
            border-radius: 999px;
            border: 1px solid var(--border-color);
            background: #fff;
            font-size: 0.9em;
        }

        .notes-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            gap: 20px;
        }

        .note-card {
            background: var(--card-bg);
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-sm);
            padding: 20px 22px;
            border: 1px solid var(--border-color);
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }

        .note-title {
            font-size: 1.1em;
            font-weight: 600;
            margin-bottom: 8px;
        }

        .note-content {
            font-size: 0.95em;
            color: var(--text-secondary);
            margin-bottom: 12px;
            display: -webkit-box;
            -webkit-line-clamp: 4;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }

        .note-footer {
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 0.85em;
            color: var(--text-secondary);
        }

        .note-footer a {
            text-decoration: none;
            font-weight: 600;
            color: var(--primary-color);
        }

        .note-footer a:hover {
            color: var(--primary-dark);
        }
    </style>
</head>
<body>

<%@ include file="header/navbar.jsp" %>

<div class="page-container">
    <header class="course-header">
        <h1><c:out value="${course.tenLop}"/></h1>
        <div class="course-code"><c:out value="${course.maLop}"/></div>
        <p><c:out value="${courseDescription}"/></p>
        <div class="lecturer-info">
            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                      d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z" />
            </svg>
            <span>Giảng viên: <strong><c:out value="${course.lecturerName}"/></strong></span>
        </div>
    </header>

    <main class="main-content">
        <!-- ========== TÀI LIỆU ========== -->
        <h2 class="section-title">Tài Liệu Môn Học</h2>

        <c:choose>
            <c:when test="${not empty documents}">
                <div class="document-list">
                    <c:forEach var="doc" items="${documents}">
                        <div class="document-item">
                            <div class="file-icon">
                                <c:choose>
                                    <c:when test="${doc.tenFile.toLowerCase().endsWith('.pdf')}">
                                        <!-- icon pdf -->
                                        <svg style="color: #E53E3E" xmlns="http://www.w3.org/2000/svg" fill="currentColor"
                                             viewBox="0 0 20 20"><path fill-rule="evenodd"
                                                                       d="M4 4a2 2 0 012-2h4.586A2 2 0 0112 2.586L15.414 6A2 2 0 0116 7.414V16a2 2 0 01-2 2H6a2 2 0 01-2-2V4zm2 6a1 1 0 011-1h6a1 1 0 110 2H7a1 1 0 01-1-1zm1 3a1 1 0 100 2h6a1 1 0 100-2H7z"
                                                                       clip-rule="evenodd" /></svg>
                                    </c:when>
                                    <c:when test="${doc.tenFile.toLowerCase().endsWith('.pptx') or doc.tenFile.toLowerCase().endsWith('.ppt')}">
                                        <!-- icon ppt -->
                                        <svg style="color: #D69E2E" xmlns="http://www.w3.org/2000/svg" fill="currentColor"
                                             viewBox="0 0 20 20"><path fill-rule="evenodd"
                                                                       d="M3 3a1 1 0 00-1 1v12a1 1 0 001 1h14a1 1 0 001-1V4a1 1 0 00-1-1H3zM2 4a2 2 0 012-2h14a2 2 0 012 2v12a2 2 0 01-2 2H4a2 2 0 01-2-2V4zm5 2a1 1 0 011-1h4a1 1 0 110 2H8a1 1 0 01-1-1zm-1 5a1 1 0 100 2h8a1 1 0 100-2H6z"
                                                                       clip-rule="evenodd" /></svg>
                                    </c:when>
                                    <c:when test="${doc.tenFile.toLowerCase().endsWith('.docx') or doc.tenFile.toLowerCase().endsWith('.doc')}">
                                        <!-- icon doc -->
                                        <svg style="color: #4299E1" xmlns="http://www.w3.org/2000/svg" fill="currentColor"
                                             viewBox="0 0 20 20"><path fill-rule="evenodd"
                                                                       d="M4 4a2 2 0 012-2h4.586A2 2 0 0112 2.586L15.414 6A2 2 0 0116 7.414V16a2 2 0 01-2 2H6a2 2 0 01-2-2V4zm2 6a1 1 0 011-1h6a1 1 0 110 2H7a1 1 0 01-1-1zm1 3a1 1 0 100 2h6a1 1 0 100-2H7z"
                                                                       clip-rule="evenodd" /></svg>
                                    </c:when>
                                    <c:otherwise>
                                        <!-- icon default -->
                                        <svg style="color: #718096" xmlns="http://www.w3.org/2000/svg" fill="none"
                                             viewBox="0 0 24 24" stroke="currentColor">
                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                                  d="M7 21h10a2 2 0 002-2V9.414a1 1 0 00-.293-.707l-5.414-5.414A1 1 0 0012.586 3H7a2 2 0 00-2 2v14a2 2 0 002 2z" />
                                        </svg>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            <div class="document-info">
                                <h3><c:out value="${doc.tenFile}"/></h3>
                                <div class="document-meta">
                                    Ngày đăng:
                                    <fmt:formatDate value="${doc.uploadedAt}" pattern="dd/MM/yyyy HH:mm"/>
                                </div>
                            </div>
                            <a href="${pageContext.request.contextPath}/${doc.urlLuuTru}" class="download-button"
                               title="Xem/Tải xuống" target="_blank">
                                <svg xmlns="http://www.w3.org/2000/svg" fill="none"
                                     viewBox="0 0 24 24" stroke="currentColor">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                          d="M4 16v1a3 3 0 003 3h10a3 3 0 003-3v-1m-4-4l-4 4m0 0l-4-4m4 4V4" />
                                </svg>
                            </a>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <div class="empty-state document-list">
                    <h3>Chưa có tài liệu</h3>
                    <p>Giảng viên chưa tải lên tài liệu nào cho khóa học này.</p>
                </div>
            </c:otherwise>
        </c:choose>

        <!-- ========== GHI CHÚ CHO MÔN NÀY ========== -->
        <section class="notes-section">
            <div class="notes-header">
                <h2 class="section-title" style="margin-bottom: 0;">Ghi Chú Của Bạn Cho Môn Này</h2>
                <div class="notes-actions">
                    <!-- Nút tạo note mới cho đúng môn -->
                    <a href="${pageContext.request.contextPath}/student/note/edit?courseId=${course.id}"
                       class="btn btn-primary">
                        + Tạo ghi chú mới cho môn này
                    </a>

                    <!-- Dropdown chọn nhanh 1 note (nếu có) -->
                    <c:if test="${not empty courseNotes}">
                        <select id="noteSelect" class="note-select"
                                onchange="if(this.value) { window.location.href = this.value; }">
                            <option value="">-- Chọn ghi chú để xem/sửa --</option>
                            <c:forEach var="n" items="${courseNotes}">
                                <option value="${pageContext.request.contextPath}/student/note/edit?noteId=${n.id}">
                                    <c:out value="${n.tieuDe}"/>
                                </option>
                            </c:forEach>
                        </select>
                    </c:if>
                </div>
            </div>

            <c:choose>
                <c:when test="${not empty courseNotes}">
                    <div class="notes-grid">
                        <c:forEach var="n" items="${courseNotes}">
                            <div class="note-card">
                                <div>
                                    <div class="note-title">
                                        <c:out value="${n.tieuDe}"/>
                                    </div>
                                    <div class="note-content">
                                        <c:out value="${n.noiDung}"/>
                                    </div>
                                </div>
                                <div class="note-footer">
                                    <span>
                                        Cập nhật:
                                        <fmt:formatDate value="${n.updatedAt}" pattern="dd/MM/yyyy HH:mm"/>
                                    </span>
                                    <a href="${pageContext.request.contextPath}/student/note/edit?id=${n.id}">
                                        Xem / Sửa
                                    </a>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="empty-state document-list" style="margin-top: 15px;">
                        <h3>Chưa có ghi chú cho môn này</h3>
                        <p>Bạn có thể tạo ghi chú mới cho môn học này bằng nút phía trên.</p>
                    </div>
                </c:otherwise>
            </c:choose>
        </section>
    </main>
</div>

</body>
</html>
