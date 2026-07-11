package com.hostel.controller;

import com.hostel.dao.MessAttendanceDAO;
import com.hostel.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.YearMonth;
import java.util.Set;

@WebServlet("/mess-attendance")
public class MessAttendanceServlet extends HttpServlet {

    // Afternoon cutoff: 1:30 PM
    private static final LocalTime AFTERNOON_CUTOFF = LocalTime.of(13, 30);
    // Evening cutoff: 6:30 PM
    private static final LocalTime EVENING_CUTOFF = LocalTime.of(18, 30);

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        User user = (User) session.getAttribute("currentUser");
        if (!user.getRole().equals("STUDENT")) {
            response.sendRedirect("dashboard.jsp");
            return;
        }

        // Load already-saved attendance for this student this month
        MessAttendanceDAO dao = new MessAttendanceDAO();
        Set<String> saved = dao.getStudentAttendanceThisMonth(user.getId());
        request.setAttribute("savedAttendance", saved);

        request.getRequestDispatcher("mess_attendance.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        User user = (User) session.getAttribute("currentUser");
        if (!user.getRole().equals("STUDENT")) {
            response.sendRedirect("dashboard.jsp");
            return;
        }

        MessAttendanceDAO dao = new MessAttendanceDAO();
        Set<String> alreadySaved = dao.getStudentAttendanceThisMonth(user.getId());

        YearMonth yearMonth = YearMonth.now();
        int daysInMonth = yearMonth.lengthOfMonth();
        int month = yearMonth.getMonthValue();
        int year  = yearMonth.getYear();
        LocalDate today = LocalDate.now();
        LocalTime now   = LocalTime.now();

        for (int i = 1; i <= daysInMonth; i++) {
            LocalDate date = yearMonth.atDay(i);
            boolean isToday  = date.isEqual(today);
            boolean isPast   = date.isBefore(today);
            boolean isFuture = date.isAfter(today);

            // ---- AFTERNOON ----
            if (!alreadySaved.contains(i + "_AFTERNOON_SAVED")) {
                boolean canSubmitAfternoon = isFuture
                        || (isToday && now.isBefore(AFTERNOON_CUTOFF));
                if (canSubmitAfternoon) {
                    boolean afternoon = "on".equals(request.getParameter("afternoon_" + i));
                    // Only insert if checked (don't lock unchecked future days)
                    if (afternoon) {
                        dao.saveMeal(user.getId(), i, month, year, "AFTERNOON", true);
                    }
                } else if (isPast) {
                    // Past days not submitted → lock as not attended
                    dao.saveMeal(user.getId(), i, month, year, "AFTERNOON", false);
                }
                // If today but past cutoff and not saved → will be auto-locked on next visit
            }

            // ---- EVENING ----
            if (!alreadySaved.contains(i + "_EVENING_SAVED")) {
                boolean canSubmitEvening = isFuture
                        || (isToday && now.isBefore(EVENING_CUTOFF));
                if (canSubmitEvening) {
                    boolean evening = "on".equals(request.getParameter("evening_" + i));
                    if (evening) {
                        dao.saveMeal(user.getId(), i, month, year, "EVENING", true);
                    }
                } else if (isPast) {
                    dao.saveMeal(user.getId(), i, month, year, "EVENING", false);
                }
            }
        }

        response.sendRedirect("mess-attendance?success=true");
    }
}
