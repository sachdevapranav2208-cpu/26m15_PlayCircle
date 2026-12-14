
-- PlayCircle: Sports Partner Matching & Court Booking System

CREATE DATABASE playcircle_db;
USE playcircle_db;

CREATE TABLE Users (
    user_id        INT          PRIMARY KEY,
    full_name      VARCHAR(60)  NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    phone          VARCHAR(15)  NOT NULL UNIQUE,
    date_of_birth  DATE         NOT NULL,
    city           VARCHAR(40)  NOT NULL
);

CREATE TABLE Sports (
    sport_id    INT         PRIMARY KEY,
    sport_name  VARCHAR(40) NOT NULL UNIQUE,
    category    VARCHAR(20) NOT NULL,
    CONSTRAINT chk_sport_category CHECK (category IN ('Racket', 'Team'))
);

CREATE TABLE Venues (
    venue_id    INT          PRIMARY KEY,
    venue_name  VARCHAR(60)  NOT NULL,
    area        VARCHAR(40)  NOT NULL,
    city        VARCHAR(40)  NOT NULL,
    address     VARCHAR(120) NOT NULL
);

CREATE TABLE Courts (
    court_id     INT           PRIMARY KEY,
    venue_id     INT           NOT NULL,
    sport_id     INT           NOT NULL,
    court_name   VARCHAR(50)   NOT NULL,
    hourly_rate  DECIMAL(10,2) NOT NULL,
    is_active    BOOLEAN       NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_court_venue FOREIGN KEY (venue_id) REFERENCES Venues(venue_id),
    CONSTRAINT fk_court_sport FOREIGN KEY (sport_id) REFERENCES Sports(sport_id),
    CONSTRAINT uq_court_name  UNIQUE (venue_id, court_name),
    CONSTRAINT chk_hourly_rate CHECK (hourly_rate > 0)
);

CREATE TABLE Play_Sessions (
    session_id      INT         PRIMARY KEY,
    host_user_id    INT         NOT NULL,
    court_id        INT         NOT NULL,
    session_date    DATE        NOT NULL,
    start_time      TIME        NOT NULL,
    end_time        TIME        NOT NULL,
    max_players     INT         NOT NULL,
    session_level   VARCHAR(15) NOT NULL,
    session_status  VARCHAR(15) NOT NULL DEFAULT 'Open',
    CONSTRAINT fk_session_host  FOREIGN KEY (host_user_id) REFERENCES Users(user_id),
    CONSTRAINT fk_session_court FOREIGN KEY (court_id) REFERENCES Courts(court_id),
    CONSTRAINT chk_session_time CHECK (end_time > start_time),
    CONSTRAINT chk_max_players  CHECK (max_players BETWEEN 2 AND 22),
    CONSTRAINT chk_level  CHECK (session_level IN ('Beginner', 'Intermediate', 'Advanced')),
    CONSTRAINT chk_status CHECK (session_status IN ('Open', 'Full', 'Completed', 'Cancelled'))
);

CREATE TABLE Session_Participants (
    session_id            INT         NOT NULL,
    user_id               INT         NOT NULL,
    joined_at             DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    participation_status  VARCHAR(15) NOT NULL,
    PRIMARY KEY (session_id, user_id),
    CONSTRAINT fk_sp_session FOREIGN KEY (session_id) REFERENCES Play_Sessions(session_id),
    CONSTRAINT fk_sp_user    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    CONSTRAINT chk_participation CHECK (participation_status IN ('Confirmed', 'Attended', 'Cancelled'))
);

CREATE TABLE Court_Bookings (
    booking_id         INT           PRIMARY KEY,
    session_id         INT           NOT NULL UNIQUE,
    booked_by_user_id  INT           NOT NULL,
    booking_date       DATE          NOT NULL,
    booking_start      TIME          NOT NULL,
    booking_end        TIME          NOT NULL,
    total_amount       DECIMAL(10,2) NOT NULL,
    booking_status     VARCHAR(15)   NOT NULL,
    CONSTRAINT fk_booking_session FOREIGN KEY (session_id) REFERENCES Play_Sessions(session_id),
    CONSTRAINT fk_booking_user    FOREIGN KEY (booked_by_user_id) REFERENCES Users(user_id),
    CONSTRAINT chk_booking_time   CHECK (booking_end > booking_start),
    CONSTRAINT chk_booking_amount CHECK (total_amount > 0),
    CONSTRAINT chk_booking_status CHECK (booking_status IN ('Pending', 'Confirmed', 'Cancelled'))
);

