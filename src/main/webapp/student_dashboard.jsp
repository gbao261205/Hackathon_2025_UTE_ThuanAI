<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    String userRole = (String) session.getAttribute("userRole");
    if (!"student".equals(userRole)) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    // In a real app, you'd get the user object from the session
    // User currentUser = (User) session.getAttribute("currentUser");
    // String studentName = "Student"; // Placeholder
    String studentName = (String) session.getAttribute("studentName"); // Lấy tên sinh viên từ session
    if (studentName == null) {
        studentName = "Student"; // Giá trị mặc định nếu không tìm thấy
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Student Dashboard</title>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <style>
        :root {
            --primary-gradient: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            --secondary-gradient: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
            --tertiary-gradient: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
            --background: #f8f9fa;
            --card-bg: #ffffff;
            --text-primary: #1a202c;
            --text-secondary: #718096;
            --shadow-sm: 0 2px 8px rgba(0, 0, 0, 0.05);
            --shadow-md: 0 4px 16px rgba(0, 0, 0, 0.08);
            --shadow-lg: 0 8px 32px rgba(0, 0, 0, 0.12);
            --border-radius: 16px;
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

        .dashboard-container {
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

        .welcome-section {
            margin-bottom: 50px;
        }

        .welcome-header {
            font-size: 3em;
            font-weight: 700;
            color: var(--text-primary);
            margin-bottom: 10px;
            letter-spacing: -0.02em;
        }

        .welcome-subtitle {
            font-size: 1.2em;
            color: var(--text-secondary);
            font-weight: 400;
        }

        .dashboard-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(340px, 1fr));
            gap: 30px;
        }

        .dashboard-card {
            background: var(--card-bg);
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-sm);
            padding: 0;
            overflow: hidden;
            transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            position: relative;
            border: 1px solid rgba(0, 0, 0, 0.05);
        }

        .dashboard-card::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 5px;
            background: var(--primary-gradient);
            opacity: 0;
            transition: opacity 0.3s ease;
        }

        .dashboard-card:nth-child(2)::before {
            background: var(--secondary-gradient);
        }

        .dashboard-card:nth-child(3)::before {
            background: var(--tertiary-gradient);
        }

        .dashboard-card:hover {
            transform: translateY(-8px);
            box-shadow: var(--shadow-lg);
        }

        .dashboard-card:hover::before {
            opacity: 1;
        }

        .card-icon {
            width: 100%;
            height: 180px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: var(--primary-gradient);
            position: relative;
            overflow: hidden;
        }

        .dashboard-card:nth-child(2) .card-icon {
            background: var(--secondary-gradient);
        }

        .dashboard-card:nth-child(3) .card-icon {
            background: var(--tertiary-gradient);
        }

        .card-icon svg {
            width: 80px;
            height: 80px;
            color: white;
            opacity: 0.95;
            filter: drop-shadow(0 4px 8px rgba(0, 0, 0, 0.1));
            transition: transform 0.3s ease;
        }

        .dashboard-card:hover .card-icon svg {
            transform: scale(1.1) rotate(5deg);
        }

        .card-content {
            padding: 30px;
        }

        .card-content h3 {
            font-size: 1.6em;
            font-weight: 700;
            color: var(--text-primary);
            margin-bottom: 12px;
            letter-spacing: -0.01em;
        }

        .card-content p {
            color: var(--text-secondary);
            font-size: 1em;
            line-height: 1.6;
            margin-bottom: 24px;
        }

        .card-link {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
            color: #667eea;
            font-weight: 600;
            font-size: 0.95em;
            transition: all 0.2s ease;
            padding: 12px 24px;
            border-radius: 10px;
            background: rgba(102, 126, 234, 0.1);
        }

        .dashboard-card:nth-child(2) .card-link {
            color: #f5576c;
            background: rgba(245, 87, 108, 0.1);
        }

        .dashboard-card:nth-child(3) .card-link {
            color: #00f2fe;
            background: rgba(0, 242, 254, 0.1);
        }

        .card-link:hover {
            transform: translateX(4px);
            background: rgba(102, 126, 234, 0.15);
        }

        .dashboard-card:nth-child(2) .card-link:hover {
            background: rgba(245, 87, 108, 0.15);
        }

        .dashboard-card:nth-child(3) .card-link:hover {
            background: rgba(0, 242, 254, 0.15);
        }

        .card-link svg {
            width: 18px;
            height: 18px;
            transition: transform 0.2s ease;
        }

        .card-link:hover svg {
            transform: translateX(4px);
        }

        @media (max-width: 768px) {
            .dashboard-container {
                padding: 40px 20px;
            }

            .welcome-header {
                font-size: 2em;
            }

            .dashboard-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>
</head>
<body>

    <%@ include file="header/navbar.jsp" %>

    <div class="dashboard-container">
        <div class="welcome-section">
            <h1 class="welcome-header">Xin chào, <%= studentName %>!</h1>
            <p class="welcome-subtitle">Chào mừng bạn trở lại với không gian học tập của mình</p>
        </div>

        <div class="dashboard-grid">
            <div class="dashboard-card">
                <div class="card-icon">
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.747 0 3.332.477 4.5 1.253v13C19.832 18.477 18.247 18 16.5 18c-1.746 0-3.332.477-4.5 1.253" />
                    </svg>
                </div>
                <div class="card-content">
                    <h3>Các Khóa Học Của Tôi</h3>
                    <p>Xem các khóa học đã đăng ký, tài liệu học tập và thông báo mới nhất từ giảng viên.</p>
                    <a href="${pageContext.request.contextPath}/student/courses" class="card-link">
                        <span>Truy cập khóa học</span>
                        <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7" />
                        </svg>
                    </a>
                </div>
            </div>

            <div class="dashboard-card">
                <div class="card-icon">
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" />
                    </svg>
                </div>
                <div class="card-content">
                    <h3>Ghi Chú Của Tôi</h3>
                    <p>Tạo, quản lý và xem lại các ghi chú cá nhân. Nhận gợi ý thông minh từ AI.</p>
                    <a href="${pageContext.request.contextPath}/student/notes" class="card-link">
                        <span>Mở ghi chú</span>
                        <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7" />
                        </svg>
                    </a>
                </div>
            </div>

            <div class="dashboard-card">
                <div class="card-icon">
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z" />
                    </svg>
                </div>
                <div class="card-content">
                    <h3>Lịch Trình Của Tôi</h3>
                    <p>Kiểm tra thời khóa biểu, deadline sắp tới và các sự kiện quan trọng.</p>
                    <a href="${pageContext.request.contextPath}/schedule" class="card-link">
                        <span>Xem lịch trình</span>
                        <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5l7 7-7 7" />
                        </svg>
                    </a>
                </div>
            </div>
        </div>
    </div>

</body>
</html>
