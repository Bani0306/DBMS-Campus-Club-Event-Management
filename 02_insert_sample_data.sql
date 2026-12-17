-- Campus Club & Event Management System | Bani | 2510992641 | G10
-- 02: Insert sample data (Phase 3, Section 8). Run after 01.

USE campus_club_events;

-- ===== Sample data =====
INSERT INTO FACULTY_ADVISOR (Full_Name, Department, Email, Office_Phone) VALUES
('Dr. Harpreet Kaur', 'Computer Science', 'harpreet.kaur@campus.edu', '0172-4001001'),
('Prof. Rajesh Verma', 'Fine Arts', 'rajesh.verma@campus.edu', '0172-4001002'),
('Dr. Neha Sharma', 'Physical Education', 'neha.sharma@campus.edu', NULL);

INSERT INTO CLUB (Club_Name, Category, Founded_Date, Description, Status, Advisor_ID) VALUES
('Coding Club', 'Technical', '2018-08-20', 'Weekly coding sessions and hackathons', 'Active', 1),
('Rangmanch', 'Cultural', '2016-09-05', 'Dance, drama and music society', 'Active', 2),
('Sports Club', 'Sports', '2015-07-15', 'Inter-department tournaments', 'Active', 3);

INSERT INTO STUDENT (Full_Name, Email, Phone, Department, Year) VALUES
('Aarav Sharma', 'aarav.sharma@campus.edu', '9876500001', 'Computer Science', 2),
('Simran Kaur', 'simran.kaur@campus.edu', '9876500002', 'Computer Science', 3),
('Rohan Mehta', 'rohan.mehta@campus.edu', '9876500003', 'Electronics', 1),
('Priya Singh', 'priya.singh@campus.edu', '9876500004', 'Mechanical', 2),
('Karan Gill', 'karan.gill@campus.edu', NULL, 'Fine Arts', 3),
('Neha Gupta', 'neha.gupta@campus.edu', '9876500006', 'Commerce', 1);

INSERT INTO VENUE (Venue_Name, Location, Capacity, Type) VALUES
('Main Auditorium', 'Block A', 500, 'Auditorium'),
('Computer Lab 3', 'Block C, 2nd Floor', 60, 'Lab'),
('Central Ground', 'Sports Complex', 2000, 'Ground'),
('Seminar Hall 1', 'Block B', 120, 'Classroom');

INSERT INTO EVENT (Club_ID, Venue_ID, Event_Name, Event_Date, Start_Time, End_Time, Description, Registration_Deadline, Status) VALUES
(1, 1, 'Hackathon 2026', '2026-10-10', '09:00', '17:00', 'One-day coding hackathon', '2026-10-05 17:00:00', 'Completed'),
(1, 2, 'Python Workshop', '2026-10-20', '10:00', '13:00', 'Beginner workshop on Python', '2026-10-17 18:00:00', 'Completed'),
(2, 1, 'Annual Dance Night', '2026-11-05', '18:00', '21:00', 'Dance performances by student groups', '2026-11-01 12:00:00', 'Completed'),
(3, 3, 'Inter-Department Football Cup', '2026-11-25', '14:00', '17:00', 'Knockout football tournament', '2026-11-20 17:00:00', 'Planned'),
(2, 1, 'Poetry Evening', '2026-12-02', '17:00', '19:30', 'Open mic poetry session', '2026-11-28 12:00:00', 'Planned');

INSERT INTO EVENT_TAG (Event_ID, Tag) VALUES
(1, 'Technical'), (1, 'Competition'), (2, 'Technical'), (2, 'Beginner-Friendly'),
(3, 'Cultural'), (4, 'Sports'), (5, 'Cultural'), (5, 'Literary');

INSERT INTO BUDGET (Event_ID, Approved_Amount, Approval_Date, Status) VALUES
(1, 25000.00, '2026-10-01', 'Approved'),
(2, 8000.00, '2026-10-12', 'Approved'),
(3, 30000.00, '2026-10-25', 'Approved'),
(4, 15000.00, '2026-11-10', 'Approved'),
(5, 6000.00, NULL, 'Pending');

INSERT INTO EXPENSE (Budget_ID, Expense_No, Amount, Expense_Category, Expense_Date, Description) VALUES
(1, 1, 6000.00, 'Food', '2026-10-09', 'Lunch packets'),
(1, 2, 3500.00, 'Printing', '2026-10-08', 'Posters and certificates'),
(1, 3, 8000.00, 'Logistics', '2026-10-09', 'Sound system and projector'),
(2, 1, 1500.00, 'Food', '2026-10-19', 'Snacks'),
(3, 1, 12000.00, 'Decoration', '2026-11-03', 'Stage decoration'),
(3, 2, 5000.00, 'Logistics', '2026-11-04', 'Lighting');