CREATE TABLE Booking_Contributions (
    booking_id           INT           NOT NULL,
    user_id              INT           NOT NULL,
    contribution_amount  DECIMAL(10,2) NOT NULL,
    payment_status       VARCHAR(15)   NOT NULL DEFAULT 'Pending',
    paid_at              DATETIME      NULL,
    PRIMARY KEY (booking_id, user_id),
    CONSTRAINT fk_bc_booking FOREIGN KEY (booking_id) REFERENCES Court_Bookings(booking_id),
    CONSTRAINT fk_bc_user    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    CONSTRAINT chk_contribution   CHECK (contribution_amount > 0),
    CONSTRAINT chk_payment_status CHECK (payment_status IN ('Pending', 'Paid'))
);

-- PART 2: SAMPLE DATA

INSERT INTO Users (user_id, full_name, email, phone, date_of_birth, city) VALUES
(1, 'Aarav Mehta', 'aarav.mehta@gmail.com', '9820011001', '2004-03-14', 'Mumbai'),
(2, 'Diya Shah', 'diya.shah@yahoo.com', '9820011002', '2005-07-22', 'Mumbai'),
(3, 'Kabir Rao', 'kabir.rao@gmail.com', '9822011003', '2003-11-05', 'Pune'),
(4, 'Ananya Iyer', 'ananya.iyer@outlook.com', '9820011004', '2006-01-30', 'Mumbai'),
(5, 'Rohan Das', 'rohan.das@gmail.com', '9822011005', '2005-09-18', 'Pune'),
(6, 'Ishita Kapoor', 'ishita.kapoor@gmail.com', '9820011006', '2006-05-09', 'Mumbai'),
(7, 'Vivaan Joshi', 'vivaan.joshi@yahoo.com', '9822011007', '2004-12-01', 'Pune'),
(8, 'Meera Nair', 'meera.nair@gmail.com', '9820011008', '2005-02-17', 'Mumbai'),
(9, 'Arjun Singh', 'arjun.singh@outlook.com', '9820011009', '2003-08-25', 'Mumbai'),
(10, 'Sana Khan', 'sana.khan@gmail.com', '9822011010', '2006-10-12', 'Pune'),
(11, 'Neel Patil', 'neel.patil@gmail.com', '9822011011', '2005-04-03', 'Pune'),
(12, 'Tara Menon', 'tara.menon@yahoo.com', '9820011012', '2004-06-21', 'Mumbai');

INSERT INTO Sports (sport_id, sport_name, category) VALUES
(1, 'Badminton', 'Racket'),
(2, 'Football', 'Team'),
(3, 'Basketball', 'Team'),
(4, 'Tennis', 'Racket'),
(5, 'Table Tennis', 'Racket');

INSERT INTO Venues (venue_id, venue_name, area, city, address) VALUES
(1, 'Smash Arena', 'Andheri West', 'Mumbai', '12 Link Road, Andheri West'),
(2, 'Kickoff Turf', 'Powai', 'Mumbai', '4 Hiranandani Gardens, Powai'),
(3, 'Hoop Central', 'Koregaon Park', 'Pune', '22 North Main Road, Koregaon Park'),
(4, 'Ace Sports Club', 'Bandra West', 'Mumbai', '8 Carter Road, Bandra West'),
(5, 'Spin Zone', 'Baner', 'Pune', '15 Baner Road, Baner');

INSERT INTO Courts (court_id, venue_id, sport_id, court_name, hourly_rate, is_active) VALUES
(1, 1, 1, 'Badminton Court A', 500.00, TRUE),
(2, 1, 1, 'Badminton Court B', 450.00, TRUE),
(3, 2, 2, 'Football Turf 1', 1200.00, TRUE),
(4, 2, 2, 'Football Turf 2', 1000.00, TRUE),
(5, 3, 3, 'Basketball Court 1', 900.00, TRUE),
(6, 4, 4, 'Tennis Court A', 800.00, TRUE),
(7, 4, 1, 'Badminton Court C', 550.00, FALSE),
(8, 5, 5, 'Table Tennis Room 1', 300.00, TRUE),
(9, 5, 5, 'Table Tennis Room 2', 300.00, TRUE);

