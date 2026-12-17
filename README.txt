Campus Club & Event Management System - DBMS Project (Phases 1-4)
Bani | Roll No. 2510992641 | Section G10
Database name: campus_club_events (MySQL 8)

QUICK START (one click)
  Open 00_full_setup_all_in_one.sql in MySQL Workbench and press the lightning button.
  It builds the database, all 14 tables, the sample data and all 8 Phase 4 programs.
  It is safe to run again: it drops and rebuilds the database.

STEP BY STEP (for the demonstration)
  01_create_database_and_tables.sql  - database + 14 tables (Phase 3, Section 7)
  02_insert_sample_data.sql          - sample rows + table checks (Section 8, 9.1)
  03_join_queries.sql                - JOIN queries Q1-Q10 (Section 9.2)
  04_lossless_join_checks.sql        - lossless-join checks L1-L3 (Section 9.4)
  05_constraint_tests.sql            - constraint tests T1-T13 (Section 9.3)
                                       T1-T12 are meant to FAIL; run one at a time (Ctrl+Enter)
  06_phase4_programs.sql             - 2 cursors, 2 procedures, 2 functions, 2 triggers
  07_phase4_demo.sql                 - runs every Phase 4 program and shows its output;
                                       statements marked "supposed to fail" show a trigger error

Run 01 to 07 in order. 05 and 07 do not change the saved data (tests fail or are rolled back).