INSERT INTO SPONSOR (Sponsor_Name, Contact_Person, Email, Phone, Type) VALUES
('TechNova Pvt Ltd', 'Anil Kumar', 'anil@technova.example', '9812300001', 'Organization'),
('Campus Cafe', 'Meera Joshi', NULL, '9812300002', 'Organization'),
('Sandeep Bedi', NULL, 'sandeep.bedi@example.com', NULL, 'Individual');

INSERT INTO SPONSORSHIP (Event_ID, Sponsor_ID, Contribution_Amount, Sponsorship_Type, Agreement_Date) VALUES
(1, 1, 20000.00, 'Cash', '2026-09-28'),
(1, 2, 5000.00, 'Kind', '2026-09-30'),
(2, 1, 6000.00, 'Cash', '2026-10-10'),
(3, 2, 8000.00, 'Cash', '2026-10-28'),
(4, 3, 10000.00, 'Cash', '2026-11-05');

INSERT INTO CLUB_MEMBERSHIP (Student_ID, Club_ID, Role, Join_Date, Status) VALUES
(1, 1, 'Coordinator', '2025-08-01', 'Active'),
(2, 1, 'Member', '2025-08-05', 'Active'),
(3, 1, 'Member', '2025-09-10', 'Inactive'),
(4, 1, 'Member', '2025-09-12', 'Active'),
(5, 2, 'Coordinator', '2025-07-20', 'Active'),
(2, 2, 'Member', '2025-08-18', 'Active'),
(6, 2, 'Member', '2026-01-15', 'Active'),
(6, 3, 'Coordinator', '2025-08-02', 'Active'),
(1, 3, 'Member', '2025-08-25', 'Active'),
(4, 3, 'Member', '2025-09-01', 'Active');

INSERT INTO REGISTRATION (Student_ID, Event_ID, Registration_Date, Attendance_Status, Feedback_Score) VALUES
(1, 1, '2026-10-02 10:15:00', 'Present', 5),
(2, 1, '2026-10-03 11:00:00', 'Present', 4),
(3, 1, '2026-10-04 09:30:00', 'Absent', NULL),
(1, 2, '2026-10-15 12:00:00', 'Present', 4),
(4, 2, '2026-10-16 14:20:00', 'Present', 5),
(2, 3, '2026-10-30 16:45:00', 'Present', 5),
(5, 3, '2026-10-31 09:10:00', 'Present', 3),
(1, 4, '2026-11-08 10:00:00', NULL, NULL),
(6, 4, '2026-11-09 15:30:00', NULL, NULL);

INSERT INTO CERTIFICATE (Registration_ID, Issue_Date, Certificate_Type) VALUES
(1, '2026-10-12', 'Winner'),
(2, '2026-10-12', 'Participation'),
(4, '2026-10-22', 'Participation'),
(6, '2026-11-07', 'Participation');

INSERT INTO NOTIFICATION (Event_ID, Message, Date_Sent, Type) VALUES
(1, 'Hackathon rules and team size announced', '2026-10-02 10:00:00', 'Announcement'),
(1, 'Registration closes on 5 October at 5 PM', '2026-10-04 09:00:00', 'Reminder'),
(2, 'Please bring your own laptop', '2026-10-16 09:00:00', 'Reminder'),
(3, 'Seating plan changed for the stage side', '2026-11-04 08:00:00', 'Alert'),
(4, 'Registrations are open for the football cup', '2026-11-01 09:00:00', 'Announcement'),
(4, 'Registration closes on 20 November', '2026-11-19 09:00:00', 'Reminder');

-- ===== Checking the tables =====
SHOW TABLES;
DESCRIBE EVENT;
DESCRIBE REGISTRATION;
SELECT 'FACULTY_ADVISOR' AS table_name, COUNT(*) AS row_count FROM FACULTY_ADVISOR
UNION ALL SELECT 'CLUB', COUNT(*) FROM CLUB
UNION ALL SELECT 'STUDENT', COUNT(*) FROM STUDENT
UNION ALL SELECT 'VENUE', COUNT(*) FROM VENUE
UNION ALL SELECT 'EVENT', COUNT(*) FROM EVENT
UNION ALL SELECT 'EVENT_TAG', COUNT(*) FROM EVENT_TAG
UNION ALL SELECT 'BUDGET', COUNT(*) FROM BUDGET
UNION ALL SELECT 'EXPENSE', COUNT(*) FROM EXPENSE
UNION ALL SELECT 'SPONSOR', COUNT(*) FROM SPONSOR
UNION ALL SELECT 'SPONSORSHIP', COUNT(*) FROM SPONSORSHIP
UNION ALL SELECT 'CLUB_MEMBERSHIP', COUNT(*) FROM CLUB_MEMBERSHIP
UNION ALL SELECT 'REGISTRATION', COUNT(*) FROM REGISTRATION
UNION ALL SELECT 'CERTIFICATE', COUNT(*) FROM CERTIFICATE
UNION ALL SELECT 'NOTIFICATION', COUNT(*) FROM NOTIFICATION;

