-- Campus Club & Event Management System | Bani | 2510992641 | G10
-- 05: Constraint tests T1-T13 (Phase 3, Section 9.3). T1-T12 are SUPPOSED to give an error.

-- In Workbench run them ONE AT A TIME: click inside a statement and press Ctrl+Enter.
USE campus_club_events;

-- T1
INSERT INTO STUDENT (Student_ID, Full_Name, Email, Department, Year) VALUES (1, 'Test One', 'test1@campus.edu', 'CSE', 1);

-- T2
INSERT INTO EVENT (Club_ID, Venue_ID, Event_Name, Event_Date, Start_Time, End_Time, Registration_Deadline) VALUES (99, 1, 'Ghost Event', '2026-12-10', '10:00', '11:00', '2026-12-05 10:00:00');

-- T3
DELETE FROM VENUE WHERE Venue_ID = 1;

-- T4
INSERT INTO VENUE (Venue_Name, Location, Capacity, Type) VALUES ('Tiny Room', 'Block D', 0, 'Classroom');

-- T5
INSERT INTO EVENT (Club_ID, Venue_ID, Event_Name, Event_Date, Start_Time, End_Time, Registration_Deadline) VALUES (1, 4, 'Bad Timing', '2026-12-12', '15:00', '14:00', '2026-12-08 10:00:00');

-- T6
INSERT INTO REGISTRATION (Student_ID, Event_ID) VALUES (1, 1);

-- T7
UPDATE REGISTRATION SET Feedback_Score = 9 WHERE Registration_ID = 2;

-- T8
INSERT INTO SPONSORSHIP VALUES (1, 1, 5000.00, 'Cash', '2026-10-01');

-- T9
INSERT INTO CERTIFICATE (Registration_ID, Issue_Date) VALUES (1, '2026-10-13');

-- T10
INSERT INTO BUDGET (Event_ID, Approved_Amount) VALUES (1, 5000.00);

-- T11
INSERT INTO STUDENT (Full_Name, Email, Department, Year) VALUES ('Another Aarav', 'aarav.sharma@campus.edu', 'CSE', 1);

-- T12
INSERT INTO CLUB (Club_Name, Category, Founded_Date, Advisor_ID) VALUES ('Coding Club', 'Technical', '2024-01-01', 1);

-- T13
START TRANSACTION;
SELECT COUNT(*) AS expenses_before FROM EXPENSE WHERE Budget_ID = 3;
DELETE FROM BUDGET WHERE Budget_ID = 3;
SELECT COUNT(*) AS expenses_after_delete FROM EXPENSE WHERE Budget_ID = 3;
ROLLBACK;
SELECT COUNT(*) AS expenses_after_rollback FROM EXPENSE WHERE Budget_ID = 3;