INSERT INTO Play_Sessions (session_id, host_user_id, court_id, session_date, start_time, end_time, max_players, session_level, session_status) VALUES
(101, 1, 1, '2026-12-05', '07:00:00', '09:00:00', 4, 'Intermediate', 'Completed'),
(102, 2, 3, '2026-12-05', '18:00:00', '20:00:00', 10, 'Beginner', 'Completed'),
(103, 3, 5, '2026-12-06', '17:00:00', '19:00:00', 6, 'Advanced', 'Completed'),
(104, 4, 6, '2026-12-08', '08:00:00', '10:00:00', 4, 'Intermediate', 'Completed'),
(105, 5, 8, '2026-12-10', '16:00:00', '17:00:00', 4, 'Beginner', 'Completed'),
(106, 1, 2, '2026-12-12', '07:00:00', '08:00:00', 4, 'Advanced', 'Completed'),
(107, 6, 3, '2026-12-13', '19:00:00', '21:00:00', 10, 'Intermediate', 'Completed'),
(108, 3, 5, '2026-12-19', '18:00:00', '20:00:00', 6, 'Intermediate', 'Open'),
(109, 7, 6, '2026-12-20', '07:00:00', '09:00:00', 4, 'Advanced', 'Open'),
(110, 8, 1, '2026-12-23', '19:00:00', '21:00:00', 4, 'Beginner', 'Open'),
(111, 2, 8, '2027-01-02', '10:00:00', '12:00:00', 4, 'Intermediate', 'Open'),
(112, 5, 3, '2027-01-03', '17:00:00', '18:00:00', 10, 'Beginner', 'Cancelled');

INSERT INTO Session_Participants (session_id, user_id, joined_at, participation_status) VALUES
(101, 1, '2026-12-01 09:15:00', 'Attended'),
(101, 2, '2026-12-02 10:15:00', 'Attended'),
(101, 4, '2026-12-03 11:15:00', 'Attended'),
(101, 8, '2026-12-04 12:15:00', 'Attended'),
(102, 2, '2026-12-01 09:15:00', 'Attended'),
(102, 1, '2026-12-02 10:15:00', 'Attended'),
(102, 4, '2026-12-03 11:15:00', 'Attended'),
(102, 6, '2026-12-04 12:15:00', 'Attended'),
(102, 8, '2026-12-04 13:15:00', 'Attended'),
(102, 9, '2026-12-04 14:15:00', 'Attended'),
(103, 3, '2026-12-02 09:15:00', 'Attended'),
(103, 5, '2026-12-03 10:15:00', 'Attended'),
(103, 7, '2026-12-04 11:15:00', 'Attended'),
(103, 10, '2026-12-05 12:15:00', 'Attended'),
(104, 4, '2026-12-04 09:15:00', 'Attended'),
(104, 6, '2026-12-05 10:15:00', 'Attended'),
(104, 9, '2026-12-06 11:15:00', 'Attended'),
(105, 5, '2026-12-06 09:15:00', 'Attended'),
(105, 7, '2026-12-07 10:15:00', 'Attended'),
(105, 10, '2026-12-08 11:15:00', 'Attended'),
(105, 3, '2026-12-09 12:15:00', 'Attended'),
(106, 1, '2026-12-08 09:15:00', 'Attended'),
(106, 8, '2026-12-09 10:15:00', 'Attended'),
(107, 6, '2026-12-09 09:15:00', 'Attended'),
(107, 1, '2026-12-10 10:15:00', 'Attended'),
(107, 2, '2026-12-11 11:15:00', 'Attended'),
(107, 9, '2026-12-12 12:15:00', 'Attended'),
(107, 8, '2026-12-12 13:15:00', 'Attended'),
(108, 3, '2026-12-15 09:15:00', 'Confirmed'),
(108, 5, '2026-12-16 10:15:00', 'Confirmed'),
(108, 10, '2026-12-17 11:15:00', 'Confirmed'),
(109, 7, '2026-12-16 09:15:00', 'Confirmed'),
(109, 1, '2026-12-17 10:15:00', 'Confirmed'),
(110, 8, '2026-12-19 09:15:00', 'Confirmed'),
(110, 4, '2026-12-20 10:15:00', 'Confirmed'),
(110, 6, '2026-12-21 11:15:00', 'Confirmed'),
(111, 2, '2026-12-29 09:15:00', 'Confirmed'),
(111, 5, '2026-12-30 10:15:00', 'Confirmed'),
(111, 10, '2026-12-31 11:15:00', 'Confirmed'),
(112, 5, '2026-12-30 09:15:00', 'Cancelled');

