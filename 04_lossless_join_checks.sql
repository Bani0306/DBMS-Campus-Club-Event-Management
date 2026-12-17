-- Campus Club & Event Management System | Bani | 2510992641 | G10
-- 04: Lossless-join checks L1-L3 (Phase 3, Section 9.4).

USE campus_club_events;

-- ===== Lossless join checks =====
-- L1
SELECT (SELECT COUNT(*) FROM REGISTRATION) AS registrations,
       COUNT(*) AS rows_after_rejoin
FROM REGISTRATION r
JOIN STUDENT s ON s.Student_ID = r.Student_ID
JOIN EVENT e ON e.Event_ID = r.Event_ID
JOIN CLUB c ON c.Club_ID = e.Club_ID
JOIN FACULTY_ADVISOR a ON a.Advisor_ID = c.Advisor_ID
JOIN VENUE v ON v.Venue_ID = e.Venue_ID
JOIN BUDGET b ON b.Event_ID = e.Event_ID
LEFT JOIN CERTIFICATE ce ON ce.Registration_ID = r.Registration_ID;

-- L1b
SELECT r.Registration_ID, s.Full_Name AS Student, e.Event_Name, c.Club_Name,
       a.Full_Name AS Advisor, v.Venue_Name, b.Approved_Amount, ce.Certificate_ID
FROM REGISTRATION r
JOIN STUDENT s ON s.Student_ID = r.Student_ID
JOIN EVENT e ON e.Event_ID = r.Event_ID
JOIN CLUB c ON c.Club_ID = e.Club_ID
JOIN FACULTY_ADVISOR a ON a.Advisor_ID = c.Advisor_ID
JOIN VENUE v ON v.Venue_ID = e.Venue_ID
JOIN BUDGET b ON b.Event_ID = e.Event_ID
LEFT JOIN CERTIFICATE ce ON ce.Registration_ID = r.Registration_ID
ORDER BY r.Registration_ID;

-- L2
SELECT (SELECT COUNT(*) FROM EXPENSE) AS expense_rows,
       COUNT(*) AS rows_after_rejoin
FROM EXPENSE x
JOIN BUDGET b ON b.Budget_ID = x.Budget_ID
JOIN EVENT e ON e.Event_ID = b.Event_ID;

-- L3
SELECT (SELECT COUNT(*) FROM SPONSORSHIP) AS sponsorship_rows,
       COUNT(*) AS rows_after_rejoin
FROM SPONSORSHIP ss
JOIN SPONSOR sp ON sp.Sponsor_ID = ss.Sponsor_ID
JOIN EVENT e ON e.Event_ID = ss.Event_ID;

