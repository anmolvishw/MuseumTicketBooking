package com.museum.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.UUID;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import org.json.JSONObject;
import com.razorpay.*;
import com.museum.util.DBUtil;

@WebServlet("/booking")
public class BookingServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    private static final String RAZORPAY_KEY_ID = "rzp_test_rQtkgF6X8oSjR3"; // IMPORTANT: Replace
    private static final String RAZORPAY_KEY_SECRET = "dRySResJ8XFg0qzf6joXNV7Q"; // IMPORTANT: Replace

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String visitDateStr = request.getParameter("visitDate");
        String visitorType = request.getParameter("visitorType");
        int numAdults = Integer.parseInt(request.getParameter("numAdults"));
        int numChildren = Integer.parseInt(request.getParameter("numChildren"));
        double totalAmount = Double.parseDouble(request.getParameter("totalAmount"));

        int bookingId = -1;
        String razorpayOrderId = null;

        try (Connection conn = DBUtil.getConnection()) {
            conn.setAutoCommit(false); // Start transaction

            // 1. Save main booking details
            String bookingSql = "INSERT INTO bookings (full_name, email, phone, visit_date, visitor_type, total_amount, payment_status) VALUES (?, ?, ?, ?, ?, ?, 'Pending')";
            PreparedStatement bookingPstmt = conn.prepareStatement(bookingSql, Statement.RETURN_GENERATED_KEYS);
            bookingPstmt.setString(1, fullName);
            bookingPstmt.setString(2, email);
            bookingPstmt.setString(3, phone);
            bookingPstmt.setString(4, visitDateStr);
            bookingPstmt.setString(5, visitorType);
            bookingPstmt.setDouble(6, totalAmount);
            bookingPstmt.executeUpdate();

            ResultSet generatedKeys = bookingPstmt.getGeneratedKeys();
            if (generatedKeys.next()) {
                bookingId = generatedKeys.getInt(1);
            } else {
                throw new Exception("Failed to create booking, no ID obtained.");
            }

            // 2. Generate and save individual tickets
            String ticketSql = "INSERT INTO tickets (booking_id, ticket_code, category) VALUES (?, ?, ?)";
            PreparedStatement ticketPstmt = conn.prepareStatement(ticketSql);
            // Adult tickets
            for (int i = 0; i < numAdults; i++) {
                ticketPstmt.setInt(1, bookingId);
                ticketPstmt.setString(2, "TKT-AD-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase());
                ticketPstmt.setString(3, "Adult");
                ticketPstmt.addBatch();
            }
            // Child tickets
            for (int i = 0; i < numChildren; i++) {
                ticketPstmt.setInt(1, bookingId);
                ticketPstmt.setString(2, "TKT-CH-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase());
                ticketPstmt.setString(3, "Child");
                ticketPstmt.addBatch();
            }
            ticketPstmt.executeBatch();

            // 3. Create Razorpay Order
            RazorpayClient razorpay = new RazorpayClient(RAZORPAY_KEY_ID, RAZORPAY_KEY_SECRET);
            JSONObject orderRequest = new JSONObject();
            orderRequest.put("amount", totalAmount * 100); // Amount in paise
            orderRequest.put("currency", "INR");
            orderRequest.put("receipt", "receipt_booking_" + bookingId);
            Order order = razorpay.orders.create(orderRequest);
            razorpayOrderId = order.get("id");

            // 4. Update booking with Razorpay Order ID
            String updateSql = "UPDATE bookings SET razorpay_order_id = ? WHERE id = ?";
            PreparedStatement updatePstmt = conn.prepareStatement(updateSql);
            updatePstmt.setString(1, razorpayOrderId);
            updatePstmt.setInt(2, bookingId);
            updatePstmt.executeUpdate();

            conn.commit(); // Commit transaction

            // 5. Send Order details back to the frontend
            response.setContentType("application/json");
            response.getWriter().write(new JSONObject()
                .put("status", "success")
                .put("orderId", razorpayOrderId)
                .put("amount", totalAmount * 100)
                .put("key", RAZORPAY_KEY_ID)
                .put("bookingId", bookingId)
                .toString());

        } catch (Exception e) {
            e.printStackTrace();
            response.setContentType("application/json");
            response.getWriter().write(new JSONObject()
                .put("status", "error")
                .put("message", e.getMessage())
                .toString());
        }
    }
}
