-- Campus Club & Event Management System | Bani | 2510992641 | G10
-- 06: Phase 4 stored programs: 2 cursors, 2 procedures, 2 functions, 2 triggers.

USE campus_club_events;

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

SELECT ROUTINE_TYPE, ROUTINE_NAME FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA = 'campus_club_events';
SHOW TRIGGERS;
