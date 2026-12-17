-- Campus Club & Event Management System | Bani | 2510992641 | G10
-- 01: Create the database and all 14 tables (Phase 3, Section 7). Run this first.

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

