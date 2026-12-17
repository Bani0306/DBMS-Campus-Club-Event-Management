-- Campus Club & Event Management System | Bani | 2510992641 | G10
-- 07: Phase 4 demonstration: runs every program and shows its output (Phase 4, Execution parts).
-- Lines marked 'supposed to fail' show a trigger error on purpose: run those one at a time.
USE campus_club_events;


-- ==================== 4.1 Cursor Program 1: Issue Certificates to Present Students ====================
-- Setup: everything below is undone by the ROLLBACK
START TRANSACTION;
-- Step: Before: present students who have no certificate
SELECT r.Registration_ID, s.Full_Name AS Student, e.Event_Name, r.Attendance_Status
FROM REGISTRATION r
JOIN STUDENT s ON s.Student_ID = r.Student_ID
JOIN EVENT e ON e.Event_ID = r.Event_ID
LEFT JOIN CERTIFICATE c ON c.Registration_ID = r.Registration_ID
WHERE r.Attendance_Status = 'Present'
  AND e.Status = 'Completed'
  AND c.Certificate_ID IS NULL;
-- Expected Output: 2 rows (Priya Singh, Karan Gill)
-- Step: Cursor 1 result rows
CALL sp_p4_cursor_issue_certificates(@issued);
-- Expected Output: 2 rows (Registration 5 and 7), type Participation
-- Step: Cursor 1 OUT value and the certificate total
SELECT @issued AS certificates_issued,
       (SELECT COUNT(*) FROM CERTIFICATE) AS total_certificates_now;
-- Expected Output: certificates_issued = 2, total_certificates_now = 6
-- Cleanup: puts the 4 original certificates back
ROLLBACK;

-- ==================== 4.2 Cursor Program 2: Budget Status of Every Event ====================
-- Step: Cursor 2 result rows
CALL sp_p4_cursor_budget_status(@events);
-- Expected Output: 5 rows. Hackathon 2026 = NEAR LIMIT, Python Workshop and Annual Dance Night = HEALTHY, last two = NOT STARTED
-- Step: Cursor 2 OUT value
SELECT @events AS events_processed;
-- Expected Output: events_processed = 5

-- ==================== 5.1 Stored Procedure 1: Register a Student for an Event ====================
-- Setup:
CALL sp_p4_register_student(3, 5, @reg_id, @result);
-- Step: Successful registration
SELECT @reg_id AS registration_id, @result AS result;
-- Expected Output: registration_id = 10 (or the next free number), result = SUCCESS: registration #10 created.
-- Cleanup: removes the test registration again
DELETE FROM REGISTRATION WHERE Registration_ID = @reg_id;
-- Setup: four calls that should be rejected
CALL sp_p4_register_student(1, 4, @id1, @r_duplicate);
CALL sp_p4_register_student(1, 1, @id2, @r_closed);
CALL sp_p4_register_student(999, 5, @id3, @r_no_student);
CALL sp_p4_register_student(3, 99, @id4, @r_no_event);
-- Step: Validation messages
SELECT 'already registered' AS test_case, @r_duplicate AS result
UNION ALL SELECT 'event completed', @r_closed
UNION ALL SELECT 'student not found', @r_no_student
UNION ALL SELECT 'event not found', @r_no_event;
-- Expected Output: 4 rows, each one starts with VALIDATION ERROR
-- Setup: make Central Ground hold only 2 people. Event 4 already has 2 registrations, so it is now full.
UPDATE VENUE SET Capacity = 2 WHERE Venue_ID = 3;
CALL sp_p4_register_student(3, 4, @id5, @r_full);
-- Step: Exception handler: trigger error caught by the procedure
SELECT @id5 AS registration_id, @r_full AS result;
-- Expected Output: registration_id = NULL, result = ERROR: Registration blocked: venue capacity reached.
-- Cleanup: put the venue capacity back
UPDATE VENUE SET Capacity = 2000 WHERE Venue_ID = 3;

