<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Booking Failed</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { display: flex; align-items: center; justify-content: center; height: 100vh; background-color: #fdf1f1; }
        .card { padding: 40px; text-align: center; border: none; border-radius: 15px; box-shadow: 0 8px 25px rgba(0,0,0,0.1); }
        .icon { font-size: 5rem; color: #dc3545; }
    </style>
</head>
<body>
    <div class="card">
        <div class="icon">&#10060;</div>
        <h1 class="display-4 text-danger mt-3">Payment Failed</h1>
        <p class="lead">Unfortunately, we could not process your payment.</p>
        <hr>
        <p>Please try again or use a different payment method.</p>
        <a href="index.jsp" class="btn btn-danger mt-3">Try Again</a>
    </div>
</body>
</html>