INSERT INTO Court_Bookings (booking_id, session_id, booked_by_user_id, booking_date, booking_start, booking_end, total_amount, booking_status) VALUES
(201, 101, 1, '2026-12-01', '07:00:00', '09:00:00', 1000.00, 'Confirmed'),
(202, 102, 2, '2026-12-02', '18:00:00', '20:00:00', 2400.00, 'Confirmed'),
(203, 103, 3, '2026-12-02', '17:00:00', '19:00:00', 1800.00, 'Confirmed'),
(204, 104, 4, '2026-12-04', '08:00:00', '10:00:00', 1600.00, 'Confirmed'),
(205, 105, 5, '2026-12-07', '16:00:00', '17:00:00', 300.00, 'Confirmed'),
(206, 106, 1, '2026-12-09', '07:00:00', '08:00:00', 450.00, 'Confirmed'),
(207, 107, 6, '2026-12-10', '19:00:00', '21:00:00', 2400.00, 'Confirmed'),
(208, 108, 3, '2026-12-14', '18:00:00', '20:00:00', 1800.00, 'Pending'),
(209, 109, 7, '2026-12-15', '07:00:00', '09:00:00', 1600.00, 'Pending'),
(210, 110, 8, '2026-12-17', '19:00:00', '21:00:00', 1000.00, 'Pending');

INSERT INTO Booking_Contributions (booking_id, user_id, contribution_amount, payment_status, paid_at) VALUES
(201, 1, 250.00, 'Paid', '2026-12-02 10:30:00'),
(201, 2, 250.00, 'Paid', '2026-12-02 11:30:00'),
(201, 4, 250.00, 'Paid', '2026-12-02 12:30:00'),
(201, 8, 250.00, 'Paid', '2026-12-02 13:30:00'),
(202, 2, 400.00, 'Paid', '2026-12-03 10:30:00'),
(202, 1, 400.00, 'Paid', '2026-12-03 11:30:00'),
(202, 4, 400.00, 'Paid', '2026-12-03 12:30:00'),
(202, 6, 400.00, 'Paid', '2026-12-03 13:30:00'),
(202, 8, 400.00, 'Paid', '2026-12-03 14:30:00'),
(202, 9, 400.00, 'Pending', NULL),
(203, 3, 450.00, 'Paid', '2026-12-03 10:30:00'),
(203, 5, 450.00, 'Paid', '2026-12-03 11:30:00'),
(203, 7, 450.00, 'Paid', '2026-12-03 12:30:00'),
(203, 10, 450.00, 'Paid', '2026-12-03 13:30:00'),
(204, 4, 600.00, 'Paid', '2026-12-05 10:30:00'),
(204, 6, 500.00, 'Paid', '2026-12-05 11:30:00'),
(204, 9, 500.00, 'Paid', '2026-12-05 12:30:00'),
(205, 5, 75.00, 'Paid', '2026-12-08 10:30:00'),
(205, 7, 75.00, 'Paid', '2026-12-08 11:30:00'),
(205, 10, 75.00, 'Paid', '2026-12-08 12:30:00'),
(205, 3, 75.00, 'Paid', '2026-12-08 13:30:00'),
(206, 1, 225.00, 'Paid', '2026-12-10 10:30:00'),
(206, 8, 225.00, 'Paid', '2026-12-10 11:30:00'),
(207, 6, 480.00, 'Paid', '2026-12-11 10:30:00'),
(207, 1, 480.00, 'Paid', '2026-12-11 11:30:00'),
(207, 2, 480.00, 'Pending', NULL),
(207, 9, 480.00, 'Paid', '2026-12-11 13:30:00'),
(207, 8, 480.00, 'Paid', '2026-12-11 14:30:00'),
(208, 3, 600.00, 'Paid', '2026-12-15 10:30:00'),
(208, 5, 600.00, 'Pending', NULL),
(208, 10, 600.00, 'Pending', NULL),
(209, 7, 800.00, 'Paid', '2026-12-16 10:30:00'),
(209, 1, 800.00, 'Pending', NULL),
(210, 8, 250.00, 'Paid', '2026-12-18 10:30:00'),
(210, 4, 250.00, 'Pending', NULL),
(210, 6, 250.00, 'Pending', NULL);

