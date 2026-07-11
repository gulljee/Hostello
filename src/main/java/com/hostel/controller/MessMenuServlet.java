package com.hostel.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.File;
import java.io.IOException;

@WebServlet("/upload-mess-menu")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,       // 1MB
    maxFileSize = 20 * 1024 * 1024,         // 20MB
    maxRequestSize = 25 * 1024 * 1024       // 25MB
)
public class MessMenuServlet extends HttpServlet {

    private static final String MESS_MENU_DIR = "mess_menu";
    private static final String CURRENT_MENU_FILE = "current_menu.png";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Return the URL of the current mess menu
        String fileUrl = request.getContextPath() + "/uploads/" + MESS_MENU_DIR + "/" + CURRENT_MENU_FILE;
        
        // Simple JSON response or plain text. We will send plain text for simplicity.
        response.setContentType("text/plain");
        response.getWriter().write(fileUrl);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        // Only admin should upload, but we check if session exists
        if (session == null || session.getAttribute("currentUser") == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        Part filePart = request.getPart("menuImage");

        if (filePart != null && filePart.getSize() > 0) {
            File uploadDir = new File(ChatServlet.UPLOAD_BASE_DIR + File.separator + MESS_MENU_DIR);
            if (!uploadDir.exists()) uploadDir.mkdirs();

            // Save file as current_menu.png, overwriting previous if any
            filePart.write(uploadDir.getAbsolutePath() + File.separator + CURRENT_MENU_FILE);

            String fileUrl = request.getContextPath() + "/uploads/" + MESS_MENU_DIR + "/" + CURRENT_MENU_FILE;
            response.setContentType("text/plain");
            response.getWriter().write(fileUrl);
        } else {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
}
