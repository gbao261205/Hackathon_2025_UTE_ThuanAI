<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <title>Trang Chủ - Thuần AI</title>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <style>
        :root {
            --primary-color: #667eea;
            --primary-dark: #5568d3;
            --background: #f8f9fa;
            --card-bg: #ffffff;
            --text-primary: #1a202c;
            --text-secondary: #718096;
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

        .hero-section {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: #fff;
            text-align: center;
            padding: 120px 40px;
        }

        .hero-section h1 {
            font-size: 3.8em;
            font-weight: 800;
            margin-bottom: 20px;
            letter-spacing: -0.03em;
            text-shadow: 0 2px 8px rgba(0,0,0,0.2);
        }

        .hero-section p {
            font-size: 1.3em;
            max-width: 700px;
            margin: 0 auto 40px auto;
            opacity: 0.9;
            font-weight: 400;
        }

        .cta-button {
            display: inline-block;
            background-color: #fff;
            color: var(--primary-color);
            padding: 16px 36px;
            text-decoration: none;
            border-radius: 12px;
            font-size: 1.1em;
            font-weight: 700;
            transition: var(--transition);
            box-shadow: var(--shadow-md);
        }

        .cta-button:hover {
            background-color: #f0f2ff;
            transform: translateY(-4px);
            box-shadow: var(--shadow-lg);
        }

        .content-section {
            padding: 80px 40px;
            max-width: 1400px;
            margin: 0 auto;
            text-align: center;
        }

        .content-section h2 {
            font-size: 2.8em;
            font-weight: 700;
            margin-bottom: 20px;
            color: var(--text-primary);
        }
        
        .content-section .section-subtitle {
            font-size: 1.2em;
            color: var(--text-secondary);
            margin-bottom: 60px;
            max-width: 600px;
            margin-left: auto;
            margin-right: auto;
        }

        .features-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            gap: 30px;
            text-align: left;
        }

        .feature-card {
            background: var(--card-bg);
            border-radius: var(--border-radius);
            box-shadow: var(--shadow-sm);
            padding: 35px;
            transition: var(--transition);
            border: 1px solid rgba(0, 0, 0, 0.05);
        }

        .feature-card:hover {
            transform: translateY(-8px);
            box-shadow: var(--shadow-lg);
        }
        
        .feature-icon {
            width: 50px;
            height: 50px;
            margin-bottom: 25px;
            color: var(--primary-color);
        }

        .feature-card h3 {
            font-size: 1.4em;
            font-weight: 700;
            color: var(--text-primary);
            margin-bottom: 15px;
        }
        
        .feature-card p {
            color: var(--text-secondary);
            font-size: 0.95em;
        }

        .site-footer {
            background-color: #1a202c;
            color: #a0aec0;
            text-align: center;
            padding: 40px 20px;
            margin-top: 60px;
        }
        
        @media (max-width: 768px) {
            .hero-section {
                padding: 80px 20px;
            }
            .hero-section h1 {
                font-size: 2.5em;
            }
            .content-section {
                padding: 60px 20px;
            }
            .content-section h2 {
                font-size: 2em;
            }
            .features-grid {
                grid-template-columns: 1fr;
            }
        }

    </style>
</head>
<body>

    <%@ include file="header/navbar.jsp" %>

    <div class="page-container">
        <main>
            <section class="hero-section">
                <h1>Nền Tảng Học Tập Thông Minh</h1>
                <p>Tối ưu hóa việc học của bạn với các công cụ ghi chú và quản lý tài liệu được hỗ trợ bởi AI.</p>
                <c:choose>
                    <c:when test="${not empty sessionScope.user}">
                        <%-- SỬA LỖI: Thêm logic kiểm tra vai trò của người dùng --%>
                        <c:choose>
                            <c:when test="${sessionScope.user.role == 'STUDENT'}">
                                <a href="${pageContext.request.contextPath}/student/dashboard" class="cta-button">Vào Bảng Điều Khiển</a>
                            </c:when>
                            <c:when test="${sessionScope.user.role == 'LECTURER'}">
                                <a href="${pageContext.request.contextPath}/lecturer_dashboard.jsp" class="cta-button">Vào Bảng Điều Khiển</a>
                            </c:when>
                            <c:when test="${sessionScope.user.role == 'ADMIN'}">
                                <a href="${pageContext.request.contextPath}/admin" class="cta-button">Vào Trang Quản Trị</a>
                            </c:when>
                            <c:otherwise>
                                <%-- Fallback cho các trường hợp khác --%>
                                <a href="${pageContext.request.contextPath}/login" class="cta-button">Đăng Nhập Lại</a>
                            </c:otherwise>
                        </c:choose>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/login" class="cta-button">Bắt Đầu Ngay</a>
                    </c:otherwise>
                </c:choose>
            </section>

            <section class="content-section">
                <h2>Tính Năng Nổi Bật</h2>
                <p class="section-subtitle">Khám phá cách Thuần AI giúp bạn học tập hiệu quả hơn mỗi ngày.</p>
                <div class="features-grid">
                    <div class="feature-card">
                        <div class="feature-icon">
                            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M9.663 17h4.673M12 3v1m6.364 1.636l-.707.707M21 12h-1M4 12H3m3.343-5.657l-.707-.707m2.828 9.9a5 5 0 117.072 0l-.548.547A3.374 3.374 0 0014 18.469V19a2 2 0 11-4 0v-.531c0-.895-.356-1.754-.988-2.386l-.548-.547z" />
                            </svg>
                        </div>
                        <h3>Gợi Ý Thông Minh</h3>
                        <p>AI phân tích ghi chú cá nhân của bạn để đề xuất các tài liệu và học liệu liên quan.</p>
                    </div>
                    <div class="feature-card">
                        <div class="feature-icon">
                             <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z" />
                            </svg>
                        </div>
                        <h3>Theo Dõi Deadline Tự Động</h3>
                        <p>Không bao giờ bỏ lỡ deadline. Hệ thống tự động trích xuất và lên lịch các hạn chót từ ghi chú của bạn.</p>
                    </div>
                    <div class="feature-card">
                        <div class="feature-icon">
                            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
                            </svg>
                        </div>
                        <h3>Quản Lý Thời Gian Tích Hợp</h3>
                        <p>Quản lý deadline, lịch học và sự kiện ở một nơi duy nhất, ngay từ ghi chú của bạn.</p>
                    </div>
                </div>
            </section>
        </main>

        <footer class="site-footer">
            <p>&copy; 2025 Thuần AI. Mọi quyền được bảo lưu.</p>
        </footer>
    </div>

</body>
</html>
