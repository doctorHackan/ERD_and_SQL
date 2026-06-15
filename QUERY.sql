-- =========================================================================
-- SYSTEM: Football Ticket Booking System Database Setup Template
-- DESCRIPTION: Completed DDL Template for Table Creation & Data Insertion
-- =========================================================================

-- DROP TABLES IF THEY ALREADY EXIST TO PREVENT CONFLICTS
DROP TABLE IF EXISTS Bookings;
DROP TABLE IF EXISTS Matches;
DROP TABLE IF EXISTS Users;

-- =========================================================================
-- 1. CREATE USERS TABLE
-- =========================================================================
CREATE TABLE Users (
    user_id SERIAL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    role VARCHAR(50) NOT NULL,
    phone_number VARCHAR(20),
    
    -- Primary Key Constraint
    CONSTRAINT pk_users PRIMARY KEY (user_id),
    
    -- Unique Constraint to prevent duplicate registrations
    CONSTRAINT uq_users_email UNIQUE (email),
    
    -- Check Constraint restricting role to valid application roles
    CONSTRAINT chk_users_role CHECK (role IN ('Football Fan', 'Ticket Manager'))
);

-- =========================================================================
-- 2. CREATE MATCHES TABLE
-- =========================================================================
CREATE TABLE Matches (
    match_id SERIAL,
    fixture VARCHAR(200) NOT NULL,
    tournament_category VARCHAR(100) NOT NULL,
    base_ticket_price NUMERIC(10, 2) NOT NULL,
    match_status VARCHAR(50) NOT NULL,
    
    -- Primary Key Constraint
    CONSTRAINT pk_matches PRIMARY KEY (match_id),
    
    -- Check Constraint ensuring base ticket price is non-negative
    CONSTRAINT chk_matches_price CHECK (base_ticket_price >= 0.00),
    
    -- Check Constraint restricting match statuses
    CONSTRAINT chk_matches_status CHECK (match_status IN ('Available', 'Selling Fast', 'Sold Out'))
);

-- =========================================================================
-- 3. CREATE BOOKINGS TABLE
-- =========================================================================
CREATE TABLE Bookings (
    booking_id SERIAL,
    user_id INT NOT NULL,
    match_id INT NOT NULL,
    seat_number VARCHAR(10),
    payment_status VARCHAR(50),
    total_cost NUMERIC(10, 2) NOT NULL,
    
    -- Primary Key Constraint
    CONSTRAINT pk_bookings PRIMARY KEY (booking_id),
    
    -- Foreign Key linking to Users table (Deletes bookings cleanly if user account is deleted)
    CONSTRAINT fk_bookings_user FOREIGN KEY (user_id) 
        REFERENCES Users(user_id) ON DELETE CASCADE,
        
    -- Foreign Key linking to Matches table (Deletes bookings if match fixture is abandoned/canceled)
    CONSTRAINT fk_bookings_match FOREIGN KEY (match_id) 
        REFERENCES Matches(match_id) ON DELETE CASCADE,
        
    -- Check Constraint protecting transaction logic against negative costs
    CONSTRAINT chk_bookings_cost CHECK (total_cost >= 0.00),
    
    -- Check Constraint validating explicit workflows (allows NULL for uninitiated states)
    CONSTRAINT chk_bookings_payment CHECK (payment_status IN ('Pending', 'Confirmed'))
);


-- =========================================================================
-- DATA SEEDING: INSERT SAMPLE DATA INTO USERS
-- =========================================================================
INSERT INTO Users (user_id, full_name, email, role, phone_number) VALUES
(1, 'Tanvir Rahman', 'tanvir@mail.com', 'Football Fan', '+8801711111111'),
(2, 'Asif Haque', 'asif@mail.com', 'Football Fan', '+8801722222222'),
(3, 'Sajjad Rahman', 'sajjad@mail.com', 'Ticket Manager', '+8801733333333'),
(4, 'Jannat Ara', 'jannat@mail.com', 'Football Fan', NULL);



-- =========================================================================
-- DATA SEEDING: INSERT SAMPLE DATA INTO MATCHES
-- =========================================================================
INSERT INTO Matches (match_id, fixture, tournament_category, base_ticket_price, match_status) VALUES
(101, 'Real Madrid vs Barcelona', 'Champions League', 150.00, 'Available'),
(102, 'Man City vs Liverpool', 'Premier League', 120.00, 'Selling Fast'),
(103, 'Bayern Munich vs PSG', 'Champions League', 130.00, 'Available'),
(104, 'AC Milan vs Inter Milan', 'Serie A', 90.00, 'Sold Out'),
(105, 'Juventus vs Roma', 'Serie A', 80.00, 'Available');


-- =========================================================================
-- DATA SEEDING: INSERT SAMPLE DATA INTO BOOKINGS
-- =========================================================================
INSERT INTO Bookings (booking_id, user_id, match_id, seat_number, payment_status, total_cost) VALUES
(501, 1, 101, 'A-12', 'Confirmed', 150.00),
(502, 1, 102, 'B-04', 'Confirmed', 120.00),
(503, 2, 101, 'A-13', 'Confirmed', 150.00),
(504, 2, 101, NULL, NULL, 150.00),
(505, 3, 102, 'C-20', 'Pending', 120.00);




-- query 1
select match_id, fixture, base_ticket_price 
from Matches 
where tournament_category = 'Champions League' AND match_status = 'Available';


-- query 2
select user_id, full_name, email
from Users
where full_name ilike 'Tanvir%' OR full_name ilike '%Haque%';



-- query 3
select booking_id, user_id, match_id, coalesce(payment_status, 'Action Required') as systematic_status
from Bookings
where payment_status is null;



-- query 4
select booking_id, full_name, fixture, total_cost
from Bookings
inner join matches on bookings.match_id = matches.match_id
inner join users on bookings.user_id = users.user_id;



-- query 5
select u.user_id as user_id, full_name, b.booking_id
from Users as u
left join Bookings as b on u.user_id = b.user_id;



-- query 6
select booking_id, match_id, total_cost
from Bookings
where total_cost > (
  select avg(total_cost)
  from Bookings
);


-- query 7
select match_id, fixture, base_ticket_price
from Matches
order by base_ticket_price desc
offset 1
limit 2;