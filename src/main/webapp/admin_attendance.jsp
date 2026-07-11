<%@ page import="com.hostel.model.User" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    User user = (User) session.getAttribute("currentUser");
    if (user == null || !user.getRole().equalsIgnoreCase("ADMIN")) {
        response.sendRedirect("login.jsp");
        return;
    }
    String meal = (String) request.getAttribute("meal");
    List<Map<String, Object>> records = (List<Map<String, Object>>) request.getAttribute("records");

    long attended = 0;
    if (records != null) {
        for (Map<String, Object> r : records) {
            if (Boolean.TRUE.equals(r.get("attended"))) attended++;
        }
    }
    int total = records == null ? 0 : records.size();
    String mealLabel = "AFTERNOON".equals(meal) ? "Afternoon" : "Evening";
    String mealTime  = "AFTERNOON".equals(meal) ? "1:30 PM – 2:30 PM" : "5:30 PM – 6:30 PM";
    String mealIcon  = "AFTERNOON".equals(meal) ? "☀️" : "🌙";
%>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hostello – <%= mealLabel %> Attendance</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>

<body class="bg-gradient-to-br from-slate-50 to-gray-100 text-slate-800 font-sans min-h-screen">

    <!-- Nav -->
    <nav class="border-b border-gray-200 px-4 sm:px-8 py-4 flex justify-between items-center bg-white/80 backdrop-blur-sm sticky top-0 z-10 shadow-sm">
        <div class="flex items-center gap-3">
            <span class="text-2xl font-bold text-slate-900 tracking-tight">Hostello.</span>
            <span class="bg-slate-100 text-slate-700 text-xs px-2.5 py-1 rounded-md font-semibold uppercase"><%= user.getRole() %></span>
        </div>
        <div class="flex items-center gap-2 sm:gap-4">
            <a href="dashboard.jsp" class="text-sm text-slate-600 hover:text-slate-900 font-medium border border-slate-200 px-3 sm:px-4 py-2 rounded-lg hover:bg-slate-50 transition">← Dashboard</a>
            <a href="logout" class="text-sm text-red-600 hover:text-red-700 font-medium border border-red-200 px-3 sm:px-4 py-2 rounded-lg hover:bg-red-50 transition">Logout</a>
        </div>
    </nav>

    <div class="max-w-4xl mx-auto px-4 sm:px-8 py-8">

        <!-- Header -->
        <div class="mb-8">
            <div class="flex items-center gap-3 mb-1">
                <span class="text-3xl"><%= mealIcon %></span>
                <h1 class="text-2xl sm:text-3xl font-bold text-slate-900"><%= mealLabel %> Mess Attendance</h1>
            </div>
            <p class="text-gray-500 ml-12">Today's attendance window: <span class="font-medium text-slate-700"><%= mealTime %></span></p>
        </div>

        <!-- Summary Cards -->
        <div class="grid grid-cols-3 gap-4 mb-8">
            <div class="bg-white border border-gray-200 rounded-xl p-5 shadow-sm text-center">
                <p class="text-3xl font-bold text-slate-900"><%= total %></p>
                <p class="text-sm text-gray-500 mt-1">Total Students</p>
            </div>
            <div class="bg-white border border-emerald-200 rounded-xl p-5 shadow-sm text-center">
                <p class="text-3xl font-bold text-emerald-600"><%= attended %></p>
                <p class="text-sm text-gray-500 mt-1">Present</p>
            </div>
            <div class="bg-white border border-red-200 rounded-xl p-5 shadow-sm text-center">
                <p class="text-3xl font-bold text-red-500"><%= (total - attended) %></p>
                <p class="text-sm text-gray-500 mt-1">Absent / Not Marked</p>
            </div>
        </div>

        <!-- Search -->
        <div class="mb-4">
            <input type="text" id="searchInput" onkeyup="filterTable()" placeholder="Search by student name…"
                class="w-full sm:w-80 border border-gray-300 rounded-lg px-4 py-2 text-sm focus:outline-none focus:border-slate-400 focus:ring-2 focus:ring-slate-200 transition">
        </div>

        <!-- Attendance Table -->
        <div class="bg-white border border-gray-200 rounded-xl shadow-sm overflow-hidden">
            <table class="w-full text-sm" id="attendanceTable">
                <thead class="bg-slate-50 border-b border-gray-200">
                    <tr>
                        <th class="text-left px-6 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider">#</th>
                        <th class="text-left px-6 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider">Student Name</th>
                        <th class="text-left px-6 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider">Status</th>
                        <th class="text-left px-6 py-3 text-xs font-semibold text-gray-500 uppercase tracking-wider">Submitted</th>
                    </tr>
                </thead>
                <tbody class="divide-y divide-gray-100">
                    <% if (records == null || records.isEmpty()) { %>
                        <tr>
                            <td colspan="4" class="text-center py-12 text-gray-400">No student records found.</td>
                        </tr>
                    <% } else { int idx = 1; for (Map<String, Object> r : records) {
                        boolean isAttended = Boolean.TRUE.equals(r.get("attended"));
                        boolean isSaved    = Boolean.TRUE.equals(r.get("saved"));
                    %>
                        <tr class="hover:bg-slate-50 transition">
                            <td class="px-6 py-4 text-gray-400 font-medium"><%= idx++ %></td>
                            <td class="px-6 py-4 font-medium text-slate-800"><%= r.get("name") %></td>
                            <td class="px-6 py-4">
                                <% if (!isSaved) { %>
                                    <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-semibold bg-amber-50 text-amber-700 border border-amber-200">
                                        ⏳ Not Marked
                                    </span>
                                <% } else if (isAttended) { %>
                                    <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-semibold bg-emerald-50 text-emerald-700 border border-emerald-200">
                                        ✓ Present
                                    </span>
                                <% } else { %>
                                    <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-semibold bg-red-50 text-red-600 border border-red-200">
                                        ✕ Absent
                                    </span>
                                <% } %>
                            </td>
                            <td class="px-6 py-4 text-gray-400 text-xs">
                                <%= isSaved ? "Yes" : "Pending" %>
                            </td>
                        </tr>
                    <% } } %>
                </tbody>
            </table>
        </div>

        <p class="text-xs text-gray-400 mt-4 text-right">Showing attendance for today's <%= mealLabel.toLowerCase() %> mess session.</p>
    </div>

    <script>
        function filterTable() {
            const input = document.getElementById('searchInput').value.toLowerCase();
            const rows  = document.querySelectorAll('#attendanceTable tbody tr');
            rows.forEach(function(row) {
                const name = row.cells[1] ? row.cells[1].textContent.toLowerCase() : '';
                row.style.display = name.includes(input) ? '' : 'none';
            });
        }
    </script>

</body>
</html>
