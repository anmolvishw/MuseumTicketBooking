<%@ page import="java.sql.*, com.museum.util.DBUtil" %>
<%
    String paymentId = request.getParameter("payment_id");
    String orderId = request.getParameter("order_id");
    String bookingId = request.getParameter("booking_id");
    String phone = "";
    String visitDate = "";

    try (Connection conn = DBUtil.getConnection()) {
        // Update payment status
        String sql = "UPDATE bookings SET payment_status = 'Paid' WHERE id = ? AND razorpay_order_id = ?";
        PreparedStatement pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, Integer.parseInt(bookingId));
        pstmt.setString(2, orderId);
        pstmt.executeUpdate();

        // Get phone and date to create the retrieve link
        String selectSql = "SELECT phone, visit_date FROM bookings WHERE id = ?";
        PreparedStatement selectPstmt = conn.prepareStatement(selectSql);
        selectPstmt.setInt(1, Integer.parseInt(bookingId));
        ResultSet rs = selectPstmt.executeQuery();
        if (rs.next()) {
            phone = rs.getString("phone");
            visitDate = rs.getDate("visit_date").toString();
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Booking Successful</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { display: flex; align-items: center; justify-content: center; height: 100vh; background-color: #f0f9f5; }
        .card { padding: 40px; text-align: center; border: none; border-radius: 15px; box-shadow: 0 8px 25px rgba(0,0,0,0.1); }
        .icon { font-size: 5rem; color: #198754; }
    </style>
</head>
<body>
    <div class="card">
        <div class="icon">&#10004;</div>
        <h1 class="display-4 text-success mt-3">Thank You!</h1>
        <p class="lead">Your booking is confirmed.</p>
        <hr>
        <p>A confirmation has been sent to your email.</p>
        <a href="ticket.jsp?phone=<%= phone %>&visitDate=<%= visitDate %>" class="btn btn-success mt-3">View & Print Your Ticket</a>
        <a href="index.jsp" class="btn btn-primary mt-3">Book Another Ticket</a>
    </div>
</body>
</html>
