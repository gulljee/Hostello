<%@ page import="com.hostel.model.User" %>
<%@ page import="com.hostel.model.ChatMessage" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    User admin = (User) session.getAttribute("currentUser");
    if (admin == null || !"ADMIN".equalsIgnoreCase(admin.getRole())) {
        response.sendRedirect("login.jsp"); return;
    }
    List<User> students = (List<User>) request.getAttribute("students");
    List<ChatMessage> messages = (List<ChatMessage>) request.getAttribute("messages");
    User selectedStudent = (User) request.getAttribute("selectedStudent");
    Integer selectedStudentId = (Integer) request.getAttribute("selectedStudentId");
    SimpleDateFormat sdf = new SimpleDateFormat("hh:mm a");
    SimpleDateFormat dateFmt = new SimpleDateFormat("MMM dd, yyyy");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hostello Admin – Inbox</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        body {
            font-family: 'Inter', sans-serif;
            background: linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%);
            height: 100vh;
            overflow: hidden;
            display: flex;
            flex-direction: column;
        }

        /* ======= NAV ======= */
        nav {
            background: rgba(255,255,255,0.92);
            backdrop-filter: blur(12px);
            border-bottom: 1px solid #e2e8f0;
            padding: 0 2rem;
            height: 64px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            position: sticky;
            top: 0;
            z-index: 200;
            box-shadow: 0 1px 12px rgba(0,0,0,0.06);
        }
        .nav-brand { display: flex; align-items: center; gap: 10px; }
        .nav-brand .logo { font-size: 1.5rem; font-weight: 800; color: #0f172a; letter-spacing: -0.5px; }
        .nav-badge-admin { background: #f1f5f9; color: #334155; font-size: 0.75rem; font-weight: 600; padding: 4px 10px; border-radius: 6px; text-transform: uppercase; }
        .nav-right { display: flex; align-items: center; gap: 1rem; }
        .nav-right span { font-size: 0.875rem; color: #64748b; }
        .btn-back {
            display: flex; align-items: center; gap: 6px;
            font-size: 0.8rem; font-weight: 600; color: #475569;
            background: #f1f5f9; border: 1px solid #e2e8f0;
            padding: 6px 14px; border-radius: 8px; text-decoration: none;
            transition: all 0.2s;
        }
        .btn-back:hover { background: #e2e8f0; color: #0f172a; }

        /* ======= MOBILE RESPONSIVE ======= */
        @media (max-width: 1024px) {
            nav { padding: 0 1rem; }
            .nav-right span { display: none; }
            .nav-right { gap: 0.5rem; }

            .inbox-wrapper {
                margin: 0 !important;
                padding: 0 !important;
                height: calc(100vh - 64px) !important;
                max-width: none !important;
                width: 100% !important;
            }

            .sidebar {
                width: 100% !important;
                border-radius: 0 !important;
                border: none !important;
                height: 100% !important;
                max-height: none !important;
                box-shadow: none !important;
            }

            .chat-panel {
                width: 100% !important;
                border-radius: 0 !important;
                border: none !important;
                height: 100% !important;
                box-shadow: none !important;
            }

            /* Toggle views based on .chat-open */
            .inbox-wrapper:not(.chat-open) .chat-panel { display: none !important; }
            .inbox-wrapper.chat-open .sidebar { display: none !important; }

            .msg-content { max-width: 85%; }
            .panel-name { font-size: 0.88rem; }

            /* Mobile back-to-inbox button */
            .mobile-back-btn {
                display: flex;
                align-items: center;
                gap: 6px;
                font-size: 0.78rem;
                font-weight: 600;
                color: #475569;
                background: #f1f5f9;
                border: 1px solid #e2e8f0;
                padding: 5px 10px;
                border-radius: 7px;
                cursor: pointer;
                margin-right: 8px;
                transition: background 0.2s;
            }
            .mobile-back-btn:hover { background: #e2e8f0; }
        }

        @media (min-width: 1025px) {
            .mobile-back-btn { display: none; }
        }

        /* ======= INBOX LAYOUT ======= */
        .inbox-wrapper {
            flex: 1;
            display: flex;
            max-width: 1200px;
            width: 100%;
            margin: 24px auto;
            padding: 0 16px;
            gap: 0;
            height: calc(100vh - 64px - 48px);
            min-height: 0;
        }

        /* ======= LEFT SIDEBAR (Student List) ======= */
        .sidebar {
            width: 320px;
            flex-shrink: 0;
            background: white;
            border-radius: 20px 0 0 20px;
            border: 1px solid #e2e8f0;
            border-right: none;
            display: flex;
            flex-direction: column;
            overflow: hidden;
            box-shadow: 0 4px 24px rgba(0,0,0,0.07);
        }

        .sidebar-header {
            padding: 20px 20px 16px;
            border-bottom: 1px solid #f1f5f9;
            background: linear-gradient(135deg, #1e3a5f 0%, #1e40af 100%);
            color: white;
        }
        .sidebar-title {
            font-size: 1.1rem; font-weight: 700; margin-bottom: 4px;
        }
        .sidebar-subtitle {
            font-size: 0.75rem; opacity: 0.8;
        }

        .sidebar-search {
            padding: 12px 16px;
            border-bottom: 1px solid #f1f5f9;
        }
        .search-input {
            width: 100%;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            padding: 8px 12px 8px 34px;
            font-size: 0.82rem;
            font-family: 'Inter', sans-serif;
            outline: none;
            color: #374151;
            transition: border-color 0.2s;
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' fill='none' viewBox='0 0 24 24' stroke='%2394a3b8' stroke-width='2'%3E%3Cpath stroke-linecap='round' stroke-linejoin='round' d='M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z'/%3E%3C/svg%3E");
            background-repeat: no-repeat;
            background-position: 10px center;
            background-size: 16px;
        }
        .search-input:focus { border-color: #3b82f6; }

        .student-list { flex: 1; overflow-y: auto; }
        .student-list::-webkit-scrollbar { width: 4px; }
        .student-list::-webkit-scrollbar-track { background: transparent; }
        .student-list::-webkit-scrollbar-thumb { background: #e2e8f0; border-radius: 2px; }

        .student-item {
            display: flex; align-items: center; gap: 12px;
            padding: 14px 16px;
            cursor: pointer;
            border-bottom: 1px solid #f8fafc;
            transition: background 0.15s;
            text-decoration: none;
            color: inherit;
        }
        .student-item:hover { background: #f8fafc; }
        .student-item.active { background: #eff6ff; border-left: 3px solid #3b82f6; }

        .student-avatar {
            width: 44px; height: 44px;
            border-radius: 50%;
            background: linear-gradient(135deg, #1e40af, #3b82f6);
            color: white; font-weight: 700; font-size: 1rem;
            display: flex; align-items: center; justify-content: center;
            flex-shrink: 0;
            position: relative;
        }
        .avatar-online {
            position: absolute; bottom: 1px; right: 1px;
            width: 11px; height: 11px;
            background: #22c55e;
            border: 2px solid white;
            border-radius: 50%;
        }
        .student-info { flex: 1; min-width: 0; }
        .student-name { font-size: 0.875rem; font-weight: 600; color: #1e293b; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; text-transform: capitalize; }
        .student-preview { font-size: 0.75rem; color: #94a3b8; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; margin-top: 2px; }

        .no-students {
            padding: 40px 20px; text-align: center; color: #94a3b8;
            font-size: 0.85rem;
        }
        .no-students svg { width: 40px; height: 40px; opacity: 0.3; margin-bottom: 10px; }

        /* ======= RIGHT CHAT PANEL ======= */
        .chat-panel {
            flex: 1;
            background: white;
            border-radius: 0 20px 20px 0;
            border: 1px solid #e2e8f0;
            display: flex;
            flex-direction: column;
            overflow: hidden;
            box-shadow: 0 4px 24px rgba(0,0,0,0.07);
        }

        /* Chat panel header */
        .chat-panel-header {
            padding: 16px 20px;
            border-bottom: 1px solid #f1f5f9;
            background: white;
            display: flex; align-items: center; gap: 14px;
        }
        .panel-avatar {
            width: 42px; height: 42px; border-radius: 50%;
            background: linear-gradient(135deg, #1e40af, #3b82f6);
            color: white; font-weight: 700; font-size: 1rem;
            display: flex; align-items: center; justify-content: center;
        }
        .panel-name { font-weight: 700; font-size: 0.95rem; color: #0f172a; text-transform: capitalize; }
        .panel-status { font-size: 0.75rem; color: #22c55e; font-weight: 500; }
        .panel-actions { margin-left: auto; display: flex; gap: 8px; }

        /* Empty state */
        .empty-panel {
            flex: 1; display: flex; flex-direction: column;
            align-items: center; justify-content: center;
            color: #94a3b8; gap: 14px;
        }
        .empty-panel svg { width: 64px; height: 64px; opacity: 0.25; }
        .empty-panel h3 { font-size: 1.1rem; font-weight: 600; color: #64748b; }
        .empty-panel p { font-size: 0.85rem; text-align: center; max-width: 280px; }

        /* Messages */
        .chat-messages {
            flex: 1; padding: 20px; overflow-y: auto;
            display: flex; flex-direction: column; gap: 14px;
            background: #fafafa;
        }
        .chat-messages::-webkit-scrollbar { width: 4px; }
        .chat-messages::-webkit-scrollbar-thumb { background: #e2e8f0; border-radius: 2px; }

        /* Message rows */
        .msg-row { display: flex; gap: 10px; animation: fadeIn 0.3s ease; }
        @keyframes fadeIn { from { opacity: 0; transform: translateY(8px); } to { opacity: 1; transform: translateY(0); } }
        .msg-row.sent { flex-direction: row-reverse; }

        .msg-avatar-sm {
            width: 32px; height: 32px; border-radius: 50%;
            color: white; font-weight: 700; font-size: 0.8rem;
            display: flex; align-items: center; justify-content: center;
            flex-shrink: 0;
        }
        .msg-row.sent .msg-avatar-sm { background: linear-gradient(135deg, #b45309, #d97706); }
        .msg-row.received .msg-avatar-sm { background: linear-gradient(135deg, #1e40af, #3b82f6); }

        .msg-content { max-width: 65%; }
        .msg-sender-name { font-size: 0.7rem; font-weight: 600; color: #64748b; margin-bottom: 3px; text-transform: capitalize; }
        .msg-row.sent .msg-sender-name { text-align: right; }

        .msg-bubble {
            padding: 9px 13px; border-radius: 14px;
            font-size: 0.875rem; line-height: 1.5;
            word-break: break-word;
        }
        .msg-row.sent .msg-bubble {
            background: linear-gradient(135deg, #1e40af, #3b82f6);
            color: white; border-bottom-right-radius: 4px;
        }
        .msg-row.received .msg-bubble {
            background: white; color: #1e293b;
            border: 1px solid #e2e8f0; border-bottom-left-radius: 4px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.05);
        }
        .msg-time { font-size: 0.66rem; color: #94a3b8; margin-top: 3px; }
        .msg-row.sent .msg-time { text-align: right; }

        /* File bubbles */
        .file-bubble { display: flex; align-items: center; gap: 10px; }
        .file-icon { width: 38px; height: 38px; border-radius: 8px; display: flex; align-items: center; justify-content: center; flex-shrink: 0; }
        .msg-row.sent .file-icon { background: rgba(255,255,255,0.2); }
        .msg-row.received .file-icon { background: #eff6ff; }
        .file-name { font-size: 0.78rem; font-weight: 600; }
        .file-link { font-size: 0.7rem; opacity: 0.8; text-decoration: underline; }
        .img-preview img { max-width: 200px; border-radius: 8px; display: block; cursor: pointer; }
        .video-preview video { max-width: 240px; border-radius: 8px; }

        /* Date divider */
        .date-divider {
            display: flex; align-items: center; gap: 10px;
            font-size: 0.7rem; color: #94a3b8; font-weight: 500;
            text-transform: uppercase; letter-spacing: 0.5px;
        }
        .date-divider::before, .date-divider::after { content: ''; flex: 1; height: 1px; background: #e2e8f0; }

        /* Input */
        .chat-input-area {
            border-top: 1px solid #e2e8f0;
            padding: 14px 18px;
            background: white;
        }
        #adminAttachPreview {
            display: none; align-items: center; gap: 10px;
            background: #eff6ff; border: 1px solid #bfdbfe;
            border-radius: 10px; padding: 8px 12px;
            margin-bottom: 10px; font-size: 0.8rem; color: #1e40af;
        }
        #adminAttachPreview .p-name { flex: 1; font-weight: 500; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
        .p-remove {
            cursor: pointer; width: 18px; height: 18px;
            background: #dbeafe; border-radius: 50%;
            display: flex; align-items: center; justify-content: center;
            font-size: 0.65rem; font-weight: 700; color: #1e40af;
        }
        .p-remove:hover { background: #bfdbfe; }

        .input-row { display: flex; align-items: flex-end; gap: 10px; }
        .admin-attach-btn {
            width: 40px; height: 40px;
            background: #f1f5f9; border: 1px solid #e2e8f0;
            border-radius: 10px; display: flex; align-items: center; justify-content: center;
            cursor: pointer; transition: all 0.2s; flex-shrink: 0; position: relative;
        }
        .admin-attach-btn:hover { background: #e2e8f0; }
        .admin-attach-btn svg { width: 17px; height: 17px; color: #64748b; }
        .admin-attach-menu {
            display: none; position: absolute; bottom: 48px; left: 0;
            background: white; border: 1px solid #e2e8f0; border-radius: 12px;
            box-shadow: 0 8px 32px rgba(0,0,0,0.12); padding: 6px; z-index: 50; min-width: 170px;
        }
        .attach-item {
            display: flex; align-items: center; gap: 10px;
            padding: 7px 12px; border-radius: 7px;
            cursor: pointer; font-size: 0.8rem; font-weight: 500; color: #374151;
            transition: background 0.15s;
        }
        .attach-item:hover { background: #eff6ff; color: #1e40af; }
        .attach-item .ico-svg { width: 18px; height: 18px; color: #64748b; margin-right: 8px; }
        .attach-item:hover .ico-svg { color: #1e40af; }

        .admin-msg-input {
            flex: 1; background: #f8fafc; border: 1px solid #e2e8f0;
            border-radius: 10px; padding: 10px 14px;
            font-size: 0.875rem; font-family: 'Inter', sans-serif;
            resize: none; min-height: 40px; max-height: 100px;
            outline: none; transition: border-color 0.2s, box-shadow 0.2s; color: #1e293b;
        }
        .admin-msg-input:focus { border-color: #3b82f6; box-shadow: 0 0 0 3px rgba(59,130,246,0.12); }
        .admin-msg-input::placeholder { color: #94a3b8; }
        .admin-msg-input:disabled { opacity: 0.5; cursor: not-allowed; }

        .admin-send-btn {
            width: 40px; height: 40px;
            background: linear-gradient(135deg, #1e40af, #3b82f6);
            border: none; border-radius: 10px;
            display: flex; align-items: center; justify-content: center;
            cursor: pointer; transition: all 0.2s; flex-shrink: 0;
            box-shadow: 0 4px 12px rgba(59,130,246,0.4);
        }
        .admin-send-btn:hover { transform: scale(1.05); }
        .admin-send-btn:disabled { opacity: 0.4; cursor: not-allowed; transform: none; }
        .admin-send-btn svg { width: 17px; height: 17px; color: white; }

        .input-hint { font-size: 0.7rem; color: #94a3b8; margin-top: 6px; text-align: center; }
    </style>
</head>
<body>

    <!-- NAV -->
    <nav>
        <div class="nav-brand">
            <span class="logo">Hostello.</span>
            <span class="nav-badge-admin">Admin</span>
        </div>
        <div class="nav-right">
            <span>Welcome, <b style="text-transform: capitalize;"><%= admin.getFullName() %></b></span>
            <a href="dashboard.jsp" class="btn-back">
                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24" width="14" height="14">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 19l-7-7m0 0l7-7m-7 7h18"></path>
                </svg>
                Dashboard
            </a>
        </div>
    </nav>

    <div class="inbox-wrapper<%= selectedStudent != null ? " chat-open" : "" %>">

        <!-- ===== LEFT SIDEBAR ===== -->
        <div class="sidebar">
            <div class="sidebar-header">
                <div class="sidebar-title">
                    <svg style="display:inline;width:16px;height:16px;vertical-align:-2px;margin-right:6px;" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
                        <path d="M20 12C20 16.4183 16.4183 20 12 20C10.5937 20 9.27223 19.6372 8.12398 19C7.53267 18.6719 4.48731 20.4615 3.99998 20C3.44096 19.4706 5.4583 16.6708 5.07024 16C4.38956 14.8233 3.99999 13.4571 3.99999 12C3.99999 7.58172 7.58171 4 12 4C16.4183 4 20 7.58172 20 12Z" stroke="currentColor" stroke-width="2" stroke-linejoin="round"></path>
                    </svg>
                    Student Inbox
                </div>
                <div class="sidebar-subtitle">
                    <%= (students != null ? students.size() : 0) %> active conversation<%= (students != null && students.size() != 1) ? "s" : "" %>
                </div>
            </div>

            <div class="sidebar-search">
                <input type="text" class="search-input" id="searchInput"
                       placeholder="Search students..."
                       onkeyup="filterStudents(this.value)">
            </div>

            <div class="student-list" id="studentList">
                <% if (students == null || students.isEmpty()) { %>
                    <div class="no-students">
                        <svg fill="none" stroke="currentColor" viewBox="0 0 24 24" style="display:block;margin:0 auto 10px;">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5"
                                  d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0z"></path>
                        </svg>
                        No student messages yet
                    </div>
                <% } else { %>
                    <% for (User s : students) {
                        boolean isSelected = selectedStudentId != null && selectedStudentId == s.getId();
                        String initials = s.getFullName() != null && !s.getFullName().isEmpty()
                            ? String.valueOf(s.getFullName().charAt(0)).toUpperCase() : "?";
                    %>
                        <a href="chat?studentId=<%= s.getId() %>"
                           class="student-item <%= isSelected ? "active" : "" %>"
                           data-name="<%= s.getFullName().toLowerCase() %>">
                            <div class="student-avatar">
                                <%= initials %>
                                <div class="avatar-online"></div>
                            </div>
                            <div class="student-info">
                                <div class="student-name"><%= s.getFullName() %></div>
                                <div class="student-preview">@<%= s.getUsername() %></div>
                            </div>
                        </a>
                    <% } %>
                <% } %>
            </div>
        </div>

        <!-- ===== RIGHT CHAT PANEL ===== -->
        <div class="chat-panel">

            <% if (selectedStudent == null) { %>
                <!-- No conversation selected -->
                <div class="empty-panel">
                    <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1"
                              d="M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z"></path>
                    </svg>
                    <h3>Select a Conversation</h3>
                    <p>Choose a student from the left panel to view and reply to their complaints.</p>
                </div>
            <% } else { %>
                <!-- Chat header -->
                <div class="chat-panel-header">
                    <button class="mobile-back-btn" onclick="history.back()" title="Back to inbox">
                        <svg fill="none" stroke="currentColor" viewBox="0 0 24 24" width="14" height="14">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 19l-7-7m0 0l7-7m-7 7h18"></path>
                        </svg>
                        Inbox
                    </button>
                    <div class="panel-avatar">
                        <%= selectedStudent.getFullName() != null && !selectedStudent.getFullName().isEmpty()
                            ? String.valueOf(selectedStudent.getFullName().charAt(0)).toUpperCase() : "?" %>
                    </div>
                    <div>
                        <div class="panel-name"><%= selectedStudent.getFullName() %></div>
                    </div>
                    <div class="panel-actions">
                        <span style="font-size:0.75rem;color:#94a3b8;font-style:italic;">
                            @<%= selectedStudent.getUsername() %>
                            <% if (selectedStudent.getDepartment() != null && !selectedStudent.getDepartment().isEmpty()) { %>
                                &bull; <%= selectedStudent.getDepartment() %>
                            <% } %>
                        </span>
                    </div>
                </div>

                <!-- Messages -->
                <div class="chat-messages" id="adminChatMessages">
                    <% if (messages == null || messages.isEmpty()) { %>
                        <div style="display:flex;flex-direction:column;align-items:center;justify-content:center;height:100%;gap:12px;color:#94a3b8;">
                            <svg fill="none" stroke="currentColor" viewBox="0 0 24 24" style="width:48px;height:48px;opacity:0.3;">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5" d="M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z"></path>
                            </svg>
                            <p style="font-size:0.85rem;">No messages yet. Be the first to respond!</p>
                        </div>
                    <% } else { %>
                        <% String lastDate = ""; %>
                        <% for (ChatMessage msg : messages) {
                            boolean isSent = msg.getSenderRole() != null && msg.getSenderRole().equalsIgnoreCase("ADMIN");
                            String msgDateStr = (msg.getSentAt() != null) ? dateFmt.format(msg.getSentAt()) : "";
                            String timeStr = (msg.getSentAt() != null) ? sdf.format(msg.getSentAt()) : "";
                            String initials2 = msg.getSenderName() != null && !msg.getSenderName().isEmpty()
                                ? String.valueOf(msg.getSenderName().charAt(0)).toUpperCase() : "?";
                        %>
                            <% if (!msgDateStr.equals(lastDate)) { lastDate = msgDateStr; %>
                                <div class="date-divider"><%= msgDateStr %></div>
                            <% } %>
                            <div class="msg-row <%= isSent ? "sent" : "received" %>">
                                <div class="msg-avatar-sm"><%= initials2 %></div>
                                <div class="msg-content">
                                    <div class="msg-sender-name"><%= isSent ? "You (Admin)" : msg.getSenderName() %></div>
                                    <div class="msg-bubble">
                                        <% if (msg.getFileType() != null) { %>
                                            <% if ("image".equals(msg.getFileType())) { %>
                                                <div class="img-preview">
                                                    <img src="<%= msg.getFileUrl() %>" alt="<%= msg.getFileName() %>"
                                                         onclick="window.open(this.src,'_blank')"/>
                                                </div>
                                            <% } else if ("video".equals(msg.getFileType())) { %>
                                                <div class="video-preview">
                                                    <video controls><source src="<%= msg.getFileUrl() %>"></video>
                                                </div>
                                            <% } else { %>
                                                <div class="file-bubble">
                                                    <div class="file-icon">
                                                        <svg fill="none" stroke="currentColor" viewBox="0 0 24 24" width="18" height="18">
                                                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                                                  d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z"></path>
                                                        </svg>
                                                    </div>
                                                    <div class="file-info">
                                                        <div class="file-name"><%= msg.getFileName() %></div>
                                                        <a class="file-link" href="<%= msg.getFileUrl() %>" target="_blank">Download</a>
                                                    </div>
                                                </div>
                                            <% } %>
                                        <% } else { %>
                                            <%= msg.getMessageText() != null ? msg.getMessageText().replace("\n","<br>") : "" %>
                                        <% } %>
                                    </div>
                                    <div class="msg-time"><%= timeStr %></div>
                                </div>
                            </div>
                        <% } %>
                    <% } %>
                </div>

                <!-- Input -->
                <div class="chat-input-area">
                    <div id="adminAttachPreview">
                        <span id="adminPreviewIcon"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24" class="ico-svg" style="width:16px;height:16px;margin-right:0;"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.172 7l-6.586 6.586a2 2 0 102.828 2.828l6.414-6.586a4 4 0 00-5.656-5.656l-6.415 6.585a6 6 0 108.486 8.486L20.5 13"></path></svg></span>
                        <span class="p-name" id="adminPreviewName">file</span>
                        <span class="p-remove" onclick="removeAdminAttach()">✕</span>
                    </div>

                    <form id="adminChatForm" action="chat" method="post" enctype="multipart/form-data">
                        <input type="hidden" name="studentId" value="<%= selectedStudentId %>">
                        <input type="file" id="adminFileInput" name="attachment" style="display:none"
                               onchange="handleAdminFile(this)">

                        <div class="input-row">
                            <div class="admin-attach-btn" id="adminAttachBtn" onclick="toggleAdminMenu(event)">
                                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                          d="M15.172 7l-6.586 6.586a2 2 0 102.828 2.828l6.414-6.586a4 4 0 00-5.656-5.656l-6.415 6.585a6 6 0 108.486 8.486L20.5 13"></path>
                                </svg>
                                <div class="admin-attach-menu" id="adminAttachMenu">
                                    <div class="attach-item" onclick="adminTriggerFile('image/*')"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24" class="ico-svg"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z"></path></svg> Photo</div>
                                    <div class="attach-item" onclick="adminTriggerFile('video/*')"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24" class="ico-svg"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14v-4zM5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z"></path></svg> Video</div>
                                    <div class="attach-item" onclick="adminTriggerFile('.pdf,.doc,.docx,.xls,.xlsx,.txt')"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24" class="ico-svg"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 21h10a2 2 0 002-2V9.414a1 1 0 00-.293-.707l-5.414-5.414A1 1 0 0012.586 3H7a2 2 0 00-2 2v14a2 2 0 002 2z"></path></svg> Document</div>
                                    <div class="attach-item" onclick="adminTriggerFile('*')"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24" class="ico-svg"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.172 7l-6.586 6.586a2 2 0 102.828 2.828l6.414-6.586a4 4 0 00-5.656-5.656l-6.415 6.585a6 6 0 108.486 8.486L20.5 13"></path></svg> Any File</div>
                                </div>
                            </div>

                            <textarea
                                class="admin-msg-input"
                                id="adminMsgInput"
                                name="messageText"
                                placeholder="Type your reply..."
                                rows="1"
                                onkeydown="adminEnter(event)"
                                oninput="adminResize(this)"
                            ></textarea>

                            <button type="submit" class="admin-send-btn">
                                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                          d="M12 19l9 2-9-18-9 18 9-2zm0 0v-8"></path>
                                </svg>
                            </button>
                        </div>
                    </form>
                    <div class="input-hint">Enter to send &bull; Shift+Enter for new line</div>
                </div>
            <% } %>
        </div>
    </div>

    <script>
        // Auto scroll
        const adminChat = document.getElementById('adminChatMessages');
        if (adminChat) adminChat.scrollTop = adminChat.scrollHeight;

        // Admin attach menu
        let adminMenuOpen = false;
        function toggleAdminMenu(e) {
            e.stopPropagation();
            const menu = document.getElementById('adminAttachMenu');
            adminMenuOpen = !adminMenuOpen;
            menu.style.display = adminMenuOpen ? 'block' : 'none';
        }
        document.addEventListener('click', () => {
            const m = document.getElementById('adminAttachMenu');
            if (m) m.style.display = 'none';
            adminMenuOpen = false;
        });
        function adminTriggerFile(accept) {
            const fi = document.getElementById('adminFileInput');
            fi.accept = accept;
            fi.click();
            document.getElementById('adminAttachMenu').style.display = 'none';
            adminMenuOpen = false;
        }
        function handleAdminFile(input) {
            if (!input.files || !input.files[0]) return;
            const file = input.files[0];
            const p = document.getElementById('adminAttachPreview');
            document.getElementById('adminPreviewName').textContent = file.name;
            const t = file.type;
            const photoSvg = `<svg fill="none" stroke="currentColor" viewBox="0 0 24 24" class="ico-svg" style="width:16px;height:16px;margin-right:0;"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z"></path></svg>`;
            const videoSvg = `<svg fill="none" stroke="currentColor" viewBox="0 0 24 24" class="ico-svg" style="width:16px;height:16px;margin-right:0;"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14v-4zM5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z"></path></svg>`;
            const docSvg = `<svg fill="none" stroke="currentColor" viewBox="0 0 24 24" class="ico-svg" style="width:16px;height:16px;margin-right:0;"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 21h10a2 2 0 002-2V9.414a1 1 0 00-.293-.707l-5.414-5.414A1 1 0 0012.586 3H7a2 2 0 00-2 2v14a2 2 0 002 2z"></path></svg>`;
            document.getElementById('adminPreviewIcon').innerHTML =
                t.startsWith('image/') ? photoSvg : t.startsWith('video/') ? videoSvg : docSvg;
            p.style.display = 'flex';
        }
        function removeAdminAttach() {
            document.getElementById('adminFileInput').value = '';
            document.getElementById('adminAttachPreview').style.display = 'none';
        }
        function adminResize(el) {
            el.style.height = 'auto';
            el.style.height = Math.min(el.scrollHeight, 100) + 'px';
        }
        function adminEnter(e) {
            if (e.key === 'Enter' && !e.shiftKey) {
                e.preventDefault();
                const val = document.getElementById('adminMsgInput').value.trim();
                const hasFile = document.getElementById('adminFileInput').files.length > 0;
                if (val || hasFile) document.getElementById('adminChatForm').submit();
            }
        }

        // Search students
        function filterStudents(query) {
            const items = document.querySelectorAll('.student-item');
            items.forEach(item => {
                const name = item.getAttribute('data-name') || '';
                item.style.display = name.includes(query.toLowerCase()) ? 'flex' : 'none';
            });
        }
    </script>
</body>
</html>
