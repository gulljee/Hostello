package com.hostel.controller;

import com.hostel.dao.MessAttendanceDAO;
import com.hostel.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.List;
import java.util.Map;

@WebServlet("/admin-attendance")
public class AdminAttendanceServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        User user = (User) session.getAttribute("currentUser");
        if (!user.getRole().equalsIgnoreCase("ADMIN")) {
            response.sendRedirect("dashboard.jsp");
            return;
        }

        String meal = request.getParameter("meal");
        if (meal == null || (!meal.equals("AFTERNOON") && !meal.equals("EVENING"))) {
            response.sendRedirect("dashboard.jsp");
            return;
        }

        MessAttendanceDAO dao = new MessAttendanceDAO();
        List<Map<String, Object>> records = dao.getAllStudentsAttendanceToday(meal);

        request.setAttribute("records", records);
        request.setAttribute("meal", meal);
        request.getRequestDispatcher("admin_attendance.jsp").forward(request, response);
    }
}
