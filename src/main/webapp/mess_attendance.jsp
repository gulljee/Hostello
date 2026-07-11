<%@ page import="com.hostel.model.User" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.LocalTime" %>
<%@ page import="java.time.YearMonth" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="java.util.Set" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    User user = (User) session.getAttribute("currentUser");
    if(user == null || !user.getRole().equals("STUDENT")) {
        response.sendRedirect("login.jsp");
        return;
    }

    YearMonth yearMonth = YearMonth.now();
    int daysInMonth = yearMonth.lengthOfMonth();
    DateTimeFormatter formatter = DateTimeFormatter.ofPattern("EEE, MMM dd");

    @SuppressWarnings("unchecked")
    Set<String> savedAttendance = (Set<String>) request.getAttribute("savedAttendance");
    if (savedAttendance == null) savedAttendance = new java.util.HashSet<>();

    LocalDate today = LocalDate.now();
    LocalTime nowTime = LocalTime.now();
    LocalTime afternoonCutoff = LocalTime.of(13, 30);
    LocalTime eveningCutoff   = LocalTime.of(18, 30);
    int todayDay = today.getDayOfMonth();

    // Prices are fixed per day-of-week (Mon=1 … Sun=7) using a fixed seed,
    java.util.Random rng = new java.util.Random(0xC0FFEEL);
    int[] afternoonByWeekday = new int[8]; // index 1=Mon … 7=Sun
    int[] eveningByWeekday   = new int[8];
    for (int w = 1; w <= 7; w++) {
        afternoonByWeekday[w] = 100 + rng.nextInt(151); // 100-250
        eveningByWeekday[w]   = 100 + rng.nextInt(151);
    }
    // Build per-day lookup arrays for convenience in JSP loops
    int[] afternoonPrices = new int[daysInMonth + 1];
    int[] eveningPrices   = new int[daysInMonth + 1];
    for (int d = 1; d <= daysInMonth; d++) {
        int dow = yearMonth.atDay(d).getDayOfWeek().getValue(); // 1=Mon, 7=Sun
        afternoonPrices[d] = afternoonByWeekday[dow];
        eveningPrices[d]   = eveningByWeekday[dow];
    }

    // Calculate total bill from saved attendance
    int totalBill = 0;
    int attendedMeals = 0;
    for (int d = 1; d <= daysInMonth; d++) {
        if (savedAttendance.contains(d + "_AFTERNOON")) { totalBill += afternoonPrices[d]; attendedMeals++; }
        if (savedAttendance.contains(d + "_EVENING"))   { totalBill += eveningPrices[d];   attendedMeals++; }
    }

    // Server-side cutoff flags for today
    boolean aftCutoffPassed = nowTime.compareTo(afternoonCutoff) >= 0;
    boolean eveCutoffPassed = nowTime.compareTo(eveningCutoff)   >= 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hostello - Mess Attendance</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <style>
        .saved-tick {
            display: inline-flex; align-items: center; justify-content: center;
            width: 24px; height: 24px;
            background: #22c55e; border-radius: 50%;
            color: white; font-size: 13px; font-weight: bold; cursor: not-allowed;
        }
        .saved-cross {
            display: inline-flex; align-items: center; justify-content: center;
            width: 24px; height: 24px;
            background: #e5e7eb; border-radius: 50%;
            color: #9ca3af; font-size: 13px; cursor: not-allowed;
        }
        .locked-dash {
            display: inline-flex; align-items: center; justify-content: center;
            width: 24px; height: 24px;
            background: #f1f5f9; border-radius: 50%;
            color: #cbd5e1; font-size: 14px; cursor: not-allowed;
        }
        input[type="checkbox"].custom-cb {
            width: 18px; height: 18px;
            accent-color: #f97316;
            cursor: pointer;
        }
        input[type="checkbox"].custom-cb:disabled {
            cursor: not-allowed;
            opacity: 0.35;
        }
    </style>
