package com.museum.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBUtil {
    private static final String URL = "jdbc:mysql://localhost:3306/museum_db";
    private static final String USER = "root"; // Change if you have a different username
    private static final String PASSWORD = "admin"; // IMPORTANT: Change to your MySQL password

    public static Connection getConnection() {
        Connection connection = null;
        try {
            // Register the MySQL driver
            Class.forName("com.mysql.cj.jdbc.Driver");
            // Get the connection
            connection = DriverManager.getConnection(URL, USER, PASSWORD);
        } catch (ClassNotFoundException | SQLException e) {
            e.printStackTrace();
            System.err.println("Error connecting to the database: " + e.getMessage());
        }
        return connection;
    }
}
