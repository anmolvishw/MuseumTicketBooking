<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, com.museum.util.DBUtil, java.util.ArrayList, java.util.List, java.text.DecimalFormat" %>
<%
    // --- Data Retrieval ---
    String phone = request.getParameter("phone");
    String visitDate = request.getParameter("visitDate");
    
    // --- Data Objects for holding information ---
    class TicketData {
        String ticketCode;
        String category;
    }
    
    class BookingData {
        String fullName;
        String visitDate;
        String visitorType;
        String bookingTime;
        double totalAmount;
        List<TicketData> tickets = new ArrayList<>();
    }

    BookingData booking = null;
    String errorMessage = null;
    
    // --- GST Calculation Variables ---
    double baseAmount = 0;
    double cgst = 0;
    double sgst = 0;
    DecimalFormat df = new DecimalFormat("#.00");

    if (phone != null && visitDate != null && !phone.trim().isEmpty() && !visitDate.trim().isEmpty()) {
        try (Connection conn = DBUtil.getConnection()) {
            // Fetch booking details including the total amount
            String bookingSql = "SELECT id, full_name, visitor_type, total_amount, booking_time FROM bookings WHERE phone = ? AND visit_date = ? AND payment_status = 'Paid'";
            PreparedStatement bookingPstmt = conn.prepareStatement(bookingSql);
            bookingPstmt.setString(1, phone);
            bookingPstmt.setString(2, visitDate);
            ResultSet bookingRs = bookingPstmt.executeQuery();

            if (bookingRs.next()) {
                booking = new BookingData();
                booking.fullName = bookingRs.getString("full_name");
                booking.visitorType = bookingRs.getString("visitor_type");
                booking.visitDate = visitDate;
                booking.totalAmount = bookingRs.getDouble("total_amount");
                
                // --- FIX: Added a null check for the booking timestamp ---
                Timestamp bookingTimestamp = bookingRs.getTimestamp("booking_time");
                booking.bookingTime = (bookingTimestamp != null) ? bookingTimestamp.toString() : "N/A";
                
                int bookingId = bookingRs.getInt("id");

                // Fetch individual ticket details
                String ticketSql = "SELECT ticket_code, category FROM tickets WHERE booking_id = ?";
                PreparedStatement ticketPstmt = conn.prepareStatement(ticketSql);
                ticketPstmt.setInt(1, bookingId);
                ResultSet ticketRs = ticketPstmt.executeQuery();
                while(ticketRs.next()) {
                    TicketData ticket = new TicketData();
                    ticket.ticketCode = ticketRs.getString("ticket_code");
                    ticket.category = ticketRs.getString("category");
                    booking.tickets.add(ticket);
                }

                // --- Perform GST Calculation ---
                // Reverse calculate from the total amount (Total = Base + 18% GST)
                baseAmount = booking.totalAmount / 1.18;
                double totalGst = booking.totalAmount - baseAmount;
                cgst = totalGst / 2;
                sgst = totalGst / 2;

            } else {
                errorMessage = "No confirmed booking found for this phone number and date.";
            }
        } catch (Exception e) {
            e.printStackTrace();
            errorMessage = "An error occurred while retrieving your booking.";
        }
    } else {
        errorMessage = "Please provide a phone number and visit date.";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Museum E-Ticket</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- QR Code Library -->
    <script src="https://cdn.jsdelivr.net/npm/qrcode-generator/qrcode.js"></script>
    <style>
        body {
            background-color: #e9ecef;
        }
        .page-container {
            display: flex;
            justify-content: center;
            padding: 40px 0;
        }
        /* A4 Sheet Styling */
        .a4-sheet {
            width: 21cm;
            min-height: 29.7cm;
            padding: 2cm;
            margin: 1cm auto;
            border: 1px #D3D3D3 solid;
            border-radius: 5px;
            background: white;
            box-shadow: 0 0 5px rgba(0, 0, 0, 0.1);
            font-family: 'Times New Roman', Times, serif;
        }
        .ticket-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 2px solid #000;
            padding-bottom: 15px;
        }
        .ticket-header img {
            max-height: 80px;
        }
        .ticket-header h4 {
            font-weight: bold;
            margin: 0;
        }
        .booking-details {
            margin-top: 30px;
            border: 1px solid #dee2e6;
            padding: 15px;
            border-radius: 5px;
        }
        .ticket-grid {
            margin-top: 30px;
        }
        .ticket {
            border: 1px dashed #6c757d;
            padding: 15px;
            margin-bottom: 20px;
            border-radius: 10px;
        }
        .qr-code {
            width: 100px;
            height: 100px;
            margin: 0 auto;
        }
        .fare-details {
            margin-top: 40px;
        }
        .terms-conditions {
            margin-top: 40px;
            font-size: 0.8rem;
            color: #6c757d;
        }
        .terms-conditions h6 {
            font-weight: bold;
            color: #000;
        }
        .no-print {
            text-align: center;
            margin-bottom: 20px;
        }

        /* Print-specific styles */
        @media print {
            body {
                background-color: white;
                margin: 0;
            }
            .page-container {
                padding: 0;
            }
            .no-print {
                display: none;
            }
            .a4-sheet {
                margin: 0;
                border: none;
                border-radius: 0;
                width: auto;
                min-height: initial;
                box-shadow: none;
                page-break-after: always;
            }
        }
        @page {
            size: A4;
            margin: 0;
        }
    </style>
