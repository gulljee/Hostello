<%@ page import="java.util.List" %>
<%@ page import="com.hostel.model.Room" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hostello - Book Room</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <style>
        /* Modal backdrop */
        #confirmModal {
            display: none;
            position: fixed; inset: 0; z-index: 50;
            background: rgba(15, 23, 42, 0.5);
            backdrop-filter: blur(3px);
            align-items: center; justify-content: center;
        }
        #confirmModal.active { display: flex; }

        /* Countdown ring */
        @keyframes shrink {
            from { stroke-dashoffset: 0; }
            to   { stroke-dashoffset: 113; } /* circumference = 2π×18 ≈ 113 */
        }
        #countdownRing {
            animation: shrink 5s linear forwards;
            stroke-dasharray: 113;
            stroke-dashoffset: 0;
            transform: rotate(-90deg);
            transform-origin: center;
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

        <div class="mb-8">
            <h1 class="text-2xl sm:text-3xl font-bold text-slate-900 mb-1">Select Your Room</h1>
            <p class="text-gray-500">Browse available spaces in Hostello and submit a booking request.</p>
        </div>

        <%-- Alerts --%>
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

        <% if("same_room_error".equals(request.getParameter("msg"))) { %>
            Swal.fire({
                ...swalConfig,
                icon: 'error',
                title: 'Oops...',
                text: 'You are already assigned to this room.'
            });
        <% } %>
        <% if("already_pending".equals(request.getParameter("msg"))) { %>
            Swal.fire({
                ...swalConfig,
                icon: 'warning',
                title: 'Pending Request',
                html: 'You already have a <strong>pending request</strong>. Please wait for admin approval.'
            });
        <% } %>
        </script>

        <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-5">
            <% List<Room> rooms = (List<Room>) request.getAttribute("rooms");
               if(rooms != null) {
                   for(Room r : rooms) {
                       boolean isFull = "Full".equals(r.getStatus());
            %>
            <div class="bg-white border border-gray-200 rounded-xl p-6 shadow-sm hover:shadow-md transition duration-200 flex flex-col <%= !isFull ? "cursor-pointer" : "cursor-not-allowed" %>"
                 onclick="<% if(!isFull) { %>window.location.href='room-details?roomId=<%= r.getId() %>'<% } %>">

                <div class="flex justify-between items-start mb-5">
                    <div>
                        <h3 class="text-xl font-bold text-slate-900">Room <%= r.getRoomNumber() %></h3>
                        <p class="text-xs text-gray-400 mt-0.5">Click card to view roommates</p>
                    </div>
                    <% if(!isFull) { %>
                        <span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-emerald-100 text-emerald-700">Available</span>
                    <% } else { %>
                        <span class="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-slate-100 text-slate-500">Full</span>
                    <% } %>
                </div>

                <div class="flex items-center gap-2 text-sm text-gray-500 mb-6">
                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0z"></path>
                    </svg>
                    <span>Capacity: <strong><%= r.getCapacity() %></strong> students</span>
                </div>

                <div class="mt-auto flex flex-col sm:flex-row gap-2" onclick="event.stopPropagation();">
                    <a href="room-details?roomId=<%= r.getId() %>"
                        class="w-full sm:w-1/2 flex justify-center items-center border border-slate-300 text-slate-700 hover:bg-slate-50 font-medium py-2.5 rounded-lg transition text-sm">
                        Room Details
                    </a>
                    <% if(isFull) { %>
                        <button disabled class="w-full sm:w-1/2 bg-slate-100 text-slate-400 font-medium py-2.5 rounded-lg text-sm cursor-not-allowed">Room Full</button>
                    <% } else { %>
                        <button type="button"
                            onclick="openConfirm(<%= r.getId() %>, '<%= r.getRoomNumber() %>')"
                            class="w-full sm:w-1/2 bg-slate-900 text-white font-medium py-2.5 rounded-lg hover:bg-slate-800 transition text-sm">
                            Book Room
                        </button>
                    <% } %>
                </div>
            </div>
            <% } } else { %>
                <p class="text-gray-500 col-span-full text-center py-16">No rooms found in the system.</p>
            <% } %>
        </div>
    </div>

    <!-- ===== CONFIRMATION MODAL ===== -->
    <div id="confirmModal">
        <div class="bg-white rounded-2xl shadow-xl border border-gray-200 w-[calc(100%-2rem)] max-w-sm p-7">
            <!-- Header -->
            <div class="flex items-center justify-between mb-1">
                <h2 class="text-lg font-bold text-slate-900">Confirm Booking</h2>
                <!-- Countdown ring -->
                <div class="relative w-10 h-10 flex items-center justify-center">
                    <svg width="40" height="40" viewBox="0 0 40 40">
                        <circle cx="20" cy="20" r="18" fill="none" stroke="#e2e8f0" stroke-width="3"></circle>
                        <circle id="countdownRing" cx="20" cy="20" r="18" fill="none"
                                stroke="#0f172a" stroke-width="3" stroke-linecap="round"></circle>
                    </svg>
                    <span id="countdownNum" class="absolute text-xs font-bold text-slate-700">5</span>
                </div>
            </div>

            <p class="text-sm text-gray-500 mb-1">You are about to request:</p>
            <p class="text-base font-semibold text-slate-800 mb-5" id="modalRoomLabel">Room —</p>

            <p class="text-xs text-gray-400 mb-6">This will send a booking request to the admin. You cannot have more than one pending request at a time.</p>

            <div class="flex gap-3">
                <button id="cancelBtn"
                    onclick="closeConfirm()"
                    class="flex-1 border border-gray-200 text-slate-600 font-medium py-2.5 rounded-lg hover:bg-slate-50 transition text-sm">
                    No, go back
                </button>
                <form id="bookForm" action="book-room" method="post" class="flex-1">
                    <input type="hidden" name="roomId" id="modalRoomId">
                    <button type="submit" id="confirmBtn"
                        class="w-full bg-slate-900 text-white font-medium py-2.5 rounded-lg hover:bg-slate-800 transition text-sm">
                        Yes, book it
                    </button>
                </form>
            </div>
        </div>
    </div>

    <script>
        let countdownTimer = null;
        let autoCloseTimer = null;

        function openConfirm(roomId, roomNumber) {
            document.getElementById('modalRoomId').value    = roomId;
            document.getElementById('modalRoomLabel').textContent = 'Room ' + roomNumber;

            // Reset countdown ring animation
            const ring = document.getElementById('countdownRing');
            ring.style.animation = 'none';
            ring.getBoundingClientRect(); // force reflow
            ring.style.animation = 'shrink 5s linear forwards';

            // Reset number
            let secs = 5;
            document.getElementById('countdownNum').textContent = secs;

            clearInterval(countdownTimer);
            clearTimeout(autoCloseTimer);

            // Tick down the number
            countdownTimer = setInterval(() => {
                secs--;
                document.getElementById('countdownNum').textContent = secs;
                if (secs <= 0) clearInterval(countdownTimer);
            }, 1000);

            // Auto-close after 5 s if no action
            autoCloseTimer = setTimeout(() => {
                closeConfirm();
            }, 5000);

            document.getElementById('confirmModal').classList.add('active');
        }

        function closeConfirm() {
            clearInterval(countdownTimer);
            clearTimeout(autoCloseTimer);
            document.getElementById('confirmModal').classList.remove('active');
        }

        // Close on backdrop click
        document.getElementById('confirmModal').addEventListener('click', function(e) {
            if (e.target === this) closeConfirm();
        });
    </script>
</body>
</html>
