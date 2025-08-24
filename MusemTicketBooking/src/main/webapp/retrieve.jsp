<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Retrieve Your Ticket</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background-color: #f4f7f6; display: flex; align-items: center; justify-content: center; height: 100vh; }
        .retrieve-container { max-width: 500px; width: 100%; background: #ffffff; padding: 40px; border-radius: 20px; box-shadow: 0 15px 40px rgba(0,0,0,0.08); text-align: center; }
        .retrieve-container h2 { margin-bottom: 20px; }
        .btn-primary { background: linear-gradient(90deg, #4776E6, #8E54E9); border: none; padding: 12px; }
    </style>
</head>
<body>
    <div class="retrieve-container">
        <h2>Find Your Booking</h2>
        <p>Enter the phone number and visit date used during booking.</p>
        <form action="ticket.jsp" method="GET">
            <div class="form-floating mb-3">
                <input type="tel" class="form-control" id="phone" name="phone" placeholder="9876543210" required>
                <label for="phone">Phone Number</label>
            </div>
            <div class="form-floating mb-3">
                <input type="date" class="form-control" id="visitDate" name="visitDate" required>
                <label for="visitDate">Date of Visit</label>
            </div>
            <div class="d-grid">
                <button type="submit" class="btn btn-primary">Retrieve Ticket</button>
            </div>
        </form>
         <div class="mt-3">
            <a href="booking.html">Back to Booking</a>
        </div>
    </div>
</body>
</html>
