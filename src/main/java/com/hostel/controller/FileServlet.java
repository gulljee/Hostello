package com.hostel.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.*;
import java.net.URLConnection;
import java.nio.file.Files;

/**
 * Serves uploaded chat files from the permanent upload directory on disk.
 * Mapped to /uploads/* so that files survive server restarts and redeployments.
 */
@WebServlet("/uploads/*")
public class FileServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // pathInfo will be something like /chat_uploads/1234567890_photo.png
        String pathInfo = request.getPathInfo();
        if (pathInfo == null || pathInfo.equals("/")) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        // Resolve file against the permanent base directory
        File file = new File(ChatServlet.UPLOAD_BASE_DIR + pathInfo);

        // Security: make sure path doesn't escape the base dir (path traversal protection)
        if (!file.getCanonicalPath().startsWith(new File(ChatServlet.UPLOAD_BASE_DIR).getCanonicalPath())) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        if (!file.exists() || !file.isFile()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        // Determine MIME type
        String mimeType = URLConnection.guessContentTypeFromName(file.getName());
        if (mimeType == null) {
            mimeType = "application/octet-stream";
        }

        response.setContentType(mimeType);
        response.setContentLengthLong(file.length());

        // Cache headers so browser doesn't re-request every time
        response.setHeader("Cache-Control", "public, max-age=86400");

        try (InputStream in = new BufferedInputStream(Files.newInputStream(file.toPath()));
             OutputStream out = response.getOutputStream()) {
            byte[] buffer = new byte[8192];
            int bytesRead;
            while ((bytesRead = in.read(buffer)) != -1) {
                out.write(buffer, 0, bytesRead);
            }
        }
    }
}