Show tables;
SELECT * FROM Users;
SELECT * FROM Sports;
SELECT * FROM Venues;
SELECT * FROM Courts;
SELECT * FROM Play_Sessions;
SELECT * FROM Session_Participants;
SELECT * FROM Court_Bookings;
SELECT * FROM Booking_Contributions;


-- PART 3: INSERT, UPDATE AND DELETE

-- Add a temporary test user
INSERT INTO Users (user_id, full_name, email, phone, date_of_birth, city)
VALUES (99, 'Test User', 'test.user@gmail.com', '9000000099', '2005-01-01', 'Mumbai');

-- Change the test user's city
UPDATE Users
SET city = 'Pune'
WHERE user_id = 99;

-- Remove the test user
DELETE FROM Users
WHERE user_id = 99;

-- Invalid operations: 
-- Invalid 1: 
INSERT INTO Users (user_id, full_name, email, phone, date_of_birth, city)
VALUES (98, 'Duplicate Email', 'aarav.mehta@gmail.com', '9000000098', '2005-01-01', 'Mumbai');

-- Invalid 2: 
INSERT INTO Courts (court_id, venue_id, sport_id, court_name, hourly_rate, is_active)
VALUES (99, 1, 1, 'Invalid Court', -100.00, TRUE);

-- 
-- PART 5: TRANSACTIONS AND ACID
-- 

-- 5.1 Practical transaction: 
START TRANSACTION;

-- Step 1: 
SELECT session_id, max_players, session_status
FROM Play_Sessions
WHERE session_id = 110
FOR UPDATE;

-- Step 2: 
SELECT COUNT(*) AS current_players
FROM Session_Participants
WHERE session_id = 110
  AND participation_status <> 'Cancelled';

-- Step 3: 
INSERT INTO Session_Participants (session_id, user_id, joined_at, participation_status)
VALUES (110, 2, '2026-12-18 20:10:00', 'Confirmed');

-- Step 4: 
INSERT INTO Booking_Contributions (booking_id, user_id, contribution_amount, payment_status)
VALUES (210, 2, 250.00, 'Pending');

-- Step 5: 
UPDATE Play_Sessions
SET session_status = 'Full'
WHERE session_id = 110;

COMMIT;

SELECT ps.session_id, ps.session_status,
       COUNT(sp.user_id) AS players, ps.max_players
FROM Play_Sessions ps
INNER JOIN Session_Participants sp ON ps.session_id = sp.session_id
WHERE ps.session_id = 110
GROUP BY ps.session_id, ps.session_status, ps.max_players;


-- Q1
SELECT ps.session_id, ps.session_date, DAYNAME(ps.session_date) AS play_day, s.sport_name, ps.session_level FROM Play_Sessions ps INNER JOIN Courts c ON ps.court_id = c.court_id INNER JOIN Sports s ON c.sport_id = s.sport_id WHERE DAYNAME(ps.session_date) IN ('Saturday', 'Sunday') AND ps.session_level IN ('Intermediate', 'Advanced') AND ps.session_date BETWEEN '2026-12-01' AND '2026-12-31' ORDER BY ps.session_date, ps.start_time;

-- Q2
SELECT CONCAT(full_name, ' (', city, ')') AS player, email, YEAR(date_of_birth) AS birth_year FROM Users WHERE email LIKE '%@gmail.com' AND date_of_birth >= '2005-01-01' ORDER BY date_of_birth DESC;

