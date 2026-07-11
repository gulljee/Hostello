package com.hostel.util;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnection {
    private static Connection connection = null;

    public static Connection getConnection() {
        if (connection != null) {
            return connection;
        } else {
            try {
                Class.forName("org.postgresql.Driver");
                
                java.util.Properties props = new java.util.Properties();
                java.io.InputStream in = Thread.currentThread().getContextClassLoader().getResourceAsStream("config.properties");
                if (in == null) {
                    throw new RuntimeException("Could not find config.properties on classpath");
                }
                props.load(in);
                
                String url = props.getProperty("db.url");
                String user = props.getProperty("db.user");
                String password = props.getProperty("db.password");

                connection = DriverManager.getConnection(url, user, password);
            } catch (Exception e) {
                e.printStackTrace();
            }
            return connection;
        }
    }

    public static void main(String[] args) {
        if(getConnection() != null) {
            System.out.println("Connection Success!");
        } else {
            System.out.println("Connection Failed!");
        }
    }

}