</head>
<body>
    <div class="page-container">
        <div>
            <div class="no-print">
                <button class="btn btn-success" onclick="window.print()">Print Ticket</button>
                <a href="index.html" class="btn btn-secondary">Back to Home</a>
            </div>

            <% if (booking != null) { %>
            <div class="a4-sheet">
                <!-- Header with Logos -->
                <div class="ticket-header">
                    <img src="https://upload.wikimedia.org/wikipedia/commons/thumb/5/55/Emblem_of_India.svg/1200px-Emblem_of_India.svg.png" alt="Govt. Logo"
                         onerror="this.style.display='none'">
                    <h4>MUSEUM E-TICKET</h4>
                    <img src="https://placehold.co/200x100/ffffff/000000?text=Museum+Logo" alt="Museum Logo"
                         onerror="this.style.display='none'">
                </div>

                <!-- Booking Details Section -->
                <div class="booking-details">
                    <div class="row">
                        <div class="col-6"><strong>Booked For:</strong> <%= booking.fullName %></div>
                        <div class="col-6"><strong>Date of Visit:</strong> <%= booking.visitDate %></div>
                        <div class="col-6"><strong>Booking Time:</strong> <%= booking.bookingTime %></div>
                        <div class="col-6"><strong>Visitor Type:</strong> <%= booking.visitorType %></div>
                    </div>
                </div>

                <!-- Individual Tickets Grid -->
                <div class="ticket-grid">
                    <h5>Your Tickets (<%= booking.tickets.size() %>)</h5>
                    <div class="row">
                    <% for (TicketData ticket : booking.tickets) { %>
                        <div class="col-6">
                            <div class="ticket">
                                <div class="row align-items-center">
                                    <div class="col-7">
                                        <h6><strong><%= ticket.category.toUpperCase() %></strong> TICKET</h6>
                                        <p class="mb-0"><small>Ticket Code:</small></p>
                                        <p><strong><%= ticket.ticketCode %></strong></p>
                                    </div>
                                    <div class="col-5">
                                        <div id="qr-<%= ticket.ticketCode %>" class="qr-code"></div>
                                        <script type="text/javascript">
                                            var qr = qrcode(0, 'L');
                                            qr.addData('<%= ticket.ticketCode %>');
                                            qr.make();
                                            document.getElementById('qr-<%= ticket.ticketCode %>').innerHTML = qr.createImgTag(3, 4);
                                        </script>
                                    </div>
                                </div>
                            </div>
                        </div>
                    <% } %>
                    </div>
                </div>

                <!-- Fare Breakdown Table -->
                <div class="fare-details">
                    <h5>Fare Breakdown</h5>
                    <table class="table table-bordered">
                        <tbody>
                            <tr>
                                <td>Base Amount</td>
                                <td class="text-end">₹ <%= df.format(baseAmount) %></td>
                            </tr>
                            <tr>
                                <td>CGST (9%)</td>
                                <td class="text-end">₹ <%= df.format(cgst) %></td>
                            </tr>
                            <tr>
                                <td>SGST (9%)</td>
                                <td class="text-end">₹ <%= df.format(sgst) %></td>
                            </tr>
                            <tr class="fw-bold">
                                <td>Total Amount Paid</td>
                                <td class="text-end">₹ <%= df.format(booking.totalAmount) %></td>
                            </tr>
                        </tbody>
                    </table>
                </div>

                <!-- Terms and Conditions -->
                <div class="terms-conditions">
                    <h6>Terms & Conditions</h6>
                    <ol>
                        <li>This ticket is valid only for the date and time specified.</li>
                        <li>Entry will be permitted only upon presenting this ticket at the counter. Each QR code is valid for one entry per person.</li>
                        <li>This ticket is non-transferable and non-refundable.</li>
                        <li>Photography without flash is permitted. Videography is strictly prohibited.</li>
                        <li>Bags and other personal belongings must be deposited at the cloakroom.</li>
                        <li>The management reserves the right of admission.</li>
                    </ol>
                </div>
            </div>
            <% } else { %>
                <div class="alert alert-danger text-center">
                    <h4>Oops!</h4>
                    <p><%= errorMessage %></p>
                    <a href="retrieve.jsp" class="btn btn-primary no-print">Try Again</a>
                </div>
            <% } %>
        </div>
    </div>
</body>
</html>
