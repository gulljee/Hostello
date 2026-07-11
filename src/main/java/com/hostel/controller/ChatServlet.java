package com.hostel.controller;

import com.hostel.dao.ChatDAO;
import com.hostel.dao.UserDAO;
import com.hostel.model.ChatMessage;
import com.hostel.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.File;
import java.io.IOException;
import java.util.List;

@WebServlet("/chat")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,       // 1MB
    maxFileSize = 20 * 1024 * 1024,         // 20MB
    maxRequestSize = 25 * 1024 * 1024       // 25MB
)
public class ChatServlet extends HttpServlet {

    /**
     * Permanent base directory on disk for all uploads.
     * Files stored here survive server restarts and redeployments.
     * Served by FileServlet via /uploads/* URL mapping.
     */
    public static final String UPLOAD_BASE_DIR = "C:/HostelloUploads";

    // Sub-folder name inside the base directory
    private static final String UPLOAD_DIR = "chat_uploads";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        User currentUser = (User) session.getAttribute("currentUser");
        ChatDAO chatDAO = new ChatDAO();

        String action = request.getParameter("action");

        if ("ADMIN".equalsIgnoreCase(currentUser.getRole())) {
            // Admin: Get list of students with messages
            List<User> students = chatDAO.getStudentsWithMessages();
            request.setAttribute("students", students);

            // If a specific student is selected, load conversation
            String studentIdParam = request.getParameter("studentId");
            if (studentIdParam != null && !studentIdParam.isEmpty()) {
                int studentId = Integer.parseInt(studentIdParam);
                List<ChatMessage> messages = chatDAO.getConversation(studentId);
                request.setAttribute("messages", messages);
                request.setAttribute("selectedStudentId", studentId);

                // Get student info
                UserDAO userDAO = new UserDAO();
                User selectedStudent = userDAO.getUserById(studentId);
                request.setAttribute("selectedStudent", selectedStudent);
            }

            request.getRequestDispatcher("admin_inbox.jsp").forward(request, response);
        } else {
            // Student: load own conversation
            int studentId = currentUser.getId();
            List<ChatMessage> messages = chatDAO.getConversation(studentId);
            request.setAttribute("messages", messages);
            request.getRequestDispatcher("complaint_chat.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        User currentUser = (User) session.getAttribute("currentUser");
        ChatDAO chatDAO = new ChatDAO();

        int senderId = currentUser.getId();
        int studentId;

        // Determine studentId (thread context)
        if ("ADMIN".equalsIgnoreCase(currentUser.getRole())) {
            String studentIdParam = request.getParameter("studentId");
            studentId = (studentIdParam != null && !studentIdParam.isEmpty())
                    ? Integer.parseInt(studentIdParam) : -1;
        } else {
            studentId = currentUser.getId();
        }

        // Check if there's a file upload
        Part filePart = null;
        try {
            filePart = request.getPart("attachment");
        } catch (Exception ignored) {}

        if (filePart != null && filePart.getSize() > 0) {
            // Handle file upload
            String fileName = extractFileName(filePart);
            String fileType = detectFileType(filePart.getContentType(), fileName);

            // Create permanent upload directory if needed (survives redeployment)
            File uploadDir = new File(UPLOAD_BASE_DIR + File.separator + UPLOAD_DIR);
            if (!uploadDir.exists()) uploadDir.mkdirs();

            // Save file with a unique timestamped name
            String uniqueName = System.currentTimeMillis() + "_" + fileName;
            filePart.write(uploadDir.getAbsolutePath() + File.separator + uniqueName);

            // URL served by FileServlet mapped to /uploads/*
            String fileUrl = request.getContextPath() + "/uploads/" + UPLOAD_DIR + "/" + uniqueName;
            chatDAO.saveFileMessageWithContext(senderId, studentId, fileUrl, fileType, fileName);
        } else {
            // Text message
            String messageText = request.getParameter("messageText");
            if (messageText != null && !messageText.trim().isEmpty()) {
                chatDAO.saveMessageWithContext(senderId, studentId, messageText.trim());
            }
        }

        // Redirect back
        if ("ADMIN".equalsIgnoreCase(currentUser.getRole())) {
            response.sendRedirect("chat?studentId=" + studentId);
        } else {
            response.sendRedirect("chat");
        }
    }

    private String extractFileName(Part part) {
        String contentDisp = part.getHeader("content-disposition");
        for (String token : contentDisp.split(";")) {
            if (token.trim().startsWith("filename")) {
                return token.substring(token.indexOf('=') + 1).trim().replace("\"", "");
            }
        }
        return "file_" + System.currentTimeMillis();
    }

    private String detectFileType(String contentType, String fileName) {
        if (contentType == null) contentType = "";
        String lowerName = fileName.toLowerCase();

        if (contentType.startsWith("image/")) return "image";
        if (contentType.startsWith("video/")) return "video";
        if (contentType.startsWith("audio/")) return "audio";
        if (lowerName.endsWith(".pdf") || lowerName.endsWith(".doc") ||
            lowerName.endsWith(".docx") || lowerName.endsWith(".xls") ||
            lowerName.endsWith(".xlsx") || lowerName.endsWith(".ppt") ||
            lowerName.endsWith(".pptx") || lowerName.endsWith(".txt")) return "document";
        return "document";
    }
}