-- ==================== 5.2 Stored Procedure 2: Record an Expense for an Event ====================
-- Setup:
CALL sp_p4_record_expense(2, 'Printing', 2000, 'Banners for the workshop', @exp_no, @exp_result);
-- Step: Successful expense
SELECT @exp_no AS expense_no, @exp_result AS result;
-- Expected Output: expense_no = 2, result = SUCCESS: expense #2 recorded, remaining budget is 4500.00.
-- Step: The new row in the EXPENSE table
SELECT * FROM EXPENSE WHERE Budget_ID = 2 ORDER BY Expense_No;
-- Expected Output: 2 rows for Budget_ID 2 (Expense_No 1 and the new Expense_No 2)
-- Cleanup: removes the test expense again
DELETE FROM EXPENSE WHERE Budget_ID = 2 AND Expense_No = 2;
-- Setup: five calls that should be rejected
CALL sp_p4_record_expense(1, 'Food', 9000, 'Too big', @n1, @e_over);
CALL sp_p4_record_expense(5, 'Food', 100, 'Budget pending', @n2, @e_pending);
CALL sp_p4_record_expense(2, 'Travel', 100, 'Wrong category', @n3, @e_category);
CALL sp_p4_record_expense(2, 'Food', 0, 'Zero amount', @n4, @e_zero);
CALL sp_p4_record_expense(77, 'Food', 100, 'No such event', @n5, @e_nobudget);
-- Step: Validation messages
SELECT 'amount above remaining budget' AS test_case, @e_over AS result
UNION ALL SELECT 'budget still pending', @e_pending
UNION ALL SELECT 'wrong category', @e_category
UNION ALL SELECT 'zero amount', @e_zero
UNION ALL SELECT 'event without budget', @e_nobudget;
-- Expected Output: 5 rows, each one starts with VALIDATION ERROR

-- ==================== 6.1 Function 1: Remaining Budget of an Event ====================
-- Step: Remaining budget of every event (+ a missing event)
SELECT Event_ID, Event_Name, fn_p4_budget_remaining(Event_ID) AS remaining_budget
FROM EVENT
UNION ALL
SELECT 999, '(event 999 does not exist)', fn_p4_budget_remaining(999)
ORDER BY Event_ID;
-- Expected Output: 6 rows: 7500.00, 6500.00, 13000.00, 15000.00, 6000.00, and NULL for event 999

-- ==================== 6.2 Function 2: Attendance Rate of an Event ====================
-- Step: Attendance rate of every event (+ a missing event)
SELECT Event_ID, Event_Name, fn_p4_attendance_rate(Event_ID) AS attendance_rate_percent
FROM EVENT
UNION ALL
SELECT 999, '(event 999 does not exist)', fn_p4_attendance_rate(999)
ORDER BY Event_ID;
-- Expected Output: 66.67, 100.00, 100.00, NULL, NULL and NULL for event 999

-- ==================== 7.1 Trigger 1: Check Every New Registration ====================
-- Setup: cancel event 5 (everything is undone by ROLLBACK)
START TRANSACTION;
UPDATE EVENT SET Status = 'Cancelled' WHERE Event_ID = 5;
-- Step: This statement is supposed to fail. registering for a cancelled event
INSERT INTO REGISTRATION (Student_ID, Event_ID) VALUES (3, 5);
-- Expected Output: Error Code 1644. Registration blocked: this event has been cancelled.
-- Cleanup:
ROLLBACK;
-- Step: This statement is supposed to fail. feedback for a student who was Absent
INSERT INTO REGISTRATION (Student_ID, Event_ID, Attendance_Status, Feedback_Score)
VALUES (3, 4, 'Absent', 5);
-- Expected Output: Error Code 1644. Feedback is allowed only for students marked Present.
-- Setup: make Central Ground hold only 2 people
START TRANSACTION;
UPDATE VENUE SET Capacity = 2 WHERE Venue_ID = 3;
-- Step: This statement is supposed to fail. venue is full
INSERT INTO REGISTRATION (Student_ID, Event_ID) VALUES (3, 4);
-- Expected Output: Error Code 1644. Registration blocked: venue capacity reached.
-- Cleanup:
ROLLBACK;

-- ==================== 7.2 Trigger 2: Cancel Notification and Reopen Check ====================
-- Setup:
START TRANSACTION;
UPDATE EVENT SET Status = 'Cancelled' WHERE Event_ID = 5;
-- Step: The trigger created a notification by itself
SELECT Notification_ID, Event_ID, Message, Type
FROM NOTIFICATION WHERE Event_ID = 5;
-- Expected Output: 1 row, Type Alert, message "Event cancelled: Poetry Evening scheduled on 02-12-2026 has been cancelled."
-- Cleanup: undoes the cancellation and the notification
ROLLBACK;
-- Step: This statement is supposed to fail. reopening a completed event
UPDATE EVENT SET Status = 'Planned' WHERE Event_ID = 1;
-- Expected Output: Error Code 1644. A completed event cannot be reopened.
