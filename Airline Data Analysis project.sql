create database Airline ;
use Airline;
CREATE TABLE Flights (
    flight_id INT PRIMARY KEY,
    airline_id INT,
    route_id INT,
    flight_date DATE,
    departure_time TIME,
    arrival_time TIME,
    status VARCHAR(20), -- On-Time, Delayed, Cancelled
    delay_minutes INT
);
CREATE TABLE Airlines (
    airline_id INT PRIMARY KEY,
    airline_name VARCHAR(100)
);
CREATE TABLE Routes (
    route_id INT PRIMARY KEY,
    source_airport VARCHAR(50),
    destination_airport VARCHAR(50),
    distance_km INT
);
CREATE TABLE Tickets (
    ticket_id INT PRIMARY KEY,
    flight_id INT,
    passenger_id INT,
    price DECIMAL(10,2),
    booking_date DATE
);
INSERT INTO Airlines VALUES (1, 'IndiGo'), (2, 'Air India'), (3, 'SpiceJet');

INSERT INTO Routes VALUES 
(1, 'Mumbai', 'Delhi', 1150),
(2, 'Bangalore', 'Hyderabad', 500),
(3, 'Pune', 'Kolkata', 1600),
(4,'nashik','goa',17000),
(5,'jalgaon','pune',2000);

INSERT INTO Flights VALUES
(101, 1, 1, '2025-09-01', '08:00', '10:30', 'On-Time', 0),
(102, 2, 1, '2025-09-01', '14:00', '16:45', 'Delayed', 45),
(103, 3, 2, '2025-09-02', '09:30', '10:45', 'Cancelled', NULL),
(104, 1, 3, '2025-09-03', '07:15', '09:45', 'On-Time', 0),
(105, 2, 2, '2025-09-03', '12:00', '13:15', 'Delayed', 30);
INSERT INTO Tickets VALUES
(1001, 101, 201, 5500, '2025-08-15'),
(1002, 102, 202, 6200, '2025-08-20'),
(1003, 103, 203, 4000, '2025-08-25'),
(1004, 104, 204, 7200, '2025-08-28'),
(1005, 105, 205, 4500, '2025-08-29');

--Most delayed routes
SELECT r.source_airport, r.destination_airport, 
       AVG(f.delay_minutes) AS avg_delay
FROM Flights f
JOIN Routes r ON f.route_id = r.route_id
WHERE f.status = 'Delayed'
GROUP BY r.source_airport, r.destination_airport
ORDER BY avg_delay DESC;
 --Airline with best on-time performance
SELECT a.airline_name,
       SUM(CASE WHEN f.status = 'On-Time' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS on_time_percentage
FROM Flights f
JOIN Airlines a ON f.airline_id = a.airline_id
GROUP BY a.airline_name
ORDER BY on_time_percentage DESC;
--Busiest airport (departure count)
SELECT r.source_airport, COUNT(*) AS total_departures
FROM Flights f
JOIN Routes r ON f.route_id = r.route_id
GROUP BY r.source_airport
ORDER BY total_departures DESC;

--Monthly revenue per airline
SELECT a.airline_name, 
       FORMAT(t.booking_date, 'yyyy-MM') AS month,
       SUM(t.price) AS total_revenue
FROM Tickets t
JOIN Flights f ON t.flight_id = f.flight_id
JOIN Airlines a ON f.airline_id = a.airline_id
GROUP BY a.airline_name, FORMAT(t.booking_date, 'yyyy-MM')
ORDER BY month, total_revenue DESC;
--Find Top 5 Most Profitable Routes
SELECT TOP 5 
    r.source_airport, 
    r.destination_airport, 
    SUM(t.price) AS total_revenue
FROM Tickets t
JOIN Flights f ON t.flight_id = f.flight_id
JOIN Routes r ON f.route_id = r.route_id
GROUP BY r.source_airport, r.destination_airport
ORDER BY total_revenue DESC;
--Detect Airlines with More than 30% Cancellations
SELECT 
    a.airline_name,
    COUNT(*) AS total_flights,
    SUM(CASE WHEN f.status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_flights,
    (SUM(CASE WHEN f.status = 'Cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) AS cancellation_rate
FROM Flights f
JOIN Airlines a ON f.airline_id = a.airline_id
GROUP BY a.airline_name
HAVING (SUM(CASE WHEN f.status = 'Cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) > 30;
