<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    // Security check: Redirect if user is not a logged-in student
    Object userObj = session.getAttribute("user");
    if (userObj == null) { // Basic check if user object exists
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Các Khóa Học Của Tôi</title>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <style>
        :root {
            --primary-color: #667eea;
            --primary-dark: #5568d3;
            --background: #f8f9fa;
            --card-bg: #ffffff;
            --text-primary: #1a202c;
            --text-secondary: #718096;
            --text-light: #a0aec0;
            --shadow-sm: 0 2px 8px rgba(0, 0, 0, 0.05);
            --shadow-md: 0 4px 16px rgba(0, 0, 0, 0.08);
            --shadow-lg: 0 8px 32px rgba(0, 0, 0, 0.12);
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
            -webkit-font-smoothing: antialiased;
            -moz-osx-font-smoothing: grayscale;
        }

        .page-container {
            padding: 60px 40px;
            max-width: 1400px;
            margin: 0 auto;
            animation: fadeIn 0.6s ease-out;
        }

        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: translateY(20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .page-header {
            font-size: 3em;
            font-weight: 700;
            color: var(--text-primary);
            margin-bottom: 15px;
            letter-spacing: -0.02em;
        }

        .page-subtitle {
            font-size: 1.2em;
            color: var(--text-secondary);
            margin-bottom: 50px;
            font-weight: 400;
        }

        .courses-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
            gap: 30px;
        }

        .course-card {
            background: var(--card-bg);
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-sm);
            overflow: hidden;
            transition: var(--transition);
            display: flex;
            flex-direction: column;
            border: 1px solid rgba(0, 0, 0, 0.05);
            position: relative;
        }

        .course-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            transform: scaleX(0);
            transform-origin: left;
            transition: transform 0.3s ease;
        }

        .course-card:hover {
            transform: translateY(-8px);
            box-shadow: var(--shadow-lg);
        }

        .course-card:hover::before {
            transform: scaleX(1);
        }

        .course-card-image {
            height: 200px;
            background-size: cover;
            background-position: center;
            position: relative;
            overflow: hidden;
        }

        .course-card-image::after {
            content: '';
            position: absolute;
            inset: 0;
            background: linear-gradient(to bottom, transparent 0%, rgba(0, 0, 0, 0.3) 100%);
            opacity: 0;
            transition: opacity 0.3s ease;
        }

        .course-card:hover .course-card-image::after {
            opacity: 1;
        }

        .course-card-content {
            padding: 28px;
            flex-grow: 1;
            display: flex;
            flex-direction: column;
        }

        .course-card-content h3 {
            font-size: 1.5em;
            font-weight: 700;
            color: var(--text-primary);
            margin: 0 0 10px 0;
            letter-spacing: -0.01em;
            line-height: 1.3;
        }

        .course-code {
            font-family: 'SF Mono', 'Fira Code', 'monospace';
            font-size: 0.9em;
            color: var(--primary-color);
            margin-bottom: 15px;
            font-weight: 500;
        }

        .course-meta {
            display: flex;
            align-items: center;
            gap: 8px;
            color: var(--text-secondary);
            font-size: 0.9em;
            margin-bottom: 20px;
        }

        .course-meta svg {
            width: 18px;
            height: 18px;
            color: var(--primary-color);
        }

        .course-card-footer {
            margin-top: auto;
            padding-top: 20px;
            border-top: 1px solid rgba(0, 0, 0, 0.06);
        }

        .course-card-content a {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
            color: white;
            background: var(--primary-color);
            padding: 12px 24px;
            border-radius: 10px;
            font-weight: 600;
            font-size: 0.95em;
            transition: var(--transition);
            box-shadow: 0 2px 8px rgba(102, 126, 234, 0.3);
        }

        .course-card-content a:hover {
            background: var(--primary-dark);
            box-shadow: 0 4px 12px rgba(102, 126, 234, 0.4);
            transform: translateY(-2px);
        }

        .course-card-content a svg {
            width: 18px;
            height: 18px;
            transition: transform 0.2s ease;
        }

        .course-card-content a:hover svg {
            transform: translateX(4px);
        }

        .empty-state {
            text-align: center;
            padding: 80px 20px;
            color: var(--text-secondary);
        }

        .empty-state svg {
            width: 120px;
            height: 120px;
            margin-bottom: 24px;
            color: var(--text-light);
        }

        .empty-state h3 {
            font-size: 1.5em;
            color: var(--text-primary);
            margin-bottom: 12px;
        }

        .empty-state p {
            font-size: 1.1em;
        }

        @media (max-width: 768px) {
            .page-container {
                padding: 40px 20px;
            }

            .page-header {
                font-size: 2em;
            }

            .courses-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>

<%@ include file="header/navbar.jsp" %>

<div class="page-container">
    <h1 class="page-header">Các Khóa Học Của Tôi</h1>
    <p class="page-subtitle">Quản lý và theo dõi tiến độ học tập của bạn</p>

    <c:if test="${empty courses}">
        <div class="empty-state">
            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.747 0 3.332.477 4.5 1.253v13C19.832 18.477 18.247 18 16.5 18c-1.746 0-3.332.477-4.5 1.253" />
            </svg>
            <h3>Chưa có khóa học nào</h3>
            <p>Bạn chưa được ghi danh vào khóa học nào. Hãy liên hệ với giảng viên để được thêm vào lớp học.</p>
        </div>
    </c:if>

    <div class="courses-grid">
        <c:forEach var="course" items="${courses}">
            <div class="course-card">
                <div class="course-card-image" style="background-image: url('https://source.unsplash.com/random/500x300/?education,technology&sig=${course.id}')"></div>
                <div class="course-card-content">
                    <h3><c:out value="${course.tenLop}" /></h3>
                    <p class="course-code"><c:out value="${course.maLop}" /></p>
                    <div class="course-meta">
                        <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z" />
                        </svg>
                        <strong><c:out value="${course.lecturerName}" /></strong>
                    </div>
                    <div class="course-card-footer">
                        <a href="${pageContext.request.contextPath}/student/course_details?id=${course.id}">
                            <span>Xem Chi Tiết</span>
                            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7" />
                            </svg>
                        </a>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>
</div>

</body>
</html>
