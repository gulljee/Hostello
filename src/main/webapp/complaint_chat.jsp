<%@ page import="com.hostel.model.User" %>
<%@ page import="com.hostel.model.ChatMessage" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    User user = (User) session.getAttribute("currentUser");
    if (user == null) { response.sendRedirect("login.jsp"); return; }
    List<ChatMessage> messages = (List<ChatMessage>) request.getAttribute("messages");
    SimpleDateFormat sdf = new SimpleDateFormat("hh:mm a");
    SimpleDateFormat dateFmt = new SimpleDateFormat("MMM dd, yyyy");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hostello – Complaint Chat</title>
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

        /* NAV */
        nav {
            background: rgba(255,255,255,0.9);
            backdrop-filter: blur(12px);
            border-bottom: 1px solid #e2e8f0;
            padding: 0 2rem;
            height: 64px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            position: sticky;
            top: 0;
            z-index: 100;
            box-shadow: 0 1px 12px rgba(0,0,0,0.06);
        }
        .nav-brand { display: flex; align-items: center; gap: 10px; }
        .nav-brand span.logo { font-size: 1.5rem; font-weight: 800; color: #0f172a; letter-spacing: -0.5px; }
        .nav-badge { background: #f1f5f9; color: #334155; font-size: 0.7rem; font-weight: 700; padding: 2px 10px; border-radius: 20px; text-transform: uppercase; letter-spacing: 0.5px; }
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

        @media (max-width: 850px) {
            nav { padding: 0 1rem; }
            .nav-badge { display: none; }
            .nav-right span { display: none; }
            .nav-right { gap: 0.5rem; }

            /* Full-screen edge-to-edge mobile/tablet chat */
            .chat-container {
                padding: 0 !important;
                gap: 0 !important;
                max-width: 100% !important;
                margin: 0 !important;
            }
            .complaint-header {
                border-radius: 0 !important;
                padding: 10px 14px !important;
                flex-wrap: nowrap !important;
                gap: 12px !important;
            }
            .chat-box {
                border-radius: 0 !important;
                border-left: none !important;
                border-right: none !important;
                border-bottom: none !important;
                border-top: none !important;
            }
            .complaint-icon { width: 36px; height: 36px; border-radius: 8px; }
            .complaint-icon svg { width: 20px; height: 20px; }
            .complaint-title { font-size: 1rem; }
            .chat-messages { padding: 14px 12px; }
            .msg-content { max-width: 82%; }
            .chat-input-area { padding: 12px 14px; }
            .input-hint { font-size: 0.65rem; }
        }

        @media (max-width: 375px) {
            .msg-input::-webkit-input-placeholder { color: transparent !important; opacity: 0 !important; }
            .msg-input::-moz-placeholder { color: transparent !important; opacity: 0 !important; }
            .msg-input:-ms-input-placeholder { color: transparent !important; opacity: 0 !important; }
            .msg-input::placeholder { color: transparent !important; opacity: 0 !important; }
        }

        /* MAIN LAYOUT */
        .chat-container {
            flex: 1;
            max-width: 820px;
            width: 100%;
            margin: 0 auto;
            padding: 24px 16px;
            display: flex;
            flex-direction: column;
            gap: 16px;
            height: calc(100vh - 64px);
            min-height: 0;
        }

        /* COMPLAINT HEADER CARD */
        .complaint-header {
            background: linear-gradient(135deg, #1e3a5f 0%, #1e40af 100%);
            border-radius: 20px;
            padding: 14px 24px;
            color: white;
            display: flex;
            align-items: center;
            gap: 14px;
            box-shadow: 0 8px 32px rgba(71,85,105,0.3);
        }
        .complaint-icon {
            width: 44px; height: 44px;
            background: rgba(255,255,255,0.15);
            border-radius: 12px;
            display: flex; align-items: center; justify-content: center;
            flex-shrink: 0;
        }
        .complaint-icon svg { width: 22px; height: 22px; }
        .complaint-title { font-size: 1.15rem; font-weight: 700; }

        /* CHAT BOX */
        .chat-box {
            background: white;
            border-radius: 20px;
            border: 1px solid #e2e8f0;
            box-shadow: 0 4px 24px rgba(0,0,0,0.07);
            display: flex;
            flex-direction: column;
            overflow: hidden;
            min-height: 0;
            flex: 1;
        }

        .chat-messages {
            flex: 1;
            padding: 24px;
            overflow-y: auto;
            display: flex;
            flex-direction: column;
            gap: 16px;
            min-height: 0;
            background: #fafafa;
        }

        .empty-chat {
            display: flex; flex-direction: column; align-items: center;
            justify-content: center; height: 100%; gap: 12px; color: #94a3b8;
        }
        .empty-chat svg { width: 48px; height: 48px; opacity: 0.4; }
        .empty-chat p { font-size: 0.9rem; text-align: center; }

        /* MESSAGE BUBBLES */
        .msg-row {
            display: flex;
            gap: 10px;
            animation: fadeIn 0.3s ease;
        }
        @keyframes fadeIn { from { opacity: 0; transform: translateY(8px); } to { opacity: 1; transform: translateY(0); } }

        .msg-row.sent { flex-direction: row-reverse; }
        .msg-row.received { flex-direction: row; }

        .msg-avatar {
            width: 36px; height: 36px;
            border-radius: 50%; flex-shrink: 0;
            display: flex; align-items: center; justify-content: center;
            font-size: 0.85rem; font-weight: 700; color: white;
        }
        .msg-row.sent .msg-avatar { background: linear-gradient(135deg, #1e40af, #3b82f6); }
        .msg-row.received .msg-avatar { background: linear-gradient(135deg, #b45309, #d97706); }

        .msg-content { max-width: 68%; }
        .msg-sender-name { font-size: 0.72rem; font-weight: 600; margin-bottom: 4px; color: #64748b; }
        .msg-row.sent .msg-sender-name { text-align: right; }

        .msg-bubble {
            padding: 10px 14px;
            border-radius: 16px;
            font-size: 0.875rem;
            line-height: 1.5;
            word-break: break-word;
            position: relative;
        }
        .msg-row.sent .msg-bubble {
            background: linear-gradient(135deg, #1e40af, #3b82f6);
            color: white;
            border-bottom-right-radius: 4px;
        }
        .msg-row.received .msg-bubble {
            background: white;
            color: #1e293b;
            border: 1px solid #e2e8f0;
            border-bottom-left-radius: 4px;
            box-shadow: 0 2px 8px rgba(0,0,0,0.06);
        }

        .msg-time {
            font-size: 0.68rem;
            margin-top: 4px;
            color: #94a3b8;
        }
        .msg-row.sent .msg-time { text-align: right; }

        /* FILE BUBBLES */
        .file-bubble { display: flex; align-items: center; gap: 10px; }
        .file-icon {
            width: 40px; height: 40px;
            background: rgba(255,255,255,0.2);
            border-radius: 10px;
            display: flex; align-items: center; justify-content: center;
            flex-shrink: 0;
        }
        .msg-row.received .file-icon { background: #f8fafc; }
        .file-info { flex: 1; min-width: 0; }
        .file-name { font-size: 0.8rem; font-weight: 600; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .file-link { font-size: 0.72rem; opacity: 0.8; text-decoration: underline; cursor: pointer; }

        .img-preview { max-width: 220px; border-radius: 10px; overflow: hidden; }
        .img-preview img { width: 100%; height: auto; display: block; border-radius: 10px; cursor: pointer; }

        .video-preview { max-width: 260px; }
        .video-preview video { width: 100%; border-radius: 10px; }

        /* INPUT AREA */
        .chat-input-area {
            border-top: 1px solid #e2e8f0;
            padding: 16px 20px;
            background: white;
        }

        /* Attachment preview strip */
        #attachPreview {
            display: none;
            align-items: center;
            gap: 10px;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            padding: 8px 12px;
            margin-bottom: 12px;
            font-size: 0.8rem;
            color: #0f172a;
        }
        #attachPreview .preview-icon { font-size: 1.4rem; display: flex; align-items: center; }
        #attachPreview .preview-name { flex: 1; font-weight: 500; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
        #attachPreview .preview-remove {
            cursor: pointer; width: 20px; height: 20px;
            background: #d1fae5; border-radius: 50%;
            display: flex; align-items: center; justify-content: center;
            font-size: 0.7rem; color: #0f172a; font-weight: 700;
            transition: background 0.2s;
        }
        #attachPreview .preview-remove:hover { background: #a7f3d0; }

        .input-row {
            display: flex;
            align-items: flex-end;
            gap: 10px;
        }

        .attach-btn {
            width: 42px; height: 42px;
            background: #f1f5f9;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            display: flex; align-items: center; justify-content: center;
            cursor: pointer;
            transition: all 0.2s;
            flex-shrink: 0;
            position: relative;
        }
        .attach-btn:hover { background: #e2e8f0; }
        .attach-btn svg { width: 18px; height: 18px; color: #64748b; }
        .attach-btn input[type=file] {
            position: absolute; inset: 0; opacity: 0; cursor: pointer;
        }

        .msg-input {
            flex: 1;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 12px;
            padding: 10px 16px;
            font-size: 0.875rem;
            font-family: 'Inter', sans-serif;
            resize: none;
            min-height: 42px;
            max-height: 120px;
            outline: none;
            transition: border-color 0.2s, box-shadow 0.2s;
            color: #1e293b;
        }
        .msg-input:focus { border-color: #475569; box-shadow: 0 0 0 3px rgba(71,85,105,0.12); }
        .msg-input::placeholder { color: #94a3b8; }

        .send-btn {
            width: 42px; height: 42px;
            background: linear-gradient(135deg, #475569, #64748b);
            border: none; border-radius: 12px;
            display: flex; align-items: center; justify-content: center;
            cursor: pointer;
            transition: all 0.2s;
            flex-shrink: 0;
            box-shadow: 0 4px 12px rgba(71,85,105,0.4);
        }
        .send-btn:hover { transform: scale(1.05); box-shadow: 0 6px 20px rgba(71,85,105,0.5); }
        .send-btn:active { transform: scale(0.98); }
        .send-btn svg { width: 18px; height: 18px; color: white; }

        .input-hint { font-size: 0.72rem; color: #94a3b8; margin-top: 8px; text-align: center; }

        /* ATTACHMENT TYPE SELECTOR */
        .attach-types {
            display: none;
            position: absolute;
            bottom: 52px;
            left: 0;
            background: white;
            border: 1px solid #e2e8f0;
            border-radius: 14px;
            box-shadow: 0 8px 32px rgba(0,0,0,0.12);
            padding: 8px;
            z-index: 50;
            min-width: 180px;
        }
        .attach-type-item {
            display: flex; align-items: center; gap: 10px;
            padding: 8px 12px;
            border-radius: 8px;
            cursor: pointer;
            font-size: 0.82rem;
            font-weight: 500;
            color: #374151;
            transition: background 0.15s;
        }
        .attach-type-item:hover { background: #f8fafc; color: #0f172a; }
        .attach-type-item .ico-svg { width: 18px; height: 18px; color: #64748b; margin-right: 8px; }
        .attach-type-item:hover .ico-svg { color: #0f172a; }

        /* Date divider */
        .date-divider {
            display: flex; align-items: center; gap: 10px;
            font-size: 0.72rem; color: #94a3b8; font-weight: 500;
            text-transform: uppercase; letter-spacing: 0.5px;
        }
        .date-divider::before, .date-divider::after {
            content: ''; flex: 1; height: 1px; background: #e2e8f0;
        }
    </style>
</head>
<body>

    <!-- NAV -->
    <nav>
        <div class="nav-brand">
            <span class="logo">Hostello.</span>
            <span class="nav-badge">Student</span>
        </div>
        <div class="nav-right">
            <span>Welcome, <b><%= user.getFullName() %></b></span>
            <a href="dashboard.jsp" class="btn-back">
                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24" width="14" height="14">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M10 19l-7-7m0 0l7-7m-7 7h18"></path>
                </svg>
                Dashboard
            </a>
        </div>
    </nav>

    <div class="chat-container">

        <!-- Header Card -->
        <div class="complaint-header">
            <div class="complaint-icon">
                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z" ></path>
                </svg>
            </div>
            <div>
                <div class="complaint-title">Hostel Complaint Chat</div>
            </div>
        </div>

        <!-- Chat Box -->
        <div class="chat-box">
            <div class="chat-messages" id="chatMessages">
                <% if (messages == null || messages.isEmpty()) { %>
                    <div class="empty-chat">
                        <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5"
                                  d="M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z"></path>
                        </svg>
                        <p>No messages yet.<br>Start a conversation with the hostel clerk below.</p>
                    </div>
                <% } else { %>
                    <% String lastDate = ""; %>
                    <% for (ChatMessage msg : messages) { %>
                        <%
                            boolean isSent = msg.getSenderId() == user.getId();
                            String msgDateStr = (msg.getSentAt() != null) ? dateFmt.format(msg.getSentAt()) : "";
                            String timeStr = (msg.getSentAt() != null) ? sdf.format(msg.getSentAt()) : "";
                            String initials = msg.getSenderName() != null && !msg.getSenderName().isEmpty()
                                ? String.valueOf(msg.getSenderName().charAt(0)).toUpperCase() : "?";
                        %>
                        <% if (!msgDateStr.equals(lastDate)) { lastDate = msgDateStr; %>
                            <div class="date-divider"><%= msgDateStr %></div>
                        <% } %>
                        <div class="msg-row <%= isSent ? "sent" : "received" %>">
                            <div class="msg-avatar"><%= initials %></div>
                            <div class="msg-content">
                                <div class="msg-sender-name"><%= isSent ? "You" : msg.getSenderName() %></div>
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
                                                    <svg fill="none" stroke="currentColor" viewBox="0 0 24 24" width="20" height="20">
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

            <!-- Input Area -->
            <div class="chat-input-area">
                <div id="attachPreview">
                    <span class="preview-icon" id="previewIcon"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24" class="ico-svg" style="width:16px;height:16px;margin-right:0;"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.172 7l-6.586 6.586a2 2 0 102.828 2.828l6.414-6.586a4 4 0 00-5.656-5.656l-6.415 6.585a6 6 0 108.486 8.486L20.5 13"></path></svg></span>
                    <span class="preview-name" id="previewName">file.pdf</span>
                    <span class="preview-remove" onclick="removeAttachment()">✕</span>
                </div>

                <form id="chatForm" action="chat" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="studentId" value="<%= user.getId() %>">
                    <input type="file" id="hiddenFileInput" name="attachment" style="display:none"
                           onchange="handleFileSelect(this)">

                    <div class="input-row">
                        <!-- Attach button -->
                        <div class="attach-btn" id="attachBtn" onclick="toggleAttachMenu(event)" title="Attach file">
                            <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                      d="M15.172 7l-6.586 6.586a2 2 0 102.828 2.828l6.414-6.586a4 4 0 00-5.656-5.656l-6.415 6.585a6 6 0 108.486 8.486L20.5 13"></path>
                            </svg>
                            <!-- Popup menu -->
                            <div class="attach-types" id="attachMenu">
                                <div class="attach-type-item" onclick="triggerFile('image/*')">
                                    <svg fill="none" stroke="currentColor" viewBox="0 0 24 24" class="ico-svg"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z"></path></svg> Photo / Image
                                </div>
                                <div class="attach-type-item" onclick="triggerFile('video/*')">
                                    <svg fill="none" stroke="currentColor" viewBox="0 0 24 24" class="ico-svg"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14v-4zM5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z"></path></svg> Video
                                </div>
                                <div class="attach-type-item" onclick="triggerFile('.pdf,.doc,.docx,.xls,.xlsx,.ppt,.pptx,.txt')">
                                    <svg fill="none" stroke="currentColor" viewBox="0 0 24 24" class="ico-svg"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 21h10a2 2 0 002-2V9.414a1 1 0 00-.293-.707l-5.414-5.414A1 1 0 0012.586 3H7a2 2 0 00-2 2v14a2 2 0 002 2z"></path></svg> Document
                                </div>
                                <div class="attach-type-item" onclick="triggerFile('*')">
                                    <svg fill="none" stroke="currentColor" viewBox="0 0 24 24" class="ico-svg"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15.172 7l-6.586 6.586a2 2 0 102.828 2.828l6.414-6.586a4 4 0 00-5.656-5.656l-6.415 6.585a6 6 0 108.486 8.486L20.5 13"></path></svg> Any File
                                </div>
                            </div>
                        </div>

                        <!-- Text input -->
                        <textarea
                            class="msg-input"
                            id="msgInput"
                            name="messageText"
                            placeholder="Type your complaint..."
                            rows="1"
                            onkeydown="handleEnter(event)"
                            oninput="autoResize(this)"
                        ></textarea>

                        <!-- Send button -->
                        <button type="submit" class="send-btn" title="Send message">
                            <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                      d="M12 19l9 2-9-18-9 18 9-2zm0 0v-8"></path>
                            </svg>
                        </button>
                    </div>
                </form>
                <div class="input-hint">Press Enter to send &bull; Shift+Enter for new line</div>
            </div>
        </div>
    </div>

    <script>
        // Auto scroll to bottom
        const chatMessages = document.getElementById('chatMessages');
        chatMessages.scrollTop = chatMessages.scrollHeight;

        // Auto resize textarea
        function autoResize(el) {
            el.style.height = 'auto';
            el.style.height = Math.min(el.scrollHeight, 120) + 'px';
        }

        // Enter to send
        function handleEnter(e) {
            if (e.key === 'Enter' && !e.shiftKey) {
                e.preventDefault();
                const val = document.getElementById('msgInput').value.trim();
                const hasFile = document.getElementById('hiddenFileInput').files.length > 0;
                if (val || hasFile) document.getElementById('chatForm').submit();
            }
        }

        // Attach menu toggle
        let menuOpen = false;
        function toggleAttachMenu(e) {
            e.stopPropagation();
            const menu = document.getElementById('attachMenu');
            menuOpen = !menuOpen;
            menu.style.display = menuOpen ? 'block' : 'none';
        }
        document.addEventListener('click', () => {
            document.getElementById('attachMenu').style.display = 'none';
            menuOpen = false;
        });

        // Trigger file input with specific accept
        function triggerFile(accept) {
            const fi = document.getElementById('hiddenFileInput');
            fi.accept = accept;
            fi.click();
            document.getElementById('attachMenu').style.display = 'none';
            menuOpen = false;
        }

        // Handle file selection
        function handleFileSelect(input) {
            if (!input.files || !input.files[0]) return;
            const file = input.files[0];
            const preview = document.getElementById('attachPreview');
            const name = document.getElementById('previewName');
            const icon = document.getElementById('previewIcon');
            name.textContent = file.name;
            const type = file.type;
            const photoSvg = `<svg fill="none" stroke="currentColor" viewBox="0 0 24 24" class="ico-svg" style="width:16px;height:16px;margin-right:0;"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 16l4.586-4.586a2 2 0 012.828 0L16 16m-2-2l1.586-1.586a2 2 0 012.828 0L20 14m-6-6h.01M6 20h12a2 2 0 002-2V6a2 2 0 00-2-2H6a2 2 0 00-2 2v12a2 2 0 002 2z"></path></svg>`;
            const videoSvg = `<svg fill="none" stroke="currentColor" viewBox="0 0 24 24" class="ico-svg" style="width:16px;height:16px;margin-right:0;"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 10l4.553-2.276A1 1 0 0121 8.618v6.764a1 1 0 01-1.447.894L15 14v-4zM5 18h8a2 2 0 002-2V8a2 2 0 00-2-2H5a2 2 0 00-2 2v8a2 2 0 002 2z"></path></svg>`;
            const docSvg = `<svg fill="none" stroke="currentColor" viewBox="0 0 24 24" class="ico-svg" style="width:16px;height:16px;margin-right:0;"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M7 21h10a2 2 0 002-2V9.414a1 1 0 00-.293-.707l-5.414-5.414A1 1 0 0012.586 3H7a2 2 0 00-2 2v14a2 2 0 002 2z"></path></svg>`;
            icon.innerHTML = type.startsWith('image/') ? photoSvg : type.startsWith('video/') ? videoSvg : docSvg;
            preview.style.display = 'flex';
        }

        // Remove attachment
        function removeAttachment() {
            document.getElementById('hiddenFileInput').value = '';
            document.getElementById('attachPreview').style.display = 'none';
        }
    </script>
</body>
</html>