-- Q3
SELECT cb.booking_id, c.court_name, ps.session_date, cb.total_amount, cb.booking_status FROM Court_Bookings cb INNER JOIN Play_Sessions ps ON cb.session_id = ps.session_id INNER JOIN Courts c ON ps.court_id = c.court_id WHERE cb.total_amount BETWEEN 1000 AND 2000 ORDER BY cb.total_amount DESC, cb.booking_id;

-- Q4
SELECT COUNT(*) AS confirmed_bookings, SUM(total_amount) AS total_revenue, ROUND(AVG(total_amount), 2) AS average_booking, MAX(total_amount) AS largest_booking, MIN(total_amount) AS smallest_booking FROM Court_Bookings WHERE booking_status = 'Confirmed';

-- Q5
SELECT COUNT(*) AS paid_contributions, COUNT(DISTINCT user_id) AS paying_players, SUM(contribution_amount) AS amount_collected, ROUND(AVG(contribution_amount), 2) AS average_share FROM Booking_Contributions WHERE payment_status = 'Paid';

-- Q6
SELECT c.court_name, COUNT(cb.booking_id) AS bookings, SUM(cb.total_amount) AS revenue, ROUND(AVG(cb.total_amount), 2) AS avg_booking_value FROM Court_Bookings cb INNER JOIN Play_Sessions ps ON cb.session_id = ps.session_id INNER JOIN Courts c ON ps.court_id = c.court_id WHERE cb.booking_status = 'Confirmed' GROUP BY c.court_id, c.court_name HAVING SUM(cb.total_amount) >= 1500 ORDER BY revenue DESC;

-- Q7
SELECT u.full_name, u.city, COUNT(*) AS sessions_joined FROM Session_Participants sp INNER JOIN Users u ON sp.user_id = u.user_id WHERE sp.participation_status <> 'Cancelled' GROUP BY u.user_id, u.full_name, u.city HAVING COUNT(*) >= 4 ORDER BY sessions_joined DESC, u.full_name;

-- Q8
SELECT ps.session_id, ps.session_date, ps.start_time, ps.end_time, c.court_name, v.venue_name, v.area FROM Play_Sessions ps INNER JOIN Courts c ON ps.court_id = c.court_id INNER JOIN Venues v ON c.venue_id = v.venue_id WHERE ps.session_status = 'Open' ORDER BY ps.session_date, ps.start_time;

-- Q9
SELECT cb.booking_id, u.full_name AS player, bc.contribution_amount, ROUND(bc.contribution_amount * 100.0 / cb.total_amount, 1) AS share_percent FROM Booking_Contributions bc INNER JOIN Users u ON bc.user_id = u.user_id INNER JOIN Court_Bookings cb ON bc.booking_id = cb.booking_id WHERE bc.payment_status = 'Pending' ORDER BY cb.booking_id, u.full_name;

-- Q10
SELECT c.court_id, c.court_name, v.venue_name, c.hourly_rate FROM Courts c INNER JOIN Venues v ON c.venue_id = v.venue_id LEFT JOIN Play_Sessions ps ON c.court_id = ps.court_id WHERE ps.session_id IS NULL AND c.is_active = TRUE ORDER BY v.venue_name, c.court_name;

-- Q11
SELECT ps.session_level, COUNT(*) AS sessions, ROUND(AVG(t.players), 1) AS avg_players, ROUND(AVG(t.players * 100.0 / ps.max_players), 1) AS avg_fill_percent FROM (SELECT session_id, COUNT(*) AS players FROM Session_Participants WHERE participation_status <> 'Cancelled' GROUP BY session_id) AS t INNER JOIN Play_Sessions ps ON t.session_id = ps.session_id GROUP BY ps.session_level ORDER BY avg_fill_percent DESC;

-- Q12
SELECT c.court_name, c.hourly_rate, COUNT(cb.booking_id) AS bookings, SUM(cb.total_amount) AS booking_value FROM Courts c INNER JOIN Play_Sessions ps ON ps.court_id = c.court_id INNER JOIN Court_Bookings cb ON cb.session_id = ps.session_id WHERE c.hourly_rate > (SELECT AVG(hourly_rate) FROM Courts WHERE is_active = TRUE) GROUP BY c.court_id, c.court_name, c.hourly_rate ORDER BY booking_value DESC;