</head>
<body class="bg-gradient-to-br from-slate-50 to-gray-100 text-slate-800 font-sans min-h-screen">

    <nav class="border-b border-gray-200 px-4 sm:px-8 py-4 flex justify-between items-center bg-white/80 backdrop-blur-sm sticky top-0 z-10 shadow-sm">
        <div class="flex items-center gap-3">
            <span class="text-2xl font-bold text-slate-900 tracking-tight">Hostello.</span>
            <span class="bg-slate-100 text-slate-700 text-xs px-2.5 py-1 rounded-md font-semibold uppercase">STUDENT</span>
        </div>
        <div class="flex items-center gap-2 sm:gap-4">
            <a href="dashboard.jsp" class="flex items-center gap-2 text-sm text-slate-700 font-medium border border-slate-300 px-3 sm:px-4 py-2 rounded-lg hover:bg-slate-50 transition">
                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24" width="16" height="16">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 19l-7-7m0 0l7-7m-7 7h18"></path>
                </svg>
                <span class="hidden sm:inline">Back to Dashboard</span>
            </a>
            <a href="logout" class="text-sm text-red-600 hover:text-red-700 font-medium border border-red-200 px-3 sm:px-4 py-2 rounded-lg hover:bg-red-50 transition">Logout</a>
        </div>
    </nav>

    <div class="max-w-5xl mx-auto px-4 sm:px-8 py-6 sm:py-8 mt-2 sm:mt-6">

        <div class="flex flex-col sm:flex-row sm:items-start sm:justify-between gap-4 mb-8">
            <div>
                <h1 class="text-2xl sm:text-3xl font-bold text-slate-900 mb-1">Mess Attendance</h1>
                <p class="text-gray-500 text-sm">Mark your meals for <strong><%= yearMonth.getMonth() %> <%= yearMonth.getYear() %></strong>. Prices vary daily.</p>
            </div>
            <!-- Bill summary -->
            <div class="bg-white border border-gray-200 rounded-xl px-6 py-4 min-w-[210px] shadow-sm">
                <p class="text-xs font-semibold text-gray-400 uppercase tracking-wider mb-1">Monthly Bill</p>
                <p class="text-2xl font-bold text-orange-600">Rs <%= totalBill %></p>
                <p class="text-xs text-gray-400 mt-1"><%= attendedMeals %> meal<%= attendedMeals != 1 ? "s" : "" %> attended</p>
            </div>
        </div>

        <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
        <script>
        const swalConfig = {
            timer: 5000,
            showConfirmButton: false,
            timerProgressBar: true,
            backdrop: 'rgba(15, 23, 42, 0.5)',
            customClass: {
                popup: 'rounded-2xl shadow-xl border border-gray-200 max-w-sm p-7',
                title: 'text-lg font-bold text-slate-900',
                htmlContainer: 'text-sm text-gray-500 mt-2'
            }
        };

        <% if(request.getParameter("success") != null) { %>
            Swal.fire({
                ...swalConfig,
                icon: 'success',
                title: 'Success!',
                text: 'Attendance saved successfully.'
            });
        <% } %>
        </script>

        <div class="bg-white border border-gray-200 rounded-xl shadow-sm overflow-hidden">
            <form action="mess-attendance" method="POST">
                <div class="overflow-x-auto">
                    <table class="w-full min-w-max text-left border-collapse text-sm whitespace-nowrap">
                        <thead>
                            <tr class="bg-slate-50 border-b border-gray-200 text-slate-500 font-semibold text-xs uppercase tracking-wide">
                                <th class="py-3.5 px-3 sm:px-6">Date</th>
                                <th class="py-3.5 px-3 sm:px-6 text-center">
                                    Afternoon
                                    <div class="text-gray-400 font-normal normal-case text-xs">until 1:30 PM</div>
                                </th>
                                <th class="py-3.5 px-3 sm:px-6 text-center">
                                    Evening
                                    <div class="text-gray-400 font-normal normal-case text-xs">until 6:30 PM</div>
                                </th>
                                <th class="py-3.5 px-3 sm:px-6 text-right">Day Bill</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-gray-100">
                        <% for(int i = 1; i <= daysInMonth; i++) {
                            LocalDate date = yearMonth.atDay(i);
                            boolean isToday  = date.isEqual(today);
                            boolean isFuture = date.isAfter(today);
                            boolean isPast   = date.isBefore(today);

                            boolean afternoonSaved    = savedAttendance.contains(i + "_AFTERNOON_SAVED");
                            boolean eveningSaved      = savedAttendance.contains(i + "_EVENING_SAVED");
                            boolean afternoonAttended = savedAttendance.contains(i + "_AFTERNOON");
                            boolean eveningAttended   = savedAttendance.contains(i + "_EVENING");

                            // Editable if not saved AND (future day, OR today before cutoff)
                            boolean afternoonEditable = !afternoonSaved && (isFuture || (isToday && !aftCutoffPassed));
                            boolean eveningEditable   = !eveningSaved   && (isFuture || (isToday && !eveCutoffPassed));

                            int aftPrice = afternoonPrices[i];
                            int evPrice  = eveningPrices[i];
                            int dayBill  = (afternoonAttended ? aftPrice : 0) + (eveningAttended ? evPrice : 0);

                            String rowBg = isToday ? "bg-orange-50" : "hover:bg-slate-50";
                        %>
                        <tr class="<%= rowBg %> transition-colors">
                            <td class="py-3.5 px-3 sm:px-6 font-medium <%= isToday ? "text-orange-700" : "text-slate-700" %>">
                                <%= date.format(formatter) %>
                                <% if(isToday) { %><span class="ml-2 text-xs bg-orange-100 text-orange-700 px-2 py-0.5 rounded-full font-semibold">Today</span><% } %>
                            </td>

                            <%-- AFTERNOON --%>
                            <td class="py-3.5 px-3 sm:px-6 text-center">
                                <div class="flex flex-col items-center gap-1.5">
                                    <% if(afternoonSaved) { %>
                                        <% if(afternoonAttended) { %><span class="saved-tick">&#10003;</span>
                                        <% } else { %><span class="saved-cross">&#10005;</span><% } %>
                                    <% } else if(afternoonEditable) { %>
                                        <input type="checkbox" name="afternoon_<%= i %>"
                                               id="aft_<%= i %>"
                                               class="custom-cb"
                                               data-day="<%= i %>"
                                               data-meal="afternoon">
                                    <% } else { %>
                                        <span class="locked-dash" title="Deadline passed">&mdash;</span>
                                    <% } %>
                                    <span class="text-xs text-gray-400 font-medium">Rs <%= aftPrice %></span>
                                </div>
                            </td>

                            <%-- EVENING --%>
                            <td class="py-3.5 px-3 sm:px-6 text-center">
                                <div class="flex flex-col items-center gap-1.5">
                                    <% if(eveningSaved) { %>
                                        <% if(eveningAttended) { %><span class="saved-tick">&#10003;</span>
                                        <% } else { %><span class="saved-cross">&#10005;</span><% } %>
                                    <% } else if(eveningEditable) { %>
                                        <input type="checkbox" name="evening_<%= i %>"
                                               id="eve_<%= i %>"
                                               class="custom-cb"
                                               data-day="<%= i %>"
                                               data-meal="evening">
                                    <% } else { %>
                                        <span class="locked-dash" title="Deadline passed">&mdash;</span>
                                    <% } %>
                                    <span class="text-xs text-gray-400 font-medium">Rs <%= evPrice %></span>
                                </div>
                            </td>

                            <%-- DAY BILL --%>
                            <td class="py-3.5 px-3 sm:px-6 text-right">
                                <% if(dayBill > 0) { %>
                                    <span class="font-semibold text-slate-700">Rs <%= dayBill %></span>
                                <% } else { %>
                                    <span class="text-gray-300">—</span>
                                <% } %>
                            </td>
                        </tr>
                        <% } %>
                        </tbody>
                        <tfoot>
                            <tr class="bg-slate-50 border-t-2 border-gray-200">
                                <td colspan="3" class="py-4 px-3 sm:px-6 font-semibold text-slate-700 text-sm">Total for <%= yearMonth.getMonth() %> <%= yearMonth.getYear() %></td>
                                <td class="py-4 px-3 sm:px-6 text-right font-bold text-slate-900">Rs <%= totalBill %></td>
                            </tr>
                        </tfoot>
                    </table>
                </div>

                <div class="p-6 bg-slate-50 border-t border-gray-200 flex flex-col sm:flex-row justify-between items-start sm:items-center gap-3">
                    <div class="flex flex-col gap-1 text-xs text-gray-400">
                        <div class="flex flex-wrap items-center gap-3">
                            <span class="flex items-center gap-1.5"><span class="saved-tick" style="width:16px;height:16px;font-size:10px;">&#10003;</span> Attended (locked)</span>
                            <span class="flex items-center gap-1.5"><span class="saved-cross" style="width:16px;height:16px;font-size:10px;">&#10005;</span> Not attended (locked)</span>
                            <span class="flex items-center gap-1.5"><span class="locked-dash" style="width:16px;height:16px;font-size:11px;">&mdash;</span> Deadline passed</span>
                        </div>
                        <p class="text-gray-400">Saved entries cannot be changed. Current server time: <strong class="text-slate-500"><%= String.format("%02d:%02d", nowTime.getHour(), nowTime.getMinute()) %></strong></p>
                    </div>
                    <button type="submit"
                        class="bg-orange-500 hover:bg-orange-600 text-white px-6 py-2.5 rounded-lg font-medium shadow-sm transition flex items-center gap-2 text-sm">
                        <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"></path></svg>
                        Save Attendance
                    </button>
                </div>
            </form>
        </div>
    </div>

    <script>
        // Only disable TODAY's checkboxes when the browser clock passes the cutoff.
        // Future-day checkboxes are never touched by this script.
        const TODAY_DAY = <%= todayDay %>;

        function enforceClientCutoffs() {
            const now = new Date();
            const h = now.getHours(), m = now.getMinutes();
            const totalMin = h * 60 + m;

            const aftPast = totalMin >= (13 * 60 + 30); // 13:30
            const evePast = totalMin >= (18 * 60 + 30); // 18:30

            const aftCb = document.getElementById('aft_' + TODAY_DAY);
            if (aftCb && aftPast) aftCb.disabled = true;

            const eveCb = document.getElementById('eve_' + TODAY_DAY);
            if (eveCb && evePast) eveCb.disabled = true;
        }

        setInterval(enforceClientCutoffs, 5000); // check every 5 seconds
        enforceClientCutoffs();
    </script>
</body>
</html>
