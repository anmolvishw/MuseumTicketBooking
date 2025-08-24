package com.museum.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import org.json.JSONObject;
import com.museum.util.DBUtil;

@WebServlet("/calculateFare")
public class FareServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String visitorType = request.getParameter("visitorType");
        String visitDateStr = request.getParameter("visitDate");
        int numAdults = Integer.parseInt(request.getParameter("numAdults"));
        int numChildren = Integer.parseInt(request.getParameter("numChildren"));

        // Determine if it's a weekday or weekend
        LocalDate visitDate = LocalDate.parse(visitDateStr, DateTimeFormatter.ISO_LOCAL_DATE);
        DayOfWeek day = visitDate.getDayOfWeek();
        String dayType = (day == DayOfWeek.SATURDAY || day == DayOfWeek.SUNDAY) ? "Weekend" : "Weekday";

        double adultPrice = 0;
        double childPrice = 0;
        double totalAmount = 0;

        try (Connection conn = DBUtil.getConnection()) {
            // Get adult price
            String adultSql = "SELECT price FROM fares WHERE visitor_type = ? AND category = 'Adult' AND day_type = ?";
            PreparedStatement adultPstmt = conn.prepareStatement(adultSql);
            adultPstmt.setString(1, visitorType);
            adultPstmt.setString(2, dayType);
            ResultSet adultRs = adultPstmt.executeQuery();
            if (adultRs.next()) {
                adultPrice = adultRs.getDouble("price");
            }

            // Get child price
            String childSql = "SELECT price FROM fares WHERE visitor_type = ? AND category = 'Child' AND day_type = ?";
            PreparedStatement childPstmt = conn.prepareStatement(childSql);
            childPstmt.setString(1, visitorType);
            childPstmt.setString(2, dayType);
            ResultSet childRs = childPstmt.executeQuery();
            if (childRs.next()) {
                childPrice = childRs.getDouble("price");
            }
            
            totalAmount = (numAdults * adultPrice) + (numChildren * childPrice);

            response.setContentType("application/json");
            response.getWriter().write(new JSONObject()
                .put("status", "success")
                .put("totalAmount", String.format("%.2f", totalAmount))
                .toString());

        } catch (Exception e) {
            e.printStackTrace();
            response.setContentType("application/json");
            response.getWriter().write(new JSONObject()
                .put("status", "error")
                .put("message", "Could not calculate fare.")
                .toString());
        }
    }
}
