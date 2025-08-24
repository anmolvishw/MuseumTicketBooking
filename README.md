# Museum Ticket Booking - Chat Based Service

![Museum Hero](https://images.unsplash.com/photo-1582222538994-495953344734?q=80&w=2070&auto=format&fit=crop)

A full-stack, multi-page web application designed to serve as the official portal for a national museum. This project provides a modern, interactive, and user-friendly experience for visitors, moving beyond traditional static forms. Its standout feature is an AI-powered chat and voice assistant that allows users to book tickets through a seamless, conversational interface.

---

## ✨ Key Features

* **Official Government-Style Landing Page:** A professional, multi-section homepage with a video background, animated counters, news, and official branding.
* **Interactive Chat & Voice Booking:** A floating chat widget on the landing page that guides users through the entire booking process using text or voice commands.
* **Dynamic Fare Calculation:** A real-time fare checker that calculates ticket prices based on visitor type (National/International), date (Weekday/Weekend), and group size.
* **Secure Online Payments:** Full integration with the Razorpay payment gateway to handle secure online transactions.
* **Dynamic E-Ticket Generation:** Upon successful payment, the system generates a professional, A4-printable e-ticket with unique QR codes, booking details, and a complete GST breakdown.
* **Multi-Page Architecture:** Includes separate, detailed pages for About Us, Gallery, Contact, and more, all with a consistent and modern design.
* **Responsive Design:** The entire website is fully responsive and optimized for a seamless experience on desktops, tablets, and mobile devices.

---

## 🖼️ GUI / Screenshots

Here are some key UI elements of the project:

| Landing Page                                                                                                                              | Booking Form                                                                                                                                |
| ----------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------- |
| The official, government-style landing page with a video background, marquee, and animated sections.                                      | The modern booking form with a clean layout and real-time fare calculation.                                                                 |
| ![Landing Page](https://i.imgur.com/8a1b2c3.png)                                                                                          | ![Booking Form](https://i.imgur.com/4d5e6f7.png)                                                                                           |
| **Chat & Voice Assistant** | **Printable E-Ticket** |
| The interactive chat widget guides users through booking with suggested replies and voice commands.                                       | The professional, A4-printable ticket with QR codes, logos, and a full GST breakdown.                                                       |
| ![Chat & Voice Assistant](https://i.imgur.com/9g0h1j2.png)                                                                                | ![Printable E-Ticket](https://i.imgur.com/5f6g7h8.png)                                                                                     |

---

## 🛠️ Technology Stack

* **Frontend:** HTML5, CSS3, JavaScript (ES6), Bootstrap 5
* **Backend:** Java (Servlets, JSP)
* **Database:** MySQL
* **Payment Gateway:** Razorpay API
* **Web Server:** Apache Tomcat
* **Build Tool:** Apache Maven
* **IDE:** Eclipse

---

## 🚀 Setup and Installation Guide

Follow these steps to get the project running on your local machine.

### Prerequisites

* **Java Development Kit (JDK):** Version 8 or higher.
* **Apache Maven:** To manage project dependencies.
* **Apache Tomcat:** Version 9 or higher to deploy the web application.
* **MySQL Workbench:** Or any other MySQL client to set up the database.
* **Eclipse IDE for Enterprise Java and Web Developers:** Recommended for easy setup.

### 1. Database Setup

1.  Open MySQL Workbench and connect to your local database server.
2.  Create a new database named `museum_db`.
3.  Run the SQL script located at `src/main/resources/database_schema.sql` (or copy the script from our conversation) to create and populate the necessary tables (`fares`, `bookings`, `tickets`).

### 2. Backend Configuration

1.  **Database Credentials:**
    * Navigate to `src/main/java/com/museum/util/DBUtil.java`.
    * Update the `PASSWORD` constant with your MySQL root password.

2.  **Razorpay API Keys:**
    * Navigate to `src/main/java/com/museum/controller/BookingServlet.java`.
    * Replace `"YOUR_KEY_ID"` and `"YOUR_KEY_SECRET"` with your actual Test Mode keys from your Razorpay dashboard.

### 3. Build and Run the Project

1.  **Import into Eclipse:** Import the project into Eclipse as an "Existing Maven Project".
2.  **Build the Project:** Right-click the project > `Maven` > `Update Project...` to download all dependencies specified in `pom.xml`.
3.  **Configure Server:** Add your Apache Tomcat server to the "Servers" view in Eclipse.
4.  **Deploy:** Right-click the project > `Run As` > `Run on Server`. Select your configured Tomcat server.
5.  **Access the Application:** Open your web browser and navigate to:
    `http://localhost:8080/MuseumTicketBooking/`

    *(Note: The port `8080` may be different if you have configured Tomcat to use another port.)*

---

## 📂 Project Structure


MuseumTicketBooking/
├── src/
│   └── main/
│       ├── java/
│       │   └── com/museum/
│       │       ├── controller/ (Servlets: BookingServlet, FareServlet, etc.)
│       │       └── util/ (DBUtil.java)
│       └── webapp/
│           ├── index.html (Main Landing Page)
│           ├── booking.html (Ticket Booking Form)
│           ├── about.html, gallery.html, contact.html (Content Pages)
│           └── success.jsp, retrieve.jsp, ticket.jsp (Dynamic JSP pages)
├── pom.xml (Maven Dependencies)
└── README.md (This file)


---

## 👤 Author

* **Your Name**
* *Affiliation:* G.L. Bajaj Institute of Technology & Management

---

## 🔮 Future Scope

* Implement multi-language support for international visitors.
* Develop user accounts for viewing booking history and saving details.
* Integrate a full 3D virtual tour of the museum galleries.
* Create a dedicated mobile application for a better on-the-go experience.
