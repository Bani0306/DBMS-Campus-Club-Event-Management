-- Campus Club & Event Management System | Bani | 2510992641 | G10
-- 03: JOIN queries Q1-Q10 showing table relationships (Phase 3, Section 9.2).

USE campus_club_events;

-- ===== JOIN queries =====
-- Q1
SELECT c.Club_ID, c.Club_Name, c.Category, a.Full_Name AS Advisor,
       COUNT(m.Student_ID) AS Active_Members
FROM CLUB c
JOIN FACULTY_ADVISOR a ON a.Advisor_ID = c.Advisor_ID
LEFT JOIN CLUB_MEMBERSHIP m ON m.Club_ID = c.Club_ID AND m.Status = 'Active'
GROUP BY c.Club_ID, c.Club_Name, c.Category, a.Full_Name;

-- Q2
SELECT e.Event_ID, e.Event_Name, c.Club_Name, v.Venue_Name,
       e.Event_Date, b.Approved_Amount, b.Status AS Budget_Status
FROM EVENT e
JOIN CLUB c ON c.Club_ID = e.Club_ID
JOIN VENUE v ON v.Venue_ID = e.Venue_ID
JOIN BUDGET b ON b.Event_ID = e.Event_ID
ORDER BY e.Event_ID;

-- Q3
SELECT r.Registration_ID, s.Full_Name AS Student, e.Event_Name,
       r.Attendance_Status, r.Feedback_Score
FROM REGISTRATION r
JOIN STUDENT s ON s.Student_ID = r.Student_ID
JOIN EVENT e ON e.Event_ID = r.Event_ID
ORDER BY r.Registration_ID;

-- Q4
SELECT ce.Certificate_ID, s.Full_Name AS Student, e.Event_Name,
       ce.Certificate_Type, ce.Issue_Date
FROM CERTIFICATE ce
JOIN REGISTRATION r ON r.Registration_ID = ce.Registration_ID
JOIN STUDENT s ON s.Student_ID = r.Student_ID
JOIN EVENT e ON e.Event_ID = r.Event_ID
ORDER BY ce.Certificate_ID;

-- Q5
SELECT e.Event_Name, b.Approved_Amount,
       COALESCE(SUM(x.Amount), 0) AS Spent,
       b.Approved_Amount - COALESCE(SUM(x.Amount), 0) AS Remaining_Amount
FROM BUDGET b
JOIN EVENT e ON e.Event_ID = b.Event_ID
LEFT JOIN EXPENSE x ON x.Budget_ID = b.Budget_ID
GROUP BY b.Budget_ID, e.Event_Name, b.Approved_Amount
ORDER BY b.Budget_ID;

-- Q6
SELECT e.Event_Name, sp.Sponsor_Name, ss.Sponsorship_Type,
       ss.Contribution_Amount
FROM SPONSORSHIP ss
JOIN EVENT e ON e.Event_ID = ss.Event_ID
JOIN SPONSOR sp ON sp.Sponsor_ID = ss.Sponsor_ID
ORDER BY e.Event_ID, sp.Sponsor_ID;

-- Q7
SELECT c.Club_Name, s.Full_Name AS Student, m.Role, m.Status
FROM CLUB_MEMBERSHIP m
JOIN CLUB c ON c.Club_ID = m.Club_ID
JOIN STUDENT s ON s.Student_ID = m.Student_ID
ORDER BY c.Club_ID, m.Role, s.Student_ID;

-- Q8
SELECT e.Event_Name, COUNT(r.Registration_ID) AS Registered,
       COALESCE(SUM(r.Attendance_Status = 'Present'), 0) AS Present,
       COALESCE(SUM(r.Attendance_Status = 'Absent'), 0) AS Absent,
       ROUND(AVG(r.Feedback_Score), 1) AS Avg_Feedback
FROM EVENT e
LEFT JOIN REGISTRATION r ON r.Event_ID = e.Event_ID
GROUP BY e.Event_ID, e.Event_Name
ORDER BY e.Event_ID;

-- Q9
SELECT e.Event_Name,
       GROUP_CONCAT(t.Tag ORDER BY t.Tag SEPARATOR ', ') AS Tags
FROM EVENT e
LEFT JOIN EVENT_TAG t ON t.Event_ID = e.Event_ID
GROUP BY e.Event_ID, e.Event_Name
ORDER BY e.Event_ID;

-- Q10
SELECT e.Event_Name, n.Type, n.Date_Sent, n.Message
FROM NOTIFICATION n
JOIN EVENT e ON e.Event_ID = n.Event_ID
ORDER BY e.Event_ID, n.Date_Sent;

