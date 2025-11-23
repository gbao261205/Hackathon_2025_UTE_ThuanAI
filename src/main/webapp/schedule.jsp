<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.YearMonth" %>
<%@ page import="java.time.format.TextStyle" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.time.ZoneId" %>
<%@ page import="Model.ScheduleItem" %>
<%@ page import="Model.DeadlineItem" %>

<%
    // --- PHẦN LOGIC JAVA TRONG JSP ---
    // Lấy tháng và năm hiện tại hoặc từ request parameters
    int currentMonth = LocalDate.now().getMonthValue();
    int currentYear = LocalDate.now().getYear();

    String monthParam = request.getParameter("month");
    String yearParam = request.getParameter("year");

    if (monthParam != null && !monthParam.isEmpty()) {
        currentMonth = Integer.parseInt(monthParam);
    }
    if (yearParam != null && !yearParam.isEmpty()) {
        currentYear = Integer.parseInt(yearParam);
    }

    // Điều chỉnh tháng/năm nếu vượt quá giới hạn
    if (currentMonth > 12) {
        currentMonth = 1;
        currentYear++;
    } else if (currentMonth < 1) {
        currentMonth = 12;
        currentYear--;
    }

    YearMonth yearMonth = YearMonth.of(currentYear, currentMonth);
    LocalDate firstDayOfMonth = yearMonth.atDay(1);
    LocalDate lastDayOfMonth = yearMonth.atEndOfMonth();
    int daysInMonth = yearMonth.lengthOfMonth();

    // Xác định ngày trong tuần của ngày đầu tiên của tháng (1=Thứ Hai, 7=Chủ Nhật)
    // Java DayOfWeek: MONDAY(1) -> SUNDAY(7)
    int firstDayOfWeekValue = firstDayOfMonth.getDayOfWeek().getValue(); // 1 for Monday, 7 for Sunday

    // Tạo danh sách các ngày để hiển thị trên lịch (bao gồm cả ngày của tháng trước/sau nếu cần)
    List<LocalDate> calendarDays = new ArrayList<>();

    // Thêm các ngày của tháng trước để lấp đầy tuần đầu tiên
    LocalDate dayToAdd = firstDayOfMonth.minusDays(firstDayOfWeekValue - 1); // Start from Monday
    for (int i = 0; i < firstDayOfWeekValue - 1; i++) {
        calendarDays.add(dayToAdd);
        dayToAdd = dayToAdd.plusDays(1);
    }

    // Thêm các ngày trong tháng hiện tại
    for (int i = 0; i < daysInMonth; i++) {
        calendarDays.add(firstDayOfMonth.plusDays(i));
    }

    // Thêm các ngày của tháng sau để lấp đầy tuần cuối cùng
    while (calendarDays.size() % 7 != 0) {
        calendarDays.add(calendarDays.get(calendarDays.size() - 1).plusDays(1));
    }

    pageContext.setAttribute("currentMonth", currentMonth);
    pageContext.setAttribute("currentYear", currentYear);
    pageContext.setAttribute("yearMonth", yearMonth);
    pageContext.setAttribute("calendarDays", calendarDays);
    pageContext.setAttribute("today", LocalDate.now());

    // Để hiển thị tên tháng bằng tiếng Việt
    Locale vietnameseLocale = new Locale("vi", "VN");
    String monthNameVietnamese = firstDayOfMonth.getMonth().getDisplayName(TextStyle.FULL, vietnameseLocale);
    pageContext.setAttribute("monthNameVietnamese", monthNameVietnamese);

    // Lấy scheduleList và deadlineList từ request (đã được set bởi Servlet)
    @SuppressWarnings("unchecked")
    List<ScheduleItem> scheduleList = (List<ScheduleItem>) request.getAttribute("scheduleList");
    @SuppressWarnings("unchecked")
    List<DeadlineItem> deadlineList = (List<DeadlineItem>) request.getAttribute("deadlineList");

    if (scheduleList == null) {
        scheduleList = new ArrayList<>();
    }
    if (deadlineList == null) {
        deadlineList = new ArrayList<>();
    }
    // Publish to page scope for EL usage
    pageContext.setAttribute("scheduleList", scheduleList);
    pageContext.setAttribute("deadlineList", deadlineList);
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Thời Khóa Biểu</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --primary-color: #667eea;
            --secondary-color: #764ba2;
            --text-color: #333;
            --light-text-color: #6c757d;
            --background-color: #f8f9fa;
            --card-background: #fff;
            --border-color: #e9ecef;
            --accent-blue: #e7f5ff;
            --accent-green: #e6f7f0;
            --accent-purple: #f3e8fd;
            --accent-orange: #fff4e6;
            --accent-pink: #fceef2;
            --deadline-bg: #ffe0b2;
            --deadline-border: #e65100;
            --today-border: #0d6efd;
            --shadow-light: rgba(0, 0, 0, 0.05);
            --shadow-medium: rgba(0, 0, 0, 0.1);
        }

        body {
            font-family: 'Inter', sans-serif;
            background-color: var(--background-color);
            color: var(--text-color);
            margin: 0;
            padding: 0;
            line-height: 1.6;
        }

        .dashboard-container {
            display: flex;
            max-width: 1400px;
            margin: 2rem auto;
            gap: 2rem;
            padding: 0 2rem;
        }

        .timetable-section {
            flex: 1;
            min-width: 600px;
        }

        .timetable-header h2 {
            margin: 0 0 0.5rem 0;
            font-size: 2rem;
            color: var(--text-color);
        }

        .timetable-header p {
            color: var(--light-text-color);
            margin-bottom: 1.5rem;
            font-size: 1rem;
        }

        .calendar-controls {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
            background-color: var(--card-background);
            padding: 1rem 1.5rem;
            border-radius: 12px;
            box-shadow: 0 2px 8px var(--shadow-light);
        }

        .calendar-controls h3 {
            margin: 0;
            font-size: 1.5rem;
            font-weight: 600;
            color: var(--primary-color);
        }

        .calendar-controls .controls {
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }

        .calendar-controls .controls a {
            text-decoration: none;
            color: var(--primary-color);
            font-weight: 700;
            font-size: 1.2rem;
            padding: 0.2rem 0.6rem;
            border-radius: 6px;
            transition: background-color 0.2s ease;
        }

        .calendar-controls .controls a:hover {
            background-color: rgba(102, 126, 234, 0.1);
        }

        .today-btn {
            background-color: var(--primary-color);
            color: white;
            padding: 0.6rem 1.2rem;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 500;
            font-size: 0.9rem;
            transition: background-color 0.2s ease, transform 0.2s ease;
        }

        .today-btn:hover {
            background-color: var(--secondary-color);
            transform: translateY(-1px);
        }

        .calendar-grid {
            display: grid;
            grid-template-columns: repeat(7, 1fr);
            gap: 0.75rem;
        }

        .day-header {
            text-align: center;
            font-weight: 600;
            color: var(--light-text-color);
            padding-bottom: 0.75rem;
            font-size: 0.9rem;
        }

        .day {
            background-color: var(--card-background);
            border: 1px solid var(--border-color);
            border-radius: 10px;
            height: 160px; /* Chiều cao cố định cho tất cả các ô */
            padding: 0.75rem;
            position: relative;
            display: flex;
            flex-direction: column;
            transition: all 0.2s ease;
            box-shadow: 0 1px 4px var(--shadow-light);
            overflow: hidden; /* Ẩn nội dung tràn ra ngoài */
        }

        .day:hover {
            box-shadow: 0 4px 12px var(--shadow-medium);
        }

        .day.current-month {
            background-color: #fdfdff; /* Slightly different background for current month */
        }

        .day.today {
            border: 2px solid var(--today-border);
            box-shadow: 0 0 0 2px rgba(13, 110, 253, 0.2);
        }

        .day-number {
            font-weight: 600;
            margin-bottom: 0.5rem;
            text-align: right;
            padding-right: 0.2rem;
            font-size: 1.1rem;
            color: var(--text-color);
            flex-shrink: 0; /* Không co lại */
        }

        .day.other-month .day-number {
            color: var(--border-color);
        }

        .day-events {
            flex: 1;
            overflow-y: auto; /* Cho phép cuộn nếu có nhiều sự kiện */
            overflow-x: hidden;
            display: flex;
            flex-direction: column;
            gap: 0.4rem;
            padding-right: 0.2rem;
        }

        /* Tùy chỉnh thanh cuộn */
        .day-events::-webkit-scrollbar {
            width: 4px;
        }

        .day-events::-webkit-scrollbar-track {
            background: transparent;
        }

        .day-events::-webkit-scrollbar-thumb {
            background: var(--border-color);
            border-radius: 2px;
        }

        .day-events::-webkit-scrollbar-thumb:hover {
            background: var(--light-text-color);
        }

        .class-item, .deadline-item {
            padding: 0.5rem 0.6rem;
            border-radius: 6px;
            font-size: 0.75rem;
            line-height: 1.3;
            box-shadow: 0 1px 3px rgba(0,0,0,0.08);
            flex-shrink: 0; /* Không co lại */
            word-wrap: break-word; /* Xuống dòng khi text quá dài */
            white-space: normal; /* Cho phép xuống dòng */
        }

        .class-item strong, .class-item span {
            display: block;
            margin-bottom: 0.1rem;
            word-wrap: break-word;
        }

        .class-item strong {
            font-weight: 600;
            font-size: 0.8rem;
        }

        .deadline-item strong {
            display: block;
            margin-bottom: 0.1rem;
            word-wrap: break-word;
            font-weight: 600;
            font-size: 0.8rem;
        }

        .deadline-item span {
            display: block;
            margin-bottom: 0.1rem;
            word-wrap: break-word;
        }

        .class-item.class-blue { background-color: var(--accent-blue); color: #0056b3; }
        .class-item.class-green { background-color: var(--accent-green); color: #004d40; }
        .class-item.class-purple { background-color: var(--accent-purple); color: #49126d; }
        .class-item.class-orange { background-color: var(--accent-orange); color: #7a2e00; }
        .class-item.class-pink { background-color: var(--accent-pink); color: #8c173e; }

        .deadline-item {
            background-color: var(--deadline-bg);
            color: var(--deadline-border);
            border-left: 4px solid var(--deadline-border);
        }
        .deadline-item strong {
            font-weight: 600;
            font-size: 0.85rem;
        }

        /* Sidebar styles */
        .sidebar-section {
            width: 350px;
            display: flex;
            flex-direction: column;
            gap: 1.5rem;
        }

        .sidebar-section h3 {
            margin: 0;
            font-size: 1.3rem;
            color: var(--text-color);
            border-bottom: 2px solid var(--primary-color);
            padding-bottom: 0.5rem;
            margin-bottom: 1rem;
            font-weight: 600;
        }

        .stats-container {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 1rem;
            margin-bottom: 1rem;
        }

        .stat-box {
            background-color: var(--card-background);
            padding: 1.2rem;
            border-radius: 12px;
            text-align: center;
            box-shadow: 0 2px 8px var(--shadow-light);
            border: 1px solid var(--border-color);
        }

        .stat-box .number {
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary-color);
            margin-bottom: 0.2rem;
        }

        .stat-box .label {
            font-size: 0.9rem;
            color: var(--light-text-color);
        }

        .course-list, .deadline-list {
            background-color: var(--card-background);
            border-radius: 12px;
            padding: 1.5rem;
            box-shadow: 0 2px 8px var(--shadow-light);
            border: 1px solid var(--border-color);
        }

        .course-card {
            background-color: var(--background-color);
            border: 1px solid var(--border-color);
            border-radius: 10px;
            padding: 1rem;
            margin-bottom: 0.75rem;
            box-shadow: 0 1px 3px var(--shadow-light);
            transition: all 0.2s ease;
        }

        .course-card:hover {
            transform: translateY(-1px);
            box-shadow: 0 2px 6px var(--shadow-medium);
        }

        .course-card h4 {
            margin: 0 0 0.5rem 0;
            font-size: 1.1rem;
            color: var(--primary-color);
            font-weight: 600;
        }

        .course-card .course-code,
        .course-card .course-date,
        .course-card .course-lecturer {
            font-size: 0.85rem;
            color: var(--light-text-color);
            margin-bottom: 0.2rem;
        }
        .course-card .course-date:last-child {
            margin-bottom: 0;
        }

        .deadline-card {
            background-color: var(--background-color);
            border: 1px solid #ff6b6b; /* A distinct color for deadlines */
            border-left: 4px solid #ff6b6b;
            border-radius: 10px;
            padding: 1rem;
            margin-bottom: 0.75rem;
            box-shadow: 0 1px 3px var(--shadow-light);
            transition: all 0.2s ease;
        }
        .deadline-card:hover {
            transform: translateY(-1px);
            box-shadow: 0 2px 6px var(--shadow-medium);
        }
        .deadline-card h4 {
            margin: 0 0 0.5rem 0;
            font-size: 1.1rem;
            color: #ff6b6b;
            font-weight: 600;
        }
        .deadline-card .deadline-info {
            font-size: 0.85rem;
            color: var(--light-text-color);
            margin-bottom: 0.2rem;
        }
        .deadline-card .deadline-info:last-child {
            margin-bottom: 0;
        }

        @media (max-width: 1024px) {
            .dashboard-container {
                flex-direction: column;
                padding: 0 1rem;
            }
            .timetable-section {
                min-width: unset;
                width: 100%;
            }
            .sidebar-section {
                width: 100%;
            }
            .calendar-grid {
                gap: 0.5rem;
            }
            .day {
                height: 140px; /* Chiều cao cố định cho tablet */
            }
            .day-number {
                font-size: 1rem;
            }
            .class-item, .deadline-item {
                font-size: 0.7rem;
                padding: 0.4rem 0.5rem;
            }
            .class-item strong, .deadline-item strong {
                font-size: 0.75rem;
            }
        }

        @media (max-width: 768px) {
            .dashboard-container {
                margin: 1rem auto;
                gap: 1rem;
            }
            .timetable-header h2 {
                font-size: 1.5rem;
            }
            .calendar-controls {
                flex-wrap: wrap;
                gap: 0.5rem;
                padding: 0.8rem 1rem;
            }
            .calendar-controls h3 {
                font-size: 1.2rem;
            }
            .today-btn {
                padding: 0.5rem 1rem;
                font-size: 0.85rem;
            }
            .day-header {
                font-size: 0.75rem;
                padding-bottom: 0.5rem;
            }
            .day {
                height: 120px; /* Chiều cao cố định cho mobile */
                padding: 0.5rem;
            }
            .day-number {
                font-size: 0.9rem;
                margin-bottom: 0.3rem;
            }
            .day-events {
                gap: 0.3rem;
            }
            .class-item, .deadline-item {
                font-size: 0.65rem;
                padding: 0.3rem 0.4rem;
            }
            .class-item strong, .deadline-item strong {
                font-size: 0.7rem;
            }
            .stat-box .number {
                font-size: 1.5rem;
            }
            .stat-box .label {
                font-size: 0.8rem;
            }
            .sidebar-section h3 {
                font-size: 1.1rem;
            }
            .course-card h4, .deadline-card h4 {
                font-size: 1rem;
            }
            .course-card .course-code, .course-card .course-date, .deadline-card .deadline-info {
                font-size: 0.8rem;
            }
        }
    </style>
</head>
<body>

    <%-- Include Navbar --%>
    <%@ include file="header/navbar.jsp" %>

    <main class="dashboard-container">
        <section class="timetable-section">
            <div class="timetable-header">
                <h2>Thời Khóa Biểu Của Tôi</h2>
                <p>Tổng quan lịch học và deadline trong tháng.</p>
            </div>

            <div class="calendar-controls">
                <%
                    int prevMonth = currentMonth - 1;
                    int prevYear = currentYear;
                    if (prevMonth < 1) {
                        prevMonth = 12;
                        prevYear--;
                    }
                    int nextMonth = currentMonth + 1;
                    int nextYear = currentYear;
                    if (nextMonth > 12) {
                        nextMonth = 1;
                        nextYear++;
                    }
                %>
                <h3><c:out value="${monthNameVietnamese}"/> <c:out value="${currentYear}"/></h3>
                <div class="controls">
                    <a href="?month=<%= prevMonth %>&year=<%= prevYear %>"><span>&lt;</span></a>
                    <a href="?month=<%= nextMonth %>&year=<%= nextYear %>"><span>&gt;</span></a>
                    <button class="today-btn" onclick="window.location.href='schedule'">Hôm nay</button>
                </div>
            </div>

            <div class="calendar-grid">
                <%-- Tiêu đề các thứ trong tuần --%>
                <c:set var="dayNames" value="${['Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy', 'Chủ Nhật']}" />
                <c:forEach var="dayName" items="${dayNames}">
                    <div class="day-header">${dayName}</div>
                </c:forEach>

                <%-- Lặp qua từng ngày để tạo các ô lịch --%>
                <c:forEach var="day" items="${calendarDays}">
                    <%
                        LocalDate day = (LocalDate) pageContext.getAttribute("day");
                        LocalDate today = (LocalDate) pageContext.getAttribute("today");
                        int currentMonthValue = (Integer) pageContext.getAttribute("currentMonth");
                        int currentYearValue = (Integer) pageContext.getAttribute("currentYear");

                        boolean isCurrentMonth = (day.getMonthValue() == currentMonthValue && day.getYear() == currentYearValue);
                        boolean isToday = day.isEqual(today);
                        boolean isOtherMonth = !isCurrentMonth;

                        String dayClasses = "day";
                        if (isCurrentMonth) dayClasses += " current-month";
                        if (isToday) dayClasses += " today";
                        if (isOtherMonth) dayClasses += " other-month";
                    %>
                    <div class="<%= dayClasses %>">
                        <div class="day-number"><%= day.getDayOfMonth() %></div>

                        <div class="day-events">
                            <%-- Hiển thị lịch học (COURSE_SCHEDULE) --%>
                            <%
                                for (ScheduleItem scheduleItem : scheduleList) {
                                    LocalDate scheduleDate = scheduleItem.getDate();
                                    if (scheduleDate.isEqual(day)) {
                            %>
                                    <div class="class-item <%= scheduleItem.getColor() %>">
                                        <strong><%= scheduleItem.getCourseName() %></strong>
                                        <span>
                                            <fmt:formatDate value="<%= scheduleItem.getStartTime() %>" pattern="HH:mm" /> -
                                            <fmt:formatDate value="<%= scheduleItem.getEndTime() %>" pattern="HH:mm" />
                                        </span>
                                        <% if (scheduleItem.getRoomName() != null && !scheduleItem.getRoomName().isEmpty()) { %>
                                            <span>Phòng <%= scheduleItem.getRoomName() %></span>
                                        <% } %>
                                    </div>
                            <%
                                    }
                                }
                            %>

                            <%-- Hiển thị deadline (DEADLINE_SCHEMA) --%>
                            <%
                                for (DeadlineItem deadlineItem : deadlineList) {
                                    // Chuyển đổi LocalDateTime sang Date để tương thích với fmt:formatDate
                                    // Hoặc sử dụng deadlineItem.getDeadlineTime() trực tiếp nếu fmt:formatDate hỗ trợ LocalDateTime
                                    // Hiện tại, tôi sẽ chuyển đổi để tránh lỗi
                                    java.util.Date deadlineDate = java.util.Date.from(deadlineItem.getDeadlineTime().atZone(ZoneId.systemDefault()).toInstant());
                                    LocalDate localDeadlineDate = deadlineItem.getDeadlineTime().toLocalDate();

                                    if (localDeadlineDate.isEqual(day)) {
                            %>
                                    <div class="deadline-item">
                                        <strong><%= deadlineItem.getTitle() %></strong>
                                        <% if (deadlineItem.getDescription() != null && !deadlineItem.getDescription().isEmpty()) { %>
                                            <span><%= deadlineItem.getDescription() %></span>
                                        <% } %>
                                        <% if (deadlineItem.getCourseId() != 0) { %> <%-- Kiểm tra nếu có courseId --%>
                                            <span>Môn ID: <%= deadlineItem.getCourseId() %></span>
                                        <% } %>
                                    </div>
                            <%
                                    }
                                }
                            %>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </section>

        <aside class="sidebar-section">
            <!-- Statistics -->
            <div class="stats-container">
                <div class="stat-box">
                    <div class="number"><c:out value="${scheduleList.size() > 0 ? 'có' : '0'}" /></div>
                    <div class="label">Sự kiện hôm nay</div>
                </div>
                <div class="stat-box">
                    <div class="number"><%= scheduleList.size() + deadlineList.size() %></div>
                    <div class="label">Tổng sự kiện</div>
                </div>
            </div>

            <!-- Courses -->
            <div class="course-list">
                <h3>Các Khóa Học</h3>
                <%
                    // Lấy danh sách các khóa học từ scheduleList (từ session hoặc request)
                    java.util.Set<String> displayedCourses = new java.util.HashSet<>();
                    for (ScheduleItem item : scheduleList) {
                        String courseName = item.getCourseName();
                        if (!displayedCourses.contains(courseName)) {
                            displayedCourses.add(courseName);
                %>
                    <div class="course-card">
                        <h4><%= courseName %></h4>
                        <div class="course-code">Phòng: <%= item.getRoomName() != null ? item.getRoomName() : "Chưa xác định" %></div>
                        <div class="course-date">
                            Thời gian:
                            <fmt:formatDate value="<%= item.getStartTime() %>" pattern="HH:mm" /> -
                            <fmt:formatDate value="<%= item.getEndTime() %>" pattern="HH:mm" />
                        </div>
                        <div class="course-date">Ngày: <%= item.getDate().getDayOfWeek().getDisplayName(java.time.format.TextStyle.FULL, new java.util.Locale("vi", "VN")) %></div>
                    </div>
                <%
                        }
                    }
                    if (displayedCourses.isEmpty()) {
                %>
                    <div class="course-card">
                        <p style="color: var(--light-text-color); margin: 0;">Không có khóa học nào trong tháng này.</p>
                    </div>
                <%
                    }
                %>
            </div>

            <!-- Upcoming Deadlines -->
            <div class="deadline-list">
                <h3>Deadline Sắp Tới</h3>
                <%
                    if (deadlineList != null && !deadlineList.isEmpty()) {
                        for (DeadlineItem deadline : deadlineList) {
                %>
                    <div class="deadline-card">
                        <h4><%= deadline.getTitle() %></h4>
                        <div class="deadline-info">
                            <fmt:formatDate value="<%= java.util.Date.from(deadline.getDeadlineTime().atZone(ZoneId.systemDefault()).toInstant()) %>" pattern="dd/MM/yyyy HH:mm" />
                        </div>
                        <% if (deadline.getDescription() != null && !deadline.getDescription().isEmpty()) { %>
                            <div class="deadline-info"><%= deadline.getDescription() %></div>
                        <% } %>
                        <% if (deadline.getCourseId() != 0) { %> <%-- Kiểm tra nếu có courseId --%>
                            <div class="deadline-info">Môn ID: <%= deadline.getCourseId() %></div>
                        <% } %>
                    </div>
                <%
                        }
                    } else {
                %>
                    <div class="deadline-card">
                        <p style="color: var(--light-text-color); margin: 0;">Không có deadline trong tháng này.</p>
                    </div>
                <%
                    }
                %>
            </div>
        </aside>
    </main>
</body>
</html>
