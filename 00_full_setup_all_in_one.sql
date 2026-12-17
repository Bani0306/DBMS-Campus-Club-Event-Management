-- Campus Club & Event Management System: full setup (Phase 3 tables + data, Phase 4 programs)
-- Run the whole file once in MySQL Workbench (lightning icon). Safe to re-run: it rebuilds the database.
DROP DATABASE IF EXISTS campus_club_events;
CREATE DATABASE IF NOT EXISTS campus_club_events;
USE campus_club_events;

CREATE TABLE FACULTY_ADVISOR (
    Advisor_ID INT AUTO_INCREMENT PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Department VARCHAR(100) NOT NULL,
    Email VARCHAR(150) NOT NULL,
    Office_Phone VARCHAR(20)
);

CREATE TABLE CLUB (
    Club_ID INT AUTO_INCREMENT PRIMARY KEY,
    Club_Name VARCHAR(100) NOT NULL UNIQUE,
    Category ENUM('Technical','Cultural','Sports','Literary') NOT NULL,
    Founded_Date DATE NOT NULL,
    Description VARCHAR(500),
    Status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
    Advisor_ID INT NOT NULL,
    CONSTRAINT fk_club_advisor FOREIGN KEY (Advisor_ID)
        REFERENCES FACULTY_ADVISOR(Advisor_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE STUDENT (
    Student_ID INT AUTO_INCREMENT PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Email VARCHAR(150) NOT NULL UNIQUE,
    Phone VARCHAR(15),
    Department VARCHAR(100) NOT NULL,
    Year TINYINT UNSIGNED NOT NULL,
    CONSTRAINT chk_student_year CHECK (Year BETWEEN 1 AND 6)
);

CREATE TABLE VENUE (
    Venue_ID INT AUTO_INCREMENT PRIMARY KEY,
    Venue_Name VARCHAR(100) NOT NULL,
    Location VARCHAR(150) NOT NULL,
    Capacity INT NOT NULL,
    Type ENUM('Auditorium','Classroom','Ground','Lab') NOT NULL,
    CONSTRAINT chk_venue_capacity CHECK (Capacity > 0)
);

CREATE TABLE EVENT (
    Event_ID INT AUTO_INCREMENT PRIMARY KEY,
    Club_ID INT NOT NULL,
    Venue_ID INT NOT NULL,
    Event_Name VARCHAR(150) NOT NULL,
    Event_Date DATE NOT NULL,
    Start_Time TIME NOT NULL,
    End_Time TIME NOT NULL,
    Description VARCHAR(500),
    Registration_Deadline DATETIME NOT NULL,
    Status ENUM('Planned','Ongoing','Completed','Cancelled')
        NOT NULL DEFAULT 'Planned',
    CONSTRAINT chk_event_deadline CHECK (Registration_Deadline < Event_Date),
    CONSTRAINT chk_event_time CHECK (End_Time > Start_Time),
    CONSTRAINT uq_venue_slot UNIQUE (Venue_ID, Event_Date, Start_Time),
    CONSTRAINT fk_event_club FOREIGN KEY (Club_ID)
        REFERENCES CLUB(Club_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_event_venue FOREIGN KEY (Venue_ID)
        REFERENCES VENUE(Venue_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE EVENT_TAG (
    Event_ID INT NOT NULL,
    Tag VARCHAR(50) NOT NULL,
    PRIMARY KEY (Event_ID, Tag),
    CONSTRAINT fk_tag_event FOREIGN KEY (Event_ID)
        REFERENCES EVENT(Event_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE BUDGET (
    Budget_ID INT AUTO_INCREMENT PRIMARY KEY,
    Event_ID INT NOT NULL UNIQUE,
    Approved_Amount DECIMAL(10,2) NOT NULL,
    Approval_Date DATE,
    Status ENUM('Pending','Approved','Rejected') NOT NULL DEFAULT 'Pending',
    CONSTRAINT chk_budget_amount CHECK (Approved_Amount > 0),
    CONSTRAINT chk_budget_approval
        CHECK (Status <> 'Approved' OR Approval_Date IS NOT NULL),
    CONSTRAINT fk_budget_event FOREIGN KEY (Event_ID)
        REFERENCES EVENT(Event_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE EXPENSE (
    Budget_ID INT NOT NULL,
    Expense_No INT NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    Expense_Category ENUM('Food','Decoration','Printing','Logistics','Other')
        NOT NULL,
    Expense_Date DATE NOT NULL,
    Description VARCHAR(255),
    PRIMARY KEY (Budget_ID, Expense_No),
    CONSTRAINT chk_expense_amount CHECK (Amount > 0),
    CONSTRAINT chk_expense_no CHECK (Expense_No > 0),
    CONSTRAINT fk_expense_budget FOREIGN KEY (Budget_ID)
        REFERENCES BUDGET(Budget_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE SPONSOR (
    Sponsor_ID INT AUTO_INCREMENT PRIMARY KEY,
    Sponsor_Name VARCHAR(150) NOT NULL,
    Contact_Person VARCHAR(100),
    Email VARCHAR(150),
    Phone VARCHAR(20),
    Type ENUM('Individual','Organization') NOT NULL,
    CONSTRAINT chk_sponsor_contact CHECK (Email IS NOT NULL OR Phone IS NOT NULL)
);

CREATE TABLE SPONSORSHIP (
    Event_ID INT NOT NULL,
    Sponsor_ID INT NOT NULL,
    Contribution_Amount DECIMAL(10,2) NOT NULL,
    Sponsorship_Type ENUM('Cash','Kind') NOT NULL,
    Agreement_Date DATE NOT NULL,
    PRIMARY KEY (Event_ID, Sponsor_ID),
    CONSTRAINT chk_sponsorship_amount CHECK (Contribution_Amount > 0),
    CONSTRAINT fk_sponsorship_event FOREIGN KEY (Event_ID)
        REFERENCES EVENT(Event_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_sponsorship_sponsor FOREIGN KEY (Sponsor_ID)
        REFERENCES SPONSOR(Sponsor_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE CLUB_MEMBERSHIP (
    Student_ID INT NOT NULL,
    Club_ID INT NOT NULL,
    Role ENUM('Coordinator','Member') NOT NULL DEFAULT 'Member',
    Join_Date DATE NOT NULL,
    Status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
    PRIMARY KEY (Student_ID, Club_ID),
    CONSTRAINT fk_membership_student FOREIGN KEY (Student_ID)
        REFERENCES STUDENT(Student_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_membership_club FOREIGN KEY (Club_ID)
        REFERENCES CLUB(Club_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE REGISTRATION (
    Registration_ID INT AUTO_INCREMENT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Event_ID INT NOT NULL,
    Registration_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Attendance_Status ENUM('Present','Absent'),
    Feedback_Score TINYINT,
    CONSTRAINT uq_student_event UNIQUE (Student_ID, Event_ID),
    CONSTRAINT chk_feedback_score CHECK (Feedback_Score BETWEEN 1 AND 5),
    CONSTRAINT fk_registration_student FOREIGN KEY (Student_ID)
        REFERENCES STUDENT(Student_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_registration_event FOREIGN KEY (Event_ID)
        REFERENCES EVENT(Event_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE CERTIFICATE (
    Certificate_ID INT AUTO_INCREMENT PRIMARY KEY,
    Registration_ID INT NOT NULL UNIQUE,
    Issue_Date DATE NOT NULL,
    Certificate_Type ENUM('Participation','Winner','Volunteer')
        NOT NULL DEFAULT 'Participation',
    CONSTRAINT fk_certificate_registration FOREIGN KEY (Registration_ID)
        REFERENCES REGISTRATION(Registration_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE NOTIFICATION (
    Notification_ID INT AUTO_INCREMENT PRIMARY KEY,
    Event_ID INT NOT NULL,
    Message VARCHAR(500) NOT NULL,
    Date_Sent DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Type ENUM('Reminder','Announcement','Alert') NOT NULL,
    CONSTRAINT fk_notification_event FOREIGN KEY (Event_ID)
        REFERENCES EVENT(Event_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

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


-- ===== Phase 4: cursors, procedures, functions, triggers =====
DROP PROCEDURE IF EXISTS sp_p4_cursor_issue_certificates;
DELIMITER $$
CREATE PROCEDURE sp_p4_cursor_issue_certificates(OUT p_issued INT)
BEGIN
    DECLARE v_done   TINYINT DEFAULT 0;
    DECLARE v_reg_id INT;
    DECLARE v_student VARCHAR(100);
    DECLARE v_event   VARCHAR(150);
 
    DECLARE c_eligible CURSOR FOR
        SELECT r.Registration_ID, s.Full_Name, e.Event_Name
        FROM REGISTRATION r
        JOIN STUDENT s ON s.Student_ID = r.Student_ID
        JOIN EVENT   e ON e.Event_ID   = r.Event_ID
        LEFT JOIN CERTIFICATE c ON c.Registration_ID = r.Registration_ID
        WHERE r.Attendance_Status = 'Present'
          AND e.Status = 'Completed'
          AND c.Certificate_ID IS NULL
        ORDER BY r.Registration_ID;
 
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_p4_certificates;
        SET p_issued = -1;
        RESIGNAL;
    END;
 
    SET p_issued = 0;
    DROP TEMPORARY TABLE IF EXISTS tmp_p4_certificates;
    CREATE TEMPORARY TABLE tmp_p4_certificates (
        Registration_ID INT,
        Student         VARCHAR(100),
        Event_Name      VARCHAR(150),
        Certificate_Type VARCHAR(20)
    );
 
    OPEN c_eligible;
    read_loop: LOOP
        FETCH c_eligible INTO v_reg_id, v_student, v_event;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;
 
        INSERT INTO CERTIFICATE (Registration_ID, Issue_Date, Certificate_Type)
        VALUES (v_reg_id, CURRENT_DATE, 'Participation');
 
        INSERT INTO tmp_p4_certificates
        VALUES (v_reg_id, v_student, v_event, 'Participation');
 
        SET p_issued = p_issued + 1;
    END LOOP;
    CLOSE c_eligible;
 
    SELECT Registration_ID, Student, Event_Name, Certificate_Type
    FROM tmp_p4_certificates
    ORDER BY Registration_ID;
 
    DROP TEMPORARY TABLE IF EXISTS tmp_p4_certificates;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_p4_cursor_budget_status;
DELIMITER $$
CREATE PROCEDURE sp_p4_cursor_budget_status(OUT p_events_processed INT)
BEGIN
    DECLARE v_done     TINYINT DEFAULT 0;
    DECLARE v_event_id INT;
    DECLARE v_event    VARCHAR(150);
    DECLARE v_approved DECIMAL(10,2);
    DECLARE v_spent    DECIMAL(10,2);
    DECLARE v_percent  DECIMAL(6,2);
    DECLARE v_label    VARCHAR(20);
 
    DECLARE c_budget CURSOR FOR
        SELECT e.Event_ID, e.Event_Name, b.Approved_Amount,
               COALESCE(SUM(x.Amount), 0)
        FROM EVENT e
        JOIN BUDGET b ON b.Event_ID = e.Event_ID
        LEFT JOIN EXPENSE x ON x.Budget_ID = b.Budget_ID
        GROUP BY e.Event_ID, e.Event_Name, b.Approved_Amount
        ORDER BY e.Event_ID;
 
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_p4_budget_status;
        SET p_events_processed = -1;
        RESIGNAL;
    END;
 
    SET p_events_processed = 0;
    DROP TEMPORARY TABLE IF EXISTS tmp_p4_budget_status;
    CREATE TEMPORARY TABLE tmp_p4_budget_status (
        Event_ID        INT,
        Event_Name      VARCHAR(150),
        Approved_Amount DECIMAL(10,2),
        Spent_Amount    DECIMAL(10,2),
        Used_Percent    DECIMAL(6,2),
        Budget_Label    VARCHAR(20)
    );
 
    OPEN c_budget;
    read_loop: LOOP
        FETCH c_budget INTO v_event_id, v_event, v_approved, v_spent;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;
 
        SET v_percent = ROUND(v_spent * 100 / v_approved, 2);
        IF v_spent = 0 THEN
            SET v_label = 'NOT STARTED';
        ELSEIF v_percent > 100 THEN
            SET v_label = 'OVER BUDGET';
        ELSEIF v_percent >= 70 THEN
            SET v_label = 'NEAR LIMIT';
        ELSE
            SET v_label = 'HEALTHY';
        END IF;
 
        INSERT INTO tmp_p4_budget_status
        VALUES (v_event_id, v_event, v_approved, v_spent, v_percent, v_label);
 
        SET p_events_processed = p_events_processed + 1;
    END LOOP;
    CLOSE c_budget;
 
    SELECT Event_ID, Event_Name, Approved_Amount, Spent_Amount,
           Used_Percent, Budget_Label
    FROM tmp_p4_budget_status
    ORDER BY Event_ID;
 
    DROP TEMPORARY TABLE IF EXISTS tmp_p4_budget_status;
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_p4_register_student;
DELIMITER $$
CREATE PROCEDURE sp_p4_register_student(
    IN  p_student_id      INT,
    IN  p_event_id        INT,
    OUT p_registration_id INT,
    OUT p_result          VARCHAR(255)
)
proc: BEGIN
    DECLARE v_count  INT DEFAULT 0;
    DECLARE v_status VARCHAR(20);
    DECLARE v_msg    TEXT;
    DECLARE e_duplicate CONDITION FOR 1062;
 
    DECLARE EXIT HANDLER FOR e_duplicate
    BEGIN
        ROLLBACK;
        SET p_registration_id = NULL;
        SET p_result = 'ERROR: student is already registered for this event.';
    END;
 
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
        ROLLBACK;
        SET p_registration_id = NULL;
        SET p_result = CONCAT('ERROR: ', v_msg);
    END;
 
    SET p_registration_id = NULL;
    SET p_result = NULL;
 
    SELECT COUNT(*) INTO v_count FROM STUDENT WHERE Student_ID = p_student_id;
    IF v_count = 0 THEN
        SET p_result = 'VALIDATION ERROR: student does not exist.';
        LEAVE proc;
    END IF;
 
    SELECT COUNT(*), MAX(Status) INTO v_count, v_status
    FROM EVENT WHERE Event_ID = p_event_id;
    IF v_count = 0 THEN
        SET p_result = 'VALIDATION ERROR: event does not exist.';
        LEAVE proc;
    END IF;
    IF v_status IN ('Completed', 'Cancelled') THEN
        SET p_result = CONCAT('VALIDATION ERROR: registration is closed, event is ',
                              LOWER(v_status), '.');
        LEAVE proc;
    END IF;
 
    SELECT COUNT(*) INTO v_count FROM REGISTRATION
    WHERE Student_ID = p_student_id AND Event_ID = p_event_id;
    IF v_count > 0 THEN
        SET p_result = 'VALIDATION ERROR: student is already registered.';
        LEAVE proc;
    END IF;
 
    START TRANSACTION;
    INSERT INTO REGISTRATION (Student_ID, Event_ID)
    VALUES (p_student_id, p_event_id);
    SET p_registration_id = LAST_INSERT_ID();
    COMMIT;
 
    SET p_result = CONCAT('SUCCESS: registration #', p_registration_id, ' created.');
END$$
DELIMITER ;

DROP PROCEDURE IF EXISTS sp_p4_record_expense;
DELIMITER $$
CREATE PROCEDURE sp_p4_record_expense(
    IN  p_event_id    INT,
    IN  p_category    VARCHAR(20),
    IN  p_amount      DECIMAL(10,2),
    IN  p_description VARCHAR(255),
    OUT p_expense_no  INT,
    OUT p_result      VARCHAR(255)
)
proc: BEGIN
    DECLARE v_found     INT DEFAULT 0;
    DECLARE v_budget_id INT;
    DECLARE v_status    VARCHAR(20);
    DECLARE v_remaining DECIMAL(10,2);
    DECLARE v_msg       TEXT;
 
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
        ROLLBACK;
        SET p_expense_no = NULL;
        SET p_result = CONCAT('ERROR: ', v_msg);
    END;
 
    SET p_expense_no = NULL;
    SET p_result = NULL;
 
    IF p_amount IS NULL OR p_amount <= 0 THEN
        SET p_result = 'VALIDATION ERROR: amount must be greater than zero.';
        LEAVE proc;
    END IF;
 
    IF p_category NOT IN ('Food', 'Decoration', 'Printing', 'Logistics', 'Other') THEN
        SET p_result = CONCAT('VALIDATION ERROR: category must be Food, ',
                              'Decoration, Printing, Logistics or Other.');
        LEAVE proc;
    END IF;
 
    START TRANSACTION;
 
    SELECT COUNT(*), MAX(Budget_ID), MAX(Status)
    INTO v_found, v_budget_id, v_status
    FROM BUDGET
    WHERE Event_ID = p_event_id
    FOR UPDATE;
 
    IF v_found = 0 THEN
        ROLLBACK;
        SET p_result = 'VALIDATION ERROR: this event has no budget.';
        LEAVE proc;
    END IF;
 
    IF v_status <> 'Approved' THEN
        ROLLBACK;
        SET p_result = CONCAT('VALIDATION ERROR: budget is ', LOWER(v_status),
                              ', expenses need an approved budget.');
        LEAVE proc;
    END IF;
 
    SET v_remaining = fn_p4_budget_remaining(p_event_id);
    IF p_amount > v_remaining THEN
        ROLLBACK;
        SET p_result = CONCAT('VALIDATION ERROR: amount exceeds the remaining ',
                              'budget of ', v_remaining, '.');
        LEAVE proc;
    END IF;
 
    SELECT COALESCE(MAX(Expense_No), 0) + 1 INTO p_expense_no
    FROM EXPENSE WHERE Budget_ID = v_budget_id;
 
    INSERT INTO EXPENSE (Budget_ID, Expense_No, Amount, Expense_Category,
                         Expense_Date, Description)
    VALUES (v_budget_id, p_expense_no, p_amount, p_category,
            CURRENT_DATE, p_description);
 
    COMMIT;
    SET p_result = CONCAT('SUCCESS: expense #', p_expense_no,
                          ' recorded, remaining budget is ',
                          fn_p4_budget_remaining(p_event_id), '.');
END$$
DELIMITER ;

DROP FUNCTION IF EXISTS fn_p4_budget_remaining;
DELIMITER $$
CREATE FUNCTION fn_p4_budget_remaining(p_event_id INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_approved DECIMAL(10,2);
    DECLARE v_spent    DECIMAL(10,2) DEFAULT 0;
    DECLARE v_missing  TINYINT DEFAULT 0;
 
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_missing = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN NULL;
 
    SELECT Approved_Amount INTO v_approved
    FROM BUDGET WHERE Event_ID = p_event_id;
 
    IF v_missing = 1 THEN
        RETURN NULL;
    END IF;
 
    SELECT COALESCE(SUM(x.Amount), 0) INTO v_spent
    FROM EXPENSE x
    JOIN BUDGET b ON b.Budget_ID = x.Budget_ID
    WHERE b.Event_ID = p_event_id;
 
    RETURN v_approved - v_spent;
END$$
DELIMITER ;

DROP FUNCTION IF EXISTS fn_p4_attendance_rate;
DELIMITER $$
CREATE FUNCTION fn_p4_attendance_rate(p_event_id INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_marked  INT DEFAULT 0;
    DECLARE v_present INT DEFAULT 0;
 
    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN NULL;
 
    SELECT COUNT(Attendance_Status),
           COALESCE(SUM(Attendance_Status = 'Present'), 0)
    INTO v_marked, v_present
    FROM REGISTRATION
    WHERE Event_ID = p_event_id;
 
    IF v_marked = 0 THEN
        RETURN NULL;
    END IF;
 
    RETURN ROUND(v_present * 100 / v_marked, 2);
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_p4_registration_before_insert;
DELIMITER $$
CREATE TRIGGER trg_p4_registration_before_insert
BEFORE INSERT ON REGISTRATION
FOR EACH ROW
BEGIN
    DECLARE v_status   VARCHAR(20);
    DECLARE v_capacity INT;
    DECLARE v_taken    INT;
    DECLARE v_missing  TINYINT DEFAULT 0;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_missing = 1;
 
    SELECT e.Status, v.Capacity INTO v_status, v_capacity
    FROM EVENT e
    JOIN VENUE v ON v.Venue_ID = e.Venue_ID
    WHERE e.Event_ID = NEW.Event_ID;
 
    IF v_missing = 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Registration blocked: event does not exist.';
    END IF;
 
    IF v_status = 'Cancelled' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Registration blocked: this event has been cancelled.';
    END IF;
 
    IF NEW.Feedback_Score IS NOT NULL
       AND (NEW.Attendance_Status IS NULL OR NEW.Attendance_Status <> 'Present') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Feedback is allowed only for students marked Present.';
    END IF;
 
    SELECT COUNT(*) INTO v_taken
    FROM REGISTRATION WHERE Event_ID = NEW.Event_ID;
 
    IF v_taken >= v_capacity THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Registration blocked: venue capacity reached.';
    END IF;
END$$
DELIMITER ;

DROP TRIGGER IF EXISTS trg_p4_event_after_update;
DELIMITER $$
CREATE TRIGGER trg_p4_event_after_update
AFTER UPDATE ON EVENT
FOR EACH ROW
BEGIN
    IF OLD.Status = 'Completed' AND NEW.Status IN ('Planned', 'Ongoing') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A completed event cannot be reopened.';
    END IF;
 
    IF NEW.Status = 'Cancelled' AND OLD.Status <> 'Cancelled' THEN
        INSERT INTO NOTIFICATION (Event_ID, Message, Type)
        VALUES (NEW.Event_ID,
                CONCAT('Event cancelled: ', NEW.Event_Name, ' scheduled on ',
                       DATE_FORMAT(NEW.Event_Date, '%d-%m-%Y'),
                       ' has been cancelled.'),
                'Alert');
    END IF;
END$$
DELIMITER ;

-- ===== Quick check =====
SELECT ROUTINE_TYPE, ROUTINE_NAME FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA = 'campus_club_events';
SHOW TRIGGERS;
