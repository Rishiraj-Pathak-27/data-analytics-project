CREATE DATABASE IF NOT EXISTS ola_proj;
USE ola_proj;

SELECT COUNT(*) FROM bookings;

-- Questions based on the bookings table
 
# 1. Retrieve all successful bookings:

SELECT *
FROM bookings b
WHERE b.Booking_Status = 'Success';

-- with view

CREATE VIEW booking_status AS
(SELECT *
FROM bookings b
WHERE b.Booking_Status = 'Success');

SELECT *
FROM booking_status;

# 2. Find the average ride distance for each vehicle type:

SELECT b.Vehicle_Type,
       AVG(b.Ride_Distance) AS avg_ride_distance
FROM bookings b
GROUP BY b.Vehicle_Type;

-- with view

CREATE VIEW avg_ride_distance AS 
(SELECT b.Vehicle_Type,
       AVG(b.Ride_Distance) AS avg_ride_distance
FROM bookings b
GROUP BY b.Vehicle_Type);

SELECT * FROM avg_ride_distance;

# 3. Get the total number of cancelled rides by customers:

SELECT COUNT(*)
FROM bookings b
WHERE b.Booking_Status = 'Canceled by Customer';

-- with view

CREATE VIEW canceled_rides_by_customer AS 
(SELECT COUNT(*)
FROM bookings b
WHERE b.Booking_Status = 'Canceled by Customer');

SELECT * FROM canceled_rides_by_customer;

# 4. List the top 5 customers who booked the highest number of rides:

SELECT b.Customer_ID,
	   COUNT(b.Booking_ID) AS total_bookings
FROM bookings b
GROUP BY b.Customer_ID
ORDER BY total_bookings
LIMIT 5;

-- with view

CREATE VIEW top_5_booking AS 
(SELECT b.Customer_ID,
	   COUNT(b.Booking_ID) AS total_bookings
FROM bookings b
GROUP BY b.Customer_ID
ORDER BY total_bookings
LIMIT 5);

SELECT * FROM top_5_booking;
# 5. Get the number of rides cancelled by drivers due to personal and car-related issues:

SELECT COUNT(*) AS cancelled_rides_by_drivers
FROM bookings b
WHERE b.Canceled_Rides_by_Driver = 'Personal & Car related issue';

-- with view

CREATE VIEW cancelled_rides_by_drivers AS
(SELECT COUNT(*) AS cancelled_rides_by_drivers
FROM bookings b
WHERE b.Canceled_Rides_by_Driver = 'Personal & Car related issue');

SELECT * FROM cancelled_rides_by_drivers;

# 6. Find the top 5 customers who have made the highest total number of bookings across different booking categories.
# First, calculate the number of bookings made by each customer in each booking category.
# Then, calculate the total bookings made by each customer across all categories and display the top 5 customers in descending order of total bookings.

SELECT booking_count.Customer_ID,
	   SUM(booking_count.booking_per_customer) AS total_booking_per_customer
FROM
(SELECT b.Customer_ID,
	   COUNT(*) AS booking_per_customer
FROM bookings b
GROUP BY b.Customer_ID) AS booking_count
GROUP BY booking_count.Customer_ID
ORDER BY total_booking_per_customer DESC
LIMIT 5;

-- with view

CREATE VIEW highest_total_booking AS 
(SELECT booking_count.Customer_ID,
	   SUM(booking_count.booking_per_customer) AS total_booking_per_customer
FROM
(SELECT b.Customer_ID,
	   COUNT(*) AS booking_per_customer
FROM bookings b
GROUP BY b.Customer_ID) AS booking_count
GROUP BY booking_count.Customer_ID
ORDER BY total_booking_per_customer DESC
LIMIT 5);

SELECT * FROM highest_total_booking;

# 7. Find the maximum and minimum driver ratings for Prime Sedan bookings:

SELECT b.Vehicle_Type,
	   MAX(b.Driver_Ratings) AS max_driver_ratings,
       MIN(b.Driver_Ratings) AS min_driver_ratings
FROM bookings b
WHERE b.Vehicle_Type = 'Prime Sedan';

-- with view

CREATE VIEW max_min_driver_rating AS 
(SELECT b.Vehicle_Type,
	   MAX(b.Driver_Ratings) AS max_driver_ratings,
       MIN(b.Driver_Ratings) AS min_driver_ratings
FROM bookings b
WHERE b.Vehicle_Type = 'Prime Sedan');

SELECT * FROM max_min_driver_rating;

# 8. Retrieve all rides where payment was made using UPI:

SELECT *
FROM bookings b
WHERE b.Payment_Method = 'UPI';

-- with view

CREATE VIEW upi_payment_rides AS 
(SELECT *
FROM bookings b
WHERE b.Payment_Method = 'UPI');

SELECT * FROM upi_payment_rides;

# 9. Find the average customer rating per vehicle type:

SELECT b.Vehicle_Type,
	   ROUND(AVG(b.Customer_Rating),2) AS avg_customer_rating
FROM bookings b
GROUP BY b.Vehicle_Type;

-- with view

CREATE VIEW avg_cust_rating AS 
(SELECT b.Vehicle_Type,
	   ROUND(AVG(b.Customer_Rating),2) AS avg_customer_rating
FROM bookings b
GROUP BY b.Vehicle_Type);

SELECT * FROM avg_cust_rating;

# 10. Calculate the total booking value of rides completed successfully:

SELECT SUM(b.Booking_Value) AS total_booking_value
FROM bookings b
WHERE b.Booking_Status = 'Success';

-- with view

CREATE VIEW successful_total_bookings AS 
(SELECT SUM(b.Booking_Value) AS total_booking_value
FROM bookings b
WHERE b.Booking_Status = 'Success');

SELECT * FROM successful_total_bookings;

# 11. List all incomplete rides along with the reason:

SELECT b.Incomplete_Rides,
	   b.Incomplete_Rides_Reason
FROM bookings b
WHERE b.Incomplete_Rides = 'Yes';

-- with view

CREATE VIEW incomplete_rides AS
(SELECT b.Incomplete_Rides,
	   b.Incomplete_Rides_Reason
FROM bookings b
WHERE b.Incomplete_Rides = 'Yes');

SELECT * FROM incomplete_rides;