<%@ page import="com.hostel.model.User" %>
    <%@ page contentType="text/html;charset=UTF-8" language="java" %>
        <% User user=(User) session.getAttribute("currentUser"); if(user==null) { response.sendRedirect("login.jsp");
            return; } %>
            <!DOCTYPE html>
            <html lang="en">

            <head>
                <meta name="viewport" content="width=device-width, initial-scale=1.0">
                <title>Hostello - Dashboard</title>
                <script src="https://cdn.tailwindcss.com"></script>
            </head>

            <body class="bg-gradient-to-br from-slate-50 to-gray-100 text-slate-800 font-sans min-h-screen">

                <nav
                    class="border-b border-gray-200 px-4 sm:px-8 py-4 flex justify-between items-center bg-white/80 backdrop-blur-sm sticky top-0 z-10 shadow-sm">
                    <div class="flex items-center gap-3">
                        <span class="text-2xl font-bold text-slate-900 tracking-tight">Hostello.</span>
                        <span
                            class="bg-slate-100 text-slate-700 text-xs px-2.5 py-1 rounded-md font-semibold uppercase">
                            <%= user.getRole() %>
                        </span>
                    </div>
                    <div class="flex items-center gap-2 sm:gap-4">
                        <span class="hidden sm:inline text-sm text-gray-600">Welcome, <b class="capitalize">
                                <%= user.getFullName() %>
                            </b></span>
                        <a href="logout"
                            class="text-sm text-red-600 hover:text-red-700 font-medium border border-red-200 px-3 sm:px-4 py-2 rounded-lg hover:bg-red-50 transition">Logout</a>
                    </div>
                </nav>

                <div class="max-w-5xl mx-auto px-4 sm:px-8 py-6 sm:py-8 mt-2 sm:mt-6">
                    <h1 class="text-2xl sm:text-3xl font-bold text-slate-900 mb-2">Dashboard</h1>
                    <p class="text-gray-500 mb-8 sm:mb-10">Manage your hostel activities efficiently.</p>

                    <div class="grid grid-cols-1 md:grid-cols-2 gap-6">

                        <%-- ADMIN PANEL --%>
                            <% if(user.getRole().equalsIgnoreCase("ADMIN")) { %>
                                <a href="manage-rooms"
                                    class="group block p-8 bg-white border border-gray-200 rounded-xl hover:border-slate-300 hover:shadow-xl transition duration-300">
                                    <div
                                        class="h-12 w-12 bg-slate-100 rounded-lg flex items-center justify-center mb-4 group-hover:bg-slate-900 transition">
                                        <svg class="w-6 h-6 text-slate-600 group-hover:text-white transition"
                                            fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                                d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6" ></path>
                                        </svg>
                                    </div>
                                    <h3 class="text-xl font-bold text-slate-900 mb-2">Manage Rooms</h3>
                                    <p class="text-gray-500 text-sm">Add new rooms, update capacity, and monitor
                                        occupancy.</p>
                                </a>

                                <a href="view-applications"
                                    class="group block p-8 bg-white border border-gray-200 rounded-xl hover:border-slate-300 hover:shadow-xl transition duration-300">
                                    <div
                                        class="h-12 w-12 bg-slate-100 rounded-lg flex items-center justify-center mb-4 group-hover:bg-slate-900 transition">
                                        <svg class="w-6 h-6 text-slate-600 group-hover:text-white transition"
                                            fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                                d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" ></path>
                                        </svg>
                                    </div>
                                    <h3 class="text-xl font-bold text-slate-900 mb-2">View Applications</h3>
                                    <p class="text-gray-500 text-sm">Review student requests and approve or reject
                                        allocations.</p>
                                </a>

                                <%-- ADMIN INBOX --%>
                                    <a href="chat"
                                        class="group block p-8 bg-white border border-gray-200 rounded-xl hover:border-slate-300 hover:shadow-xl transition duration-300">
                                        <div
                                            class="h-12 w-12 bg-slate-100 rounded-lg flex items-center justify-center mb-4 group-hover:bg-slate-900 transition">
                                            <svg class="w-6 h-6 text-slate-600 group-hover:text-white transition"
                                                viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                                                <path
                                                    d="M20 12C20 16.4183 16.4183 20 12 20C10.5937 20 9.27223 19.6372 8.12398 19C7.53267 18.6719 4.48731 20.4615 3.99998 20C3.44096 19.4706 5.4583 16.6708 5.07024 16C4.38956 14.8233 3.99999 13.4571 3.99999 12C3.99999 7.58172 7.58171 4 12 4C16.4183 4 20 7.58172 20 12Z"
                                                    stroke="currentColor" stroke-width="2" stroke-linejoin="round" ></path>
                                            </svg>
                                        </div>
                                        <h3 class="text-xl font-bold text-slate-900 mb-2">Inbox</h3>
                                        <p class="text-gray-500 text-sm">View and respond to student complaints and
                                            messages from the hostel inbox.</p>
                                    </a>

                                    <%-- MESS MENU --%>
                                        <div
                                            class="group block p-8 bg-white border border-gray-200 rounded-xl hover:border-slate-300 hover:shadow-xl transition duration-300 cursor-pointer">
                                            <div
                                                class="h-12 w-12 bg-slate-100 rounded-lg flex items-center justify-center mb-4 group-hover:bg-slate-900 transition">
                                                <svg class="w-6 h-6 text-slate-600 group-hover:text-white transition"
                                                    viewBox="0 -4.83 52 52" xmlns="http://www.w3.org/2000/svg">
                                                    <g transform="translate(-788.946 -1785.428)">
                                                        <path
                                                            d="M814.946,1793.095a24,24,0,0,0-24,24h48A24,24,0,0,0,814.946,1793.095Z"
                                                            fill="none" stroke="currentColor" stroke-linecap="round"
                                                            stroke-linejoin="round" stroke-width="4" ></path>
                                                        <line x2="48" transform="translate(790.946 1825.761)"
                                                            fill="none" stroke="currentColor" stroke-linecap="round"
                                                            stroke-linejoin="round" stroke-width="4" ></line>
                                                        <line y2="5.667" transform="translate(814.946 1787.428)"
                                                            fill="none" stroke="currentColor" stroke-linecap="round"
                                                            stroke-linejoin="round" stroke-width="4" ></line>
                                                    </g>
                                                </svg>
                                            </div>
                                            <h3 class="text-xl font-bold text-slate-900 mb-2">Mess Menu</h3>
                                            <p class="text-gray-500 text-sm mb-4">Upload the weekly mess menu for
                                                students to see.</p>
                                            <div class="flex flex-wrap gap-2">
                                                <button onclick="document.getElementById('messMenuInput').click()"
                                                    class="bg-slate-800 hover:bg-slate-900 text-white px-4 py-2 rounded-lg text-sm font-medium transition">Upload
                                                    Menu</button>
                                                <button onclick="viewMessMenu()"
                                                    class="border border-slate-300 text-slate-700 hover:bg-slate-50 px-4 py-2 rounded-lg text-sm font-medium transition">View
                                                    Menu</button>
                                                <button id="viewAttendanceBtn" onclick="viewAttendance()"
                                                    class="border border-emerald-300 text-emerald-700 hover:bg-emerald-50 px-4 py-2 rounded-lg text-sm font-medium transition">View
                                                    Attendance</button>
                                                <input type="file" id="messMenuInput" accept="image/*" class="hidden"
                                                    onchange="handleMessMenuUpload(event)">
                                            </div>
                                        </div>
                                        <% } %>

                                            <%-- STUDENT PANEL --%>
                                                <% if(user.getRole().equals("STUDENT")) { %>
                                                    <a href="book-room"
                                                        class="group block p-8 bg-white border border-gray-200 rounded-xl hover:border-slate-300 hover:shadow-xl transition duration-300">
                                                        <div
                                                            class="h-12 w-12 bg-slate-100 rounded-lg flex items-center justify-center mb-4 group-hover:bg-slate-900 transition">
                                                            <svg class="w-6 h-6 text-slate-600 group-hover:text-white transition"
                                                                fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                                                <path stroke-linecap="round" stroke-linejoin="round"
                                                                    stroke-width="2"
                                                                    d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6" ></path>
                                                            </svg>
                                                        </div>
                                                        <h3 class="text-xl font-bold text-slate-900 mb-2">Book a Room
                                                        </h3>
                                                        <p class="text-gray-500 text-sm">Browse available rooms and
                                                            submit your
                                                            booking request.</p>
                                                    </a>

                                                    <div
                                                        class="group block p-8 bg-white border border-gray-200 rounded-xl hover:border-slate-300 hover:shadow-xl transition duration-300 cursor-pointer">
                                                        <div
                                                            class="h-12 w-12 bg-slate-100 rounded-lg flex items-center justify-center mb-4 group-hover:bg-slate-900 transition">
                                                            <svg class="w-6 h-6 text-slate-600 group-hover:text-white transition"
                                                                viewBox="0 -4.83 52 52"
                                                                xmlns="http://www.w3.org/2000/svg">
                                                                <g transform="translate(-788.946 -1785.428)">
                                                                    <path
                                                                        d="M814.946,1793.095a24,24,0,0,0-24,24h48A24,24,0,0,0,814.946,1793.095Z"
                                                                        fill="none" stroke="currentColor"
                                                                        stroke-linecap="round" stroke-linejoin="round"
                                                                        stroke-width="4" ></path>
                                                                    <line x2="48"
                                                                        transform="translate(790.946 1825.761)"
                                                                        fill="none" stroke="currentColor"
                                                                        stroke-linecap="round" stroke-linejoin="round"
                                                                        stroke-width="4" ></line>
                                                                    <line y2="5.667"
                                                                        transform="translate(814.946 1787.428)"
                                                                        fill="none" stroke="currentColor"
                                                                        stroke-linecap="round" stroke-linejoin="round"
                                                                        stroke-width="4" ></line>
                                                                </g>
                                                            </svg>
                                                        </div>
                                                        <h3 class="text-xl font-bold text-slate-900 mb-2">Mess
                                                            Attendance</h3>
                                                        <p class="text-gray-500 text-sm mb-4">View the menu add your
                                                            mess attendance for today</p>
                                                        <div class="flex gap-2">
                                                            <button onclick="viewMessMenu()"
                                                                class="border border-slate-300 text-slate-700 hover:bg-slate-50 px-4 py-2 rounded-lg text-sm font-medium transition">View
                                                                Menu</button>
                                                            <a href="mess-attendance"
                                                                class="bg-slate-800 hover:bg-slate-900 text-white px-4 py-2 rounded-lg text-sm font-medium transition text-center inline-block">Mess
                                                                Attendance</a>
                                                        </div>
                                                    </div>

                                                    <a href="my-status"
                                                        class="group block p-8 bg-white border border-gray-200 rounded-xl hover:border-slate-300 hover:shadow-xl transition duration-300">
                                                        <div
                                                            class="h-12 w-12 bg-slate-100 rounded-lg flex items-center justify-center mb-4 group-hover:bg-slate-900 transition">
                                                            <svg class="w-6 h-6 text-slate-600 group-hover:text-white transition"
                                                                fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                                                <path stroke-linecap="round" stroke-linejoin="round"
                                                                    stroke-width="2"
                                                                    d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2m-6 9l2 2 4-4" ></path>
                                                            </svg>
                                                        </div>
                                                        <h3 class="text-xl font-bold text-slate-900 mb-2">My Status</h3>
                                                        <p class="text-gray-500 text-sm">Check the status of your
                                                            current room
                                                            application.</p>
                                                    </a>

                                                    <a href="chat"
                                                        class="group block p-8 bg-white border border-gray-200 rounded-xl hover:border-slate-300 hover:shadow-xl transition duration-300">
                                                        <div
                                                            class="h-12 w-12 bg-slate-100 rounded-lg flex items-center justify-center mb-4 group-hover:bg-slate-900 transition">
                                                            <svg class="w-6 h-6 text-slate-600 group-hover:text-white transition"
                                                                fill="currentColor" viewBox="0 0 16 16"
                                                                xmlns="http://www.w3.org/2000/svg">
                                                                <path
                                                                    d="M2.678 11.894a1 1 0 0 1 .287.801 11 11 0 0 1-.398 2c1.395-.323 2.247-.697 2.634-.893a1 1 0 0 1 .71-.074A8 8 0 0 0 8 14c3.996 0 7-2.807 7-6s-3.004-6-7-6-7 2.808-7 6c0 1.468.617 2.83 1.678 3.894m-.493 3.905a22 22 0 0 1-.713.129c-.2.032-.352-.176-.273-.362a10 10 0 0 0 .244-.637l.003-.01c.248-.72.45-1.548.524-2.319C.743 11.37 0 9.76 0 8c0-3.866 3.582-7 8-7s8 3.134 8 7-3.582 7-8 7a9 9 0 0 1-2.347-.306c-.52.263-1.639.742-3.468 1.105" ></path>
                                                            </svg>
                                                        </div>
                                                        <h3 class="text-xl font-bold text-slate-900 mb-2">Hostel Issues?
                                                        </h3>
                                                        <p class="text-gray-500 text-sm">Contact the hostel clerk to get
                                                            your
                                                            problems solved.</p>
                                                    </a>

                                                    <a href="profile"
                                                        class="group block p-8 bg-white border border-gray-200 rounded-xl hover:border-slate-300 hover:shadow-xl transition duration-300">
                                                        <div
                                                            class="h-12 w-12 bg-slate-100 rounded-lg flex items-center justify-center mb-4 group-hover:bg-slate-900 transition">
                                                            <svg class="w-6 h-6 text-slate-600 group-hover:text-white transition"
                                                                fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                                                <path stroke-linecap="round" stroke-linejoin="round"
                                                                    stroke-width="2"
                                                                    d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z" ></path>
                                                            </svg>
                                                        </div>
                                                        <h3 class="text-xl font-bold text-slate-900 mb-2">My Profile
                                                        </h3>
                                                        <p class="text-gray-500 text-sm">View and update your personal
                                                            information.</p>
                                                    </a>
                                                    <% } %>

                    </div>
                </div>

                <!-- Modal for Mess Menu -->
                <div id="messMenuModal"
                    class="hidden fixed inset-0 z-50 flex items-center justify-center bg-black/60 backdrop-blur-sm"
                    onclick="closeMessMenu(event)">
                    <img id="messMenuImage" src="" class="max-w-[90%] max-h-[90vh] rounded-lg shadow-2xl"
                        onclick="event.stopPropagation()">
                </div>

                <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
                <script>
                    const Toast = Swal.mixin({
                        timer: 5000,
                        showConfirmButton: false,
                        timerProgressBar: true,
                        backdrop: 'rgba(15, 23, 42, 0.5)',
                        customClass: {
                            popup: 'rounded-2xl shadow-xl border border-gray-200 max-w-sm p-7',
                            title: 'text-lg font-bold text-slate-900',
                            htmlContainer: 'text-sm text-gray-500 mt-2'
                        }
                    });
                    async function handleMessMenuUpload(event) {
                        const file = event.target.files[0];
                        if (file) {
                            const formData = new FormData();
                            formData.append('menuImage', file);
                            try {
                                const response = await fetch('upload-mess-menu', {
                                    method: 'POST',
                                    body: formData
                                });
                                if (response.ok) {
                                    Toast.fire({ icon: 'success', title: 'Mess menu uploaded successfully!' });
                                } else {
                                    Toast.fire({ icon: 'error', title: 'Failed to upload menu.' });
                                }
                            } catch (e) {
                                Toast.fire({ icon: 'error', title: 'Error uploading menu.' });
                            }
                        }
                    }

                    async function viewMessMenu() {
                        try {
                            const response = await fetch('upload-mess-menu');
                            if (response.ok) {
                                const url = await response.text();
                                document.getElementById('messMenuImage').src = url + "?t=" + new Date().getTime();
                                document.getElementById('messMenuModal').classList.remove('hidden');
                            } else {
                                Toast.fire({ icon: 'error', title: 'Failed to load menu.' });
                            }
                        } catch (e) {
                            Toast.fire({ icon: 'error', title: 'No mess menu uploaded yet or error loading.' });
                        }
                    }

                    function closeMessMenu(event) {
                        document.getElementById('messMenuModal').classList.add('hidden');
                    }

                    function viewAttendance() {
                        const now = new Date();
                        const h = now.getHours();
                        const m = now.getMinutes();
                        const totalMins = h * 60 + m;

                        // Afternoon window: 13:30 – 14:30 (90 min to 150 min past midnight)
                        const afternoonStart = 13 * 60 + 30;
                        const afternoonEnd   = 14 * 60 + 30;
                        // Evening window: 17:30 – 18:30
                        const eveningStart   = 17 * 60 + 30;
                        const eveningEnd     = 18 * 60 + 30;

                        const inAfternoon = totalMins >= afternoonStart && totalMins < afternoonEnd;
                        const inEvening   = totalMins >= eveningStart   && totalMins < eveningEnd;

                        if (inAfternoon) {
                            window.location.href = 'admin-attendance?meal=AFTERNOON';
                        } else if (inEvening) {
                            window.location.href = 'admin-attendance?meal=EVENING';
                        } else {
                            // Determine what the next window is for a helpful message
                            let nextWindow = '';
                            if (totalMins < afternoonStart) {
                                nextWindow = 'Afternoon attendance is viewable from 1:30 PM to 2:30 PM.';
                            } else if (totalMins < eveningStart) {
                                nextWindow = 'Evening attendance is viewable from 5:30 PM to 6:30 PM.';
                            } else {
                                nextWindow = 'Attendance viewing opens again tomorrow at 1:30 PM.';
                            }
                            Swal.fire({
                                icon: 'info',
                                title: 'Please Wait',
                                text: 'Students are still marking their attendance. ' + nextWindow,
                                confirmButtonColor: '#1e293b',
                                customClass: {
                                    popup: 'rounded-2xl shadow-xl border border-gray-200 max-w-sm p-7',
                                    title: 'text-lg font-bold text-slate-900',
                                    htmlContainer: 'text-sm text-gray-500 mt-2'
                                }
                            });
                        }
                    }
                </script>
            </body>

            </html>
