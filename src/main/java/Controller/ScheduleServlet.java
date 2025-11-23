package Controller;

import Model.ScheduleItem;
import Model.DeadlineItem;
import dao.ScheduleDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.time.LocalDate;
import java.util.List;

@WebServlet("/schedule") // Cấu hình URL cho Servlet này
public class ScheduleServlet extends HttpServlet {

    private ScheduleDAO scheduleDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        scheduleDAO = new ScheduleDAO();
        System.out.println("ScheduleServlet initialized. ScheduleDAO created.");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        System.out.println("ScheduleServlet: doGet method called.");

        // Lấy userId từ session
        Long userId = null;
        Object userIdObj = request.getSession().getAttribute("userId");

        if (userIdObj != null) {
            if (userIdObj instanceof Long) {
                userId = (Long) userIdObj;
            } else if (userIdObj instanceof Integer) {
                userId = ((Integer) userIdObj).longValue();
            }
        }

        if (userId == null) {
            // Nếu chưa đăng nhập, redirect về trang login
            System.out.println("ScheduleServlet: User not logged in. Redirecting to login.");
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        System.out.println("ScheduleServlet: Using userId = " + userId);

        // Lấy tháng và năm từ request parameters
        int month;
        int year;

        try {
            String monthParam = request.getParameter("month");
            String yearParam = request.getParameter("year");

            if (monthParam != null && !monthParam.isEmpty()) {
                month = Integer.parseInt(monthParam);
            } else {
                month = LocalDate.now().getMonthValue();
            }

            if (yearParam != null && !yearParam.isEmpty()) {
                year = Integer.parseInt(yearParam);
            } else {
                year = LocalDate.now().getYear();
            }

        } catch (NumberFormatException e) {
            // Nếu có lỗi parse, sử dụng tháng và năm hiện tại
            LocalDate today = LocalDate.now();
            month = today.getMonthValue();
            year = today.getYear();
            System.err.println("ScheduleServlet: Error parsing month/year parameters. Using current month/year. " + e.getMessage());
        }
        System.out.println("ScheduleServlet: Requesting schedule for Month = " + month + ", Year = " + year);


        // Lấy danh sách lịch học và deadline từ DAO
        List<ScheduleItem> scheduleList = scheduleDAO.getCourseSchedules(userId, month, year);
        List<DeadlineItem> deadlineList = scheduleDAO.getDeadlines(userId, month, year);

        System.out.println("ScheduleServlet: Retrieved " + scheduleList.size() + " course schedules.");
        System.out.println("ScheduleServlet: Retrieved " + deadlineList.size() + " deadlines.");


        // Đặt các danh sách vào request scope
        request.setAttribute("scheduleList", scheduleList);
        request.setAttribute("deadlineList", deadlineList);

        // Chuyển tiếp đến trang JSP
        System.out.println("ScheduleServlet: Forwarding to /schedule.jsp");
        request.getRequestDispatcher("/schedule.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doGet(request, response);
    }
}
