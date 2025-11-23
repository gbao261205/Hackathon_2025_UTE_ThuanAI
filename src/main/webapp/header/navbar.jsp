<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>

<style>
    .navbar {
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        padding: 0;
        color: #fff;
        box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
        position: sticky;
        top: 0;
        z-index: 1000;
    }

    .navbar-container {
        max-width: 1400px;
        margin: 0 auto;
        display: flex;
        justify-content: space-between;
        align-items: center;
        padding: 16px 40px;
    }

    .navbar-logo a {
        color: #fff;
        text-decoration: none;
        font-weight: 700;
        font-size: 1.4em;
        letter-spacing: -0.02em;
        display: flex;
        align-items: center;
        gap: 10px;
        transition: all 0.2s ease;
    }

    .navbar-logo a:hover {
        opacity: 0.9;
        transform: translateY(-1px);
    }

    .navbar-menu {
        display: flex;
        align-items: center;
        gap: 12px;
    }

    .navbar-link {
        padding: 10px 18px;
        background-color: rgba(255, 255, 255, 0.15);
        color: #fff;
        text-decoration: none;
        border-radius: 10px;
        font-weight: 600;
        font-size: 0.9em;
        transition: all 0.2s cubic-bezier(0.4, 0, 0.2, 1);
        border: 1px solid rgba(255, 255, 255, 0.2);
        backdrop-filter: blur(10px);
    }

    .navbar-link:hover {
        background-color: rgba(255, 255, 255, 0.25);
        transform: translateY(-2px);
        box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
    }

    .navbar-link.primary {
        background-color: rgba(255, 255, 255, 0.95);
        color: #667eea;
    }

    .navbar-link.primary:hover {
        background-color: #fff;
        color: #5568d3;
    }

    .navbar-user {
        display: flex;
        align-items: center;
        gap: 15px;
    }

    .navbar-user-name {
        color: #fff;
        font-weight: 500;
        padding: 8px 16px;
        background-color: rgba(255, 255, 255, 0.1);
        border-radius: 20px;
        font-size: 0.9em;
        border: 1px solid rgba(255, 255, 255, 0.2);
    }

    .navbar-logout {
        padding: 10px 20px;
        background-color: rgba(244, 67, 54, 0.9);
        color: #fff;
        text-decoration: none;
        border-radius: 10px;
        font-weight: 600;
        font-size: 0.9em;
        transition: all 0.2s ease;
        border: 1px solid rgba(255, 255, 255, 0.2);
    }

    .navbar-logout:hover {
        background-color: #d32f2f;
        transform: translateY(-2px);
        box-shadow: 0 4px 12px rgba(244, 67, 54, 0.4);
    }

    @media (max-width: 768px) {
        .navbar-container {
            padding: 12px 20px;
            flex-wrap: wrap;
            gap: 10px;
        }

        .navbar-menu {
            order: 3;
            width: 100%;
            justify-content: flex-start;
            flex-wrap: wrap;
        }

        .navbar-user {
            order: 2;
        }

        .navbar-user-name {
            display: none;
        }
    }
</style>

<nav class="navbar">
    <div class="navbar-container">
        <div class="navbar-logo">
            <a href="${pageContext.request.contextPath}/">
                <svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" fill="currentColor" viewBox="0 0 16 16">
                    <path d="M5.5 2A3.5 3.5 0 0 0 2 5.5v5A3.5 3.5 0 0 0 5.5 14h5a3.5 3.5 0 0 0 3.5-3.5V8a.5.5 0 0 1 1 0v2.5a4.5 4.5 0 0 1-4.5 4.5h-5A4.5 4.5 0 0 1 1 10.5v-5A4.5 4.5 0 0 1 5.5 1H8a.5.5 0 0 1 0 1H5.5z"/>
                    <path d="M16 3a3 3 0 1 1-6 0 3 3 0 0 1 6 0z"/>
                </svg>
                Thuần AI
            </a>
        </div>

        <div class="navbar-menu">
            <c:if test="${not empty sessionScope.user}">
                
                <!-- Nếu là GIẢNG VIÊN -->
                <c:if test="${sessionScope.user.role.name() == 'LECTURER'}">
                    <a href="${pageContext.request.contextPath}/lecturer/courses" class="navbar-link">
                        Khóa học của tôi
                    </a>
                </c:if>

                <!-- Nếu là SINH VIÊN -->
                <c:if test="${sessionScope.user.role.name() == 'STUDENT'}">
                    <a href="${pageContext.request.contextPath}/" class="navbar-link">
                        Dashboard
                    </a>
                    <a href="${pageContext.request.contextPath}/student/courses" class="navbar-link">
                        Khóa học
                    </a>
                    <a href="${pageContext.request.contextPath}/student/notes" class="navbar-link">
                        Ghi chú
                    </a>
                </c:if>

                <div class="navbar-user">
                    <span class="navbar-user-name">
                        ${sessionScope.user.tenDayDu}
                    </span>
                    <a href="${pageContext.request.contextPath}/logout" class="navbar-logout">
                        Đăng xuất
                    </a>
                </div>

            </c:if>

            <!-- Nếu chưa đăng nhập -->
            <c:if test="${empty sessionScope.user}">
                <a href="${pageContext.request.contextPath}/login" class="navbar-link primary">
                    Đăng nhập
                </a>
            </c:if>

        </div>
    </div>
</nav>
