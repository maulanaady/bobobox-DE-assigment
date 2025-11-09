-- B. SQL Query Challenges
-- =============================
-- 2. Below are query to search the booking that at 'Pod' type location
-- and guests gave rating at 5 in the corresponding review

WITH booking_co AS (
    SELECT
        b.Booking_ID,
        b.Guest_ID,
        b.Location_ID,
        b.Booking_Date,
        b.Check_In_Date,
        DATE_ADD(b.Check_In_Date, INTERVAL b.Duration DAY) AS Check_Out_Date,
        b.Total_Price
    FROM Bookings b
)

SELECT
    g.Guest_Name,
    l.Location_Name,
    b.Booking_Date,
    LAG(b.Check_Out_Date) OVER (
        PARTITION BY g.Guest_ID
        ORDER BY b.Check_In_Date
    ) AS Previous_Check_Out_Date,
    b.Total_Price,
    r.Rating
FROM booking_co b
INNER JOIN Bookings b 
    ON b.Booking_ID = b.Booking_ID
INNER JOIN Guests g 
    ON b.Guest_ID = g.Guest_ID
INNER JOIN Locations l 
    ON b.Location_ID = l.Location_ID
    AND l.Type = 'Pod'
INNER JOIN Reviews r 
    ON b.Booking_ID = r.Booking_ID
    AND r.Rating = 5
ORDER BY g.Guest_Name, b.Booking_Date;



-- 3. Below are query to calculate the total number of bookings and the average rating for
-- each City where Bobobox has locations that match criterias:
-- - Only include cities that have an average rating of 4.0 or higher
-- and cities that have a total of at least 10 bookings.

SELECT
    l.City,
    COUNT(b.Booking_ID) AS Total_Bookings,
    AVG(r.Rating) AS Average_Rating
FROM Locations l
INNER JOIN Bookings b ON l.Location_ID = b.Location_ID
INNER JOIN Reviews r ON b.Booking_ID = r.Booking_ID
GROUP BY l.City
HAVING 
    avg(r.Rating) >= 4.0
    AND count(b.Booking_ID) >= 10
ORDER BY COUNT(b.Booking_ID) DESC;
