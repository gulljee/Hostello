package com.hostel.dao;

import com.hostel.model.ChatMessage;
import com.hostel.model.User;
import com.hostel.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ChatDAO {

    /**
     * Save a text message to DB
     */
    public boolean saveMessage(int senderId, String messageText) {
        try {
            Connection conn = DBConnection.getConnection();
            String sql = "INSERT INTO chat_messages (sender_id, message_text) VALUES (?, ?)";
            PreparedStatement pst = conn.prepareStatement(sql);
            pst.setInt(1, senderId);
            pst.setString(2, messageText);
            return pst.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Save a file message to DB
     */
    public boolean saveFileMessage(int senderId, String fileUrl, String fileType, String fileName) {
        try {
            Connection conn = DBConnection.getConnection();
            String sql = "INSERT INTO chat_messages (sender_id, file_url, file_type, file_name) VALUES (?, ?, ?, ?)";
            PreparedStatement pst = conn.prepareStatement(sql);
            pst.setInt(1, senderId);
            pst.setString(2, fileUrl);
            pst.setString(3, fileType);
            pst.setString(4, fileName);
            return pst.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Get all messages for a specific student (conversation between student and admin)
     */
    public List<ChatMessage> getMessagesForStudent(int studentId) {
        List<ChatMessage> messages = new ArrayList<>();
        try {
            Connection conn = DBConnection.getConnection();
            String sql = "SELECT cm.*, u.full_name as sender_name, u.role as sender_role " +
                         "FROM chat_messages cm " +
                         "JOIN users u ON cm.sender_id = u.user_id " +
                         "WHERE cm.student_id = ? " +
                         "ORDER BY cm.sent_at ASC";
            PreparedStatement pst = conn.prepareStatement(sql);
            pst.setInt(1, studentId);
            ResultSet rs = pst.executeQuery();
            while (rs.next()) {
                ChatMessage msg = mapRow(rs);
                messages.add(msg);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return messages;
    }

    /**
     * Get all messages in a conversation thread (student_id context)
     */
    public List<ChatMessage> getConversation(int studentId) {
        List<ChatMessage> messages = new ArrayList<>();
        try {
            Connection conn = DBConnection.getConnection();
            String sql = "SELECT cm.*, u.full_name as sender_name, u.role as sender_role " +
                         "FROM chat_messages cm " +
                         "JOIN users u ON cm.sender_id = u.user_id " +
                         "WHERE cm.student_id = ? " +
                         "ORDER BY cm.sent_at ASC";
            PreparedStatement pst = conn.prepareStatement(sql);
            pst.setInt(1, studentId);
            ResultSet rs = pst.executeQuery();
            while (rs.next()) {
                ChatMessage msg = mapRow(rs);
                messages.add(msg);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return messages;
    }

    /**
     * Save a message with student_id context (for conversation threading)
     */
    public boolean saveMessageWithContext(int senderId, int studentId, String messageText) {
        try {
            Connection conn = DBConnection.getConnection();
            String sql = "INSERT INTO chat_messages (sender_id, student_id, message_text) VALUES (?, ?, ?)";
            PreparedStatement pst = conn.prepareStatement(sql);
            pst.setInt(1, senderId);
            pst.setInt(2, studentId);
            pst.setString(3, messageText);
            return pst.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Save a file message with student_id context
     */
    public boolean saveFileMessageWithContext(int senderId, int studentId, String fileUrl, String fileType, String fileName) {
        try {
            Connection conn = DBConnection.getConnection();
            String sql = "INSERT INTO chat_messages (sender_id, student_id, file_url, file_type, file_name) VALUES (?, ?, ?, ?, ?)";
            PreparedStatement pst = conn.prepareStatement(sql);
            pst.setInt(1, senderId);
            pst.setInt(2, studentId);
            pst.setString(3, fileUrl);
            pst.setString(4, fileType);
            pst.setString(5, fileName);
            return pst.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Get all students who have sent at least one message
     */
    public List<User> getStudentsWithMessages() {
        List<User> students = new ArrayList<>();
        try {
            Connection conn = DBConnection.getConnection();
            String sql = "SELECT DISTINCT u.user_id, u.full_name, u.username, u.role, u.email " +
                         "FROM chat_messages cm " +
                         "JOIN users u ON cm.student_id = u.user_id " +
                         "ORDER BY u.full_name ASC";
            PreparedStatement pst = conn.prepareStatement(sql);
            ResultSet rs = pst.executeQuery();
            while (rs.next()) {
                User u = new User();
                u.setId(rs.getInt("user_id"));
                u.setFullName(rs.getString("full_name"));
                u.setUsername(rs.getString("username"));
                u.setRole(rs.getString("role"));
                u.setEmail(rs.getString("email"));
                students.add(u);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return students;
    }

    /**
     * Get unread message count for a student
     */
    public int getUnreadCount(int studentId) {
        try {
            Connection conn = DBConnection.getConnection();
            String sql = "SELECT COUNT(*) FROM chat_messages WHERE student_id = ? AND is_read = false AND sender_id != (SELECT user_id FROM users WHERE role = 'ADMIN' LIMIT 1)";
            PreparedStatement pst = conn.prepareStatement(sql);
            pst.setInt(1, studentId);
            ResultSet rs = pst.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    private ChatMessage mapRow(ResultSet rs) throws SQLException {
        ChatMessage msg = new ChatMessage();
        msg.setId(rs.getInt("message_id"));
        msg.setSenderId(rs.getInt("sender_id"));
        msg.setSenderName(rs.getString("sender_name"));
        msg.setSenderRole(rs.getString("sender_role"));
        msg.setMessageText(rs.getString("message_text"));
        msg.setFileUrl(rs.getString("file_url"));
        msg.setFileType(rs.getString("file_type"));
        msg.setFileName(rs.getString("file_name"));
        msg.setSentAt(rs.getTimestamp("sent_at"));
        return msg;
    }
}
