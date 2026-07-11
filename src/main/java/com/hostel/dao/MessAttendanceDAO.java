package com.hostel.dao;

import com.hostel.util.DBConnection;

import java.sql.*;
import java.time.LocalDate;
import java.util.HashSet;
import java.util.Set;

public class MessAttendanceDAO {

    /**
     * Save (or update) a single meal attendance for a student on a given day.
     * mealType must be "AFTERNOON" or "EVENING".
     * Once saved, that meal column is locked (not overwritten).
     */
    public void saveMeal(int studentId, int day, int month, int year, String mealType, boolean attended) {
        try {
            Connection conn = DBConnection.getConnection();

            // Check if a row already exists for this day
            String check = "SELECT afternoon_saved, evening_saved FROM mess_attendance WHERE student_id = ? AND day = ? AND month = ? AND year = ?";
            PreparedStatement checkPst = conn.prepareStatement(check);
            checkPst.setInt(1, studentId);
            checkPst.setInt(2, day);
            checkPst.setInt(3, month);
            checkPst.setInt(4, year);
            ResultSet rs = checkPst.executeQuery();

            if (rs.next()) {
                // Row exists – only update the column that hasn't been saved yet
                boolean afternoonSaved = rs.getBoolean("afternoon_saved");
                boolean eveningSaved = rs.getBoolean("evening_saved");

                if ("AFTERNOON".equals(mealType) && !afternoonSaved) {
                    String update = "UPDATE mess_attendance SET afternoon = ?, afternoon_saved = true WHERE student_id = ? AND day = ? AND month = ? AND year = ?";
                    PreparedStatement upst = conn.prepareStatement(update);
                    upst.setBoolean(1, attended);
                    upst.setInt(2, studentId);
                    upst.setInt(3, day);
                    upst.setInt(4, month);
                    upst.setInt(5, year);
                    upst.executeUpdate();
                } else if ("EVENING".equals(mealType) && !eveningSaved) {
                    String update = "UPDATE mess_attendance SET evening = ?, evening_saved = true WHERE student_id = ? AND day = ? AND month = ? AND year = ?";
                    PreparedStatement upst = conn.prepareStatement(update);
                    upst.setBoolean(1, attended);
                    upst.setInt(2, studentId);
                    upst.setInt(3, day);
                    upst.setInt(4, month);
                    upst.setInt(5, year);
                    upst.executeUpdate();
                }
                // If already saved, do nothing (locked)
            } else {
                // No row yet – insert a fresh one with only the relevant column set
                boolean isAfternoon = "AFTERNOON".equals(mealType);
                String insert = "INSERT INTO mess_attendance (student_id, day, month, year, afternoon, afternoon_saved, evening, evening_saved) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
                PreparedStatement pst = conn.prepareStatement(insert);
                pst.setInt(1, studentId);
                pst.setInt(2, day);
                pst.setInt(3, month);
                pst.setInt(4, year);
                pst.setBoolean(5, isAfternoon ? attended : false);
                pst.setBoolean(6, isAfternoon);           // afternoon_saved
                pst.setBoolean(7, isAfternoon ? false : attended);
                pst.setBoolean(8, !isAfternoon);          // evening_saved
                pst.executeUpdate();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    /**
     * Legacy compatibility: save both meals at once for a day (used by old code paths).
     */
    public void saveAttendance(int studentId, int day, int month, int year, boolean afternoon, boolean evening) {
        saveMeal(studentId, day, month, year, "AFTERNOON", afternoon);
        saveMeal(studentId, day, month, year, "EVENING", evening);
    }

    /**
     * Returns a Set of strings indicating which meals are SAVED (locked) for this student this month.
     * Format: "day_AFTERNOON_SAVED", "day_EVENING_SAVED" (locked), "day_AFTERNOON", "day_EVENING" (attended)
     */
    public Set<String> getStudentAttendanceThisMonth(int studentId) {
        Set<String> saved = new HashSet<>();
        try {
            LocalDate now = LocalDate.now();
            int month = now.getMonthValue();
            int year = now.getYear();

            Connection conn = DBConnection.getConnection();
            String sql = "SELECT day, afternoon, afternoon_saved, evening, evening_saved FROM mess_attendance WHERE student_id = ? AND month = ? AND year = ?";
            PreparedStatement pst = conn.prepareStatement(sql);
            pst.setInt(1, studentId);
            pst.setInt(2, month);
            pst.setInt(3, year);
            ResultSet rs = pst.executeQuery();
            while (rs.next()) {
                int day = rs.getInt("day");
                if (rs.getBoolean("afternoon_saved")) {
                    saved.add(day + "_AFTERNOON_SAVED");
                    if (rs.getBoolean("afternoon")) saved.add(day + "_AFTERNOON");
                }
                if (rs.getBoolean("evening_saved")) {
                    saved.add(day + "_EVENING_SAVED");
                    if (rs.getBoolean("evening")) saved.add(day + "_EVENING");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return saved;
    }

}
