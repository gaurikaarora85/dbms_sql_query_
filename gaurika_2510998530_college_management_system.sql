
CREATE DATABASE college_management_db;
USE college_management_db;


CREATE TABLE Department (
    Department_ID INT AUTO_INCREMENT PRIMARY KEY,
    Department_Name VARCHAR(100) NOT NULL UNIQUE,
    Office_Location VARCHAR(100),
    Department_Email VARCHAR(120),
    Contact_Number VARCHAR(20),
    Department_Status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB;

CREATE TABLE Program (
    Program_ID INT AUTO_INCREMENT PRIMARY KEY,
    Department_ID INT NOT NULL,
    Program_Name VARCHAR(120) NOT NULL,
    Program_Code VARCHAR(30) NOT NULL UNIQUE,
    Degree_Type VARCHAR(40) NOT NULL,
    Duration_Years DECIMAL(3,1) NOT NULL,
    Program_Status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
    CONSTRAINT fk_program_department
      FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID)
) ENGINE=InnoDB;

CREATE TABLE Course (
    Course_ID INT AUTO_INCREMENT PRIMARY KEY,
    Department_ID INT NOT NULL,
    Course_Code VARCHAR(30) NOT NULL UNIQUE,
    Course_Name VARCHAR(150) NOT NULL,
    Credits TINYINT UNSIGNED NOT NULL,
    Course_Type ENUM('Core','Elective','Practical') NOT NULL,
    Course_Status ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',
    Description VARCHAR(255),
    CONSTRAINT fk_course_department
      FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID)
) ENGINE=InnoDB;

CREATE TABLE Faculty (
    Faculty_ID INT AUTO_INCREMENT PRIMARY KEY,
    Department_ID INT NOT NULL,
    First_Name VARCHAR(50) NOT NULL,
    Middle_Name VARCHAR(50),
    Last_Name VARCHAR(50) NOT NULL,
    Email VARCHAR(120) NOT NULL UNIQUE,
    Phone_Number VARCHAR(20),
    Designation VARCHAR(80),
    Joining_Date DATE,
    Employment_Status ENUM('Active','On_Leave','Retired') NOT NULL DEFAULT 'Active',
    CONSTRAINT fk_faculty_department
      FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID)
) ENGINE=InnoDB;

CREATE TABLE Student (
    Student_ID INT AUTO_INCREMENT PRIMARY KEY,
    Program_ID INT NOT NULL,
    First_Name VARCHAR(50) NOT NULL,
    Middle_Name VARCHAR(50),
    Last_Name VARCHAR(50) NOT NULL,
    Date_of_Birth DATE NOT NULL,
    Gender VARCHAR(20),
    Email VARCHAR(120) UNIQUE,
    Street VARCHAR(100),
    City VARCHAR(60),
    State VARCHAR(60),
    Postal_Code VARCHAR(12),
    Country VARCHAR(60),
    Admission_Date DATE NOT NULL,
    Student_Status ENUM('Active','On_Leave','Graduated','Suspended','Withdrawn')
      NOT NULL DEFAULT 'Active',
    CONSTRAINT fk_student_program
      FOREIGN KEY (Program_ID) REFERENCES Program(Program_ID)
) ENGINE=InnoDB;

CREATE TABLE Student_Phone (
    Student_ID INT NOT NULL,
    Phone_Number VARCHAR(20) NOT NULL,
    Is_Primary BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (Student_ID, Phone_Number),
    CONSTRAINT fk_studentphone_student
      FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID)
      ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Semester (
    Semester_ID INT AUTO_INCREMENT PRIMARY KEY,
    Academic_Year VARCHAR(9) NOT NULL,
    Term_Name ENUM('Odd','Even','Summer') NOT NULL,
    Start_Date DATE NOT NULL,
    End_Date DATE NOT NULL,
    Semester_Status ENUM('Planned','Open','Closed') NOT NULL DEFAULT 'Planned',
    CONSTRAINT uq_semester_year_term UNIQUE (Academic_Year, Term_Name),
    CONSTRAINT chk_semester_dates CHECK (End_Date >= Start_Date)
) ENGINE=InnoDB;

CREATE TABLE CourseOffering (
    Offering_ID INT AUTO_INCREMENT PRIMARY KEY,
    Course_ID INT NOT NULL,
    Semester_ID INT NOT NULL,
    Faculty_ID INT NOT NULL,
    Section_Code VARCHAR(20) NOT NULL,
    Schedule_Days VARCHAR(40),
    Start_Time TIME,
    End_Time TIME,
    Capacity SMALLINT UNSIGNED NOT NULL,
    Delivery_Mode ENUM('On-Campus','Online','Hybrid') NOT NULL,
    Offering_Status ENUM('Scheduled','Open','Full','Completed','Cancelled')
      NOT NULL DEFAULT 'Scheduled',
    CONSTRAINT uq_course_semester_section
      UNIQUE (Course_ID, Semester_ID, Section_Code),
    CONSTRAINT fk_offering_course
      FOREIGN KEY (Course_ID) REFERENCES Course(Course_ID),
    CONSTRAINT fk_offering_semester
      FOREIGN KEY (Semester_ID) REFERENCES Semester(Semester_ID),
    CONSTRAINT fk_offering_faculty
      FOREIGN KEY (Faculty_ID) REFERENCES Faculty(Faculty_ID),
    CONSTRAINT chk_offering_time CHECK (End_Time IS NULL OR Start_Time IS NULL OR End_Time > Start_Time),
    CONSTRAINT chk_offering_capacity CHECK (Capacity > 0)
) ENGINE=InnoDB;

CREATE TABLE Enrollment (
    Enrollment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Offering_ID INT NOT NULL,
    Enrollment_Date DATE NOT NULL,
    Enrollment_Status ENUM('Registered','Dropped','Completed','Waitlisted')
      NOT NULL DEFAULT 'Registered',
    Attempt_Number TINYINT UNSIGNED NOT NULL DEFAULT 1,
    Registration_Type ENUM('Regular','Repeat','Audit') NOT NULL DEFAULT 'Regular',
    CONSTRAINT uq_enrollment_id_offering UNIQUE (Enrollment_ID, Offering_ID),
    CONSTRAINT fk_enrollment_student
      FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID),
    CONSTRAINT fk_enrollment_offering
      FOREIGN KEY (Offering_ID) REFERENCES CourseOffering(Offering_ID),
    CONSTRAINT chk_attempt_number CHECK (Attempt_Number > 0)
) ENGINE=InnoDB;

CREATE TABLE Assessment (
    CourseOffering_ID INT NOT NULL,
    Assessment_Number SMALLINT UNSIGNED NOT NULL,
    Assessment_Title VARCHAR(120) NOT NULL,
    Assessment_Type ENUM('Midterm','Endterm','Lab','Quiz','Assignment','Project') NOT NULL,
    Max_Marks DECIMAL(6,2) NOT NULL,
    Weightage DECIMAL(5,2) NOT NULL,
    Assessment_Date DATE,
    Assessment_Status ENUM('Scheduled','Conducted','Published','Cancelled')
      NOT NULL DEFAULT 'Scheduled',
    PRIMARY KEY (CourseOffering_ID, Assessment_Number),
    CONSTRAINT fk_assessment_offering
      FOREIGN KEY (CourseOffering_ID) REFERENCES CourseOffering(Offering_ID),
    CONSTRAINT chk_assessment_marks CHECK (Max_Marks > 0),
    CONSTRAINT chk_assessment_weightage CHECK (Weightage >= 0 AND Weightage <= 100)
) ENGINE=InnoDB;

CREATE TABLE Result (
    Result_ID INT AUTO_INCREMENT PRIMARY KEY,
    Enrollment_ID INT NOT NULL,
    Offering_ID INT NOT NULL,
    Assessment_Number SMALLINT UNSIGNED NOT NULL,
    Marks_Obtained DECIMAL(6,2) NOT NULL,
    Grade VARCHAR(5),
    Result_Status ENUM('Draft','Published','Withheld') NOT NULL DEFAULT 'Draft',
    Graded_Date DATE,
    Remarks VARCHAR(255),
    CONSTRAINT uq_result_enrollment_assessment
      UNIQUE (Enrollment_ID, Offering_ID, Assessment_Number),
    CONSTRAINT fk_result_enrollment_offering
      FOREIGN KEY (Enrollment_ID, Offering_ID)
      REFERENCES Enrollment(Enrollment_ID, Offering_ID),
    CONSTRAINT fk_result_assessment
      FOREIGN KEY (Offering_ID, Assessment_Number)
      REFERENCES Assessment(CourseOffering_ID, Assessment_Number),
    CONSTRAINT chk_result_marks CHECK (Marks_Obtained >= 0)
) ENGINE=InnoDB;

CREATE TABLE AttendanceRecord (
    Attendance_ID INT AUTO_INCREMENT PRIMARY KEY,
    Enrollment_ID INT NOT NULL,
    Attendance_Date DATE NOT NULL,
    Attendance_Status ENUM('Present','Absent','Late','Excused') NOT NULL,
    Remarks VARCHAR(255),
    CONSTRAINT uq_attendance_enrollment_date UNIQUE (Enrollment_ID, Attendance_Date),
    CONSTRAINT fk_attendance_enrollment
      FOREIGN KEY (Enrollment_ID) REFERENCES Enrollment(Enrollment_ID)
) ENGINE=InnoDB;

CREATE TABLE FeePayment (
    Payment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Payment_Date DATETIME NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    Payment_Type ENUM('Tuition','Hostel','Transport','Other') NOT NULL,
    Payment_Method ENUM('UPI','Card','Cash','Bank Transfer') NOT NULL,
    Transaction_Reference VARCHAR(80) UNIQUE,
    Payment_Status ENUM('Pending','Successful','Failed','Refunded') NOT NULL,
    CONSTRAINT fk_feepayment_student
      FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID),
    CONSTRAINT chk_fee_amount CHECK (Amount > 0)
) ENGINE=InnoDB;


INSERT INTO Department
(Department_ID, Department_Name, Office_Location, Department_Email, Contact_Number, Department_Status)
VALUES
(1, 'Computer Science', 'Block A', 'cse@example.edu', '9876500001', 'Active');

INSERT INTO Program
(Program_ID, Department_ID, Program_Name, Program_Code, Degree_Type, Duration_Years, Program_Status)
VALUES
(1, 1, 'B.Tech Computer Science and Engineering', 'CSE-BTECH', 'B.Tech', 4.0, 'Active');

INSERT INTO Course
(Course_ID, Department_ID, Course_Code, Course_Name, Credits, Course_Type, Course_Status, Description)
VALUES
(1, 1, '25CSE0104', 'Operating System and Linux Fundamentals', 4, 'Core', 'Active', 'Operating systems and Linux concepts'),
(2, 1, '25CSE0201', 'Database Management Systems', 4, 'Core', 'Active', 'Relational databases and SQL');

INSERT INTO Faculty
(Faculty_ID, Department_ID, First_Name, Middle_Name, Last_Name, Email, Phone_Number, Designation, Joining_Date, Employment_Status)
VALUES
(1, 1, 'Aarav', NULL, 'Sharma', 'aarav.sharma@example.edu', '9876500010', 'Assistant Professor', '2022-07-01', 'Active');

INSERT INTO Student
(Student_ID, Program_ID, First_Name, Middle_Name, Last_Name, Date_of_Birth, Gender, Email,
 Street, City, State, Postal_Code, Country, Admission_Date, Student_Status)
VALUES
(1, 1, 'Gaurika', NULL, 'Student', '2006-10-06', 'Female', 'gaurika.student@example.com',
 'Model Town', 'Ludhiana', 'Punjab', '141002', 'India', '2024-08-01', 'Active'),
(2, 1, 'Riya', NULL, 'Mehta', '2006-04-12', 'Female', 'riya.mehta@example.com',
 'Sector 15', 'Chandigarh', 'Chandigarh', '160015', 'India', '2024-08-01', 'Active');

INSERT INTO Student_Phone (Student_ID, Phone_Number, Is_Primary)
VALUES
(1, '9876500101', TRUE),
(1, '9876500102', FALSE),
(2, '9876500103', TRUE);

INSERT INTO Semester
(Semester_ID, Academic_Year, Term_Name, Start_Date, End_Date, Semester_Status)
VALUES
(1, '2026-2027', 'Odd', '2026-07-15', '2026-12-15', 'Open');

INSERT INTO CourseOffering
(Offering_ID, Course_ID, Semester_ID, Faculty_ID, Section_Code, Schedule_Days,
 Start_Time, End_Time, Capacity, Delivery_Mode, Offering_Status)
VALUES
(1, 1, 1, 1, 'G12', 'Mon-Wed', '09:00:00', '10:00:00', 60, 'On-Campus', 'Open'),
(2, 2, 1, 1, 'G12B', 'Tue-Thu', '11:00:00', '12:00:00', 60, 'On-Campus', 'Open');

INSERT INTO Enrollment
(Enrollment_ID, Student_ID, Offering_ID, Enrollment_Date, Enrollment_Status, Attempt_Number, Registration_Type)
VALUES
(1, 1, 1, '2026-07-20', 'Registered', 1, 'Regular'),
(2, 1, 2, '2026-07-20', 'Registered', 1, 'Regular'),
(3, 2, 2, '2026-07-21', 'Registered', 1, 'Regular');

INSERT INTO Assessment
(CourseOffering_ID, Assessment_Number, Assessment_Title, Assessment_Type,
 Max_Marks, Weightage, Assessment_Date, Assessment_Status)
VALUES
(1, 1, 'Mid Semester Test', 'Midterm', 30.00, 30.00, '2026-10-10', 'Conducted'),
(2, 1, 'SQL Practical', 'Lab', 50.00, 20.00, '2026-10-15', 'Conducted');

INSERT INTO Result
(Result_ID, Enrollment_ID, Offering_ID, Assessment_Number, Marks_Obtained,
 Grade, Result_Status, Graded_Date, Remarks)
VALUES
(1, 1, 1, 1, 26.00, 'A', 'Published', '2026-10-20', 'Good performance'),
(2, 2, 2, 1, 44.00, 'A', 'Published', '2026-10-21', 'Very good'),
(3, 3, 2, 1, 39.00, 'B+', 'Published', '2026-10-21', 'Good');

INSERT INTO AttendanceRecord
(Attendance_ID, Enrollment_ID, Attendance_Date, Attendance_Status, Remarks)
VALUES
(1, 1, '2026-11-02', 'Present', NULL),
(2, 1, '2026-11-03', 'Late', 'Arrived late'),
(3, 2, '2026-11-02', 'Present', NULL);

INSERT INTO FeePayment
(Payment_ID, Student_ID, Payment_Date, Amount, Payment_Type, Payment_Method, Transaction_Reference, Payment_Status)
VALUES
(1, 1, '2026-08-01 10:30:00', 45000.00, 'Tuition', 'UPI', 'TXN-CMS-0001', 'Successful'),
(2, 2, '2026-08-02 12:15:00', 45000.00, 'Tuition', 'Card', 'TXN-CMS-0002', 'Successful');

SHOW DATABASES;
USE college_management_db;
SHOW TABLES;

DESCRIBE Department;
DESCRIBE Program;
DESCRIBE Course;
DESCRIBE Faculty;
DESCRIBE Student;
DESCRIBE Student_Phone;
DESCRIBE Semester;
DESCRIBE CourseOffering;
DESCRIBE Enrollment;
DESCRIBE Assessment;
DESCRIBE Result;
DESCRIBE AttendanceRecord;
DESCRIBE FeePayment;

-- View all records
SELECT * FROM Department;
SELECT * FROM Program;
SELECT * FROM Course;
SELECT * FROM Faculty;
SELECT * FROM Student;
SELECT * FROM Student_Phone;
SELECT * FROM Semester;
SELECT * FROM CourseOffering;
SELECT * FROM Enrollment;
SELECT * FROM Assessment;
SELECT * FROM Result;
SELECT * FROM AttendanceRecord;
SELECT * FROM FeePayment;

-- Foreign-key map
SELECT TABLE_NAME, COLUMN_NAME, CONSTRAINT_NAME,
       REFERENCED_TABLE_NAME, REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'college_management_db'
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME, CONSTRAINT_NAME, ORDINAL_POSITION;

-- Unique keys and indexes
SHOW INDEX FROM Department;
SHOW INDEX FROM Program;
SHOW INDEX FROM Course;
SHOW INDEX FROM Faculty;
SHOW INDEX FROM Student;
SHOW INDEX FROM Student_Phone;
SHOW INDEX FROM Semester;
SHOW INDEX FROM CourseOffering;
SHOW INDEX FROM Enrollment;
SHOW INDEX FROM Assessment;
SHOW INDEX FROM Result;
SHOW INDEX FROM AttendanceRecord;
SHOW INDEX FROM FeePayment;

SELECT 'Department' AS Table_Name, COUNT(*) AS Total_Records FROM Department
UNION ALL SELECT 'Program', COUNT(*) FROM Program
UNION ALL SELECT 'Course', COUNT(*) FROM Course
UNION ALL SELECT 'Faculty', COUNT(*) FROM Faculty
UNION ALL SELECT 'Student', COUNT(*) FROM Student
UNION ALL SELECT 'Student_Phone', COUNT(*) FROM Student_Phone
UNION ALL SELECT 'Semester', COUNT(*) FROM Semester
UNION ALL SELECT 'CourseOffering', COUNT(*) FROM CourseOffering
UNION ALL SELECT 'Enrollment', COUNT(*) FROM Enrollment
UNION ALL SELECT 'Assessment', COUNT(*) FROM Assessment
UNION ALL SELECT 'Result', COUNT(*) FROM Result
UNION ALL SELECT 'AttendanceRecord', COUNT(*) FROM AttendanceRecord
UNION ALL SELECT 'FeePayment', COUNT(*) FROM FeePayment;
SELECT s.Student_ID, s.First_Name, s.Last_Name,
       p.Program_Name, d.Department_Name
FROM Student s
JOIN Program p ON s.Program_ID = p.Program_ID
JOIN Department d ON p.Department_ID = d.Department_ID;


SELECT co.Offering_ID, c.Course_Name, f.First_Name, f.Last_Name,
       se.Academic_Year, se.Term_Name
FROM CourseOffering co
JOIN Course c ON co.Course_ID = c.Course_ID
JOIN Faculty f ON co.Faculty_ID = f.Faculty_ID
JOIN Semester se ON co.Semester_ID = se.Semester_ID;

-- JOIN 3: Enrollment + Student + CourseOffering + Course
SELECT e.Enrollment_ID, s.First_Name, s.Last_Name,
       c.Course_Name, e.Enrollment_Status
FROM Enrollment e
JOIN Student s ON e.Student_ID = s.Student_ID
JOIN CourseOffering co ON e.Offering_ID = co.Offering_ID
JOIN Course c ON co.Course_ID = c.Course_ID;

-- JOIN 4: Result + Assessment + Enrollment
SELECT r.Result_ID, r.Enrollment_ID, a.Assessment_Title,
       r.Marks_Obtained, a.Max_Marks, r.Grade
FROM Result r
JOIN Assessment a
  ON r.Offering_ID = a.CourseOffering_ID
 AND r.Assessment_Number = a.Assessment_Number
JOIN Enrollment e
  ON r.Enrollment_ID = e.Enrollment_ID
 AND r.Offering_ID = e.Offering_ID;

-- JOIN 5: Student + FeePayment
SELECT s.Student_ID, s.First_Name, fp.Payment_ID,
       fp.Amount, fp.Payment_Status
FROM Student s
JOIN FeePayment fp ON s.Student_ID = fp.Student_ID;


-- Number of students in each program
SELECT p.Program_Name, COUNT(s.Student_ID) AS Student_Count
FROM Program p
LEFT JOIN Student s ON p.Program_ID = s.Program_ID
GROUP BY p.Program_ID, p.Program_Name;

-- Average marks for each course offering
SELECT Offering_ID, AVG(Marks_Obtained) AS Average_Marks
FROM Result
GROUP BY Offering_ID;

-- Total successful fee payments per student
SELECT s.Student_ID, s.First_Name,
       SUM(fp.Amount) AS Total_Paid
FROM Student s
JOIN FeePayment fp ON s.Student_ID = fp.Student_ID
WHERE fp.Payment_Status = 'Successful'
GROUP BY s.Student_ID, s.First_Name;

-- Attendance count by status
SELECT Attendance_Status, COUNT(*) AS Record_Count
FROM AttendanceRecord
GROUP BY Attendance_Status;


DELIMITER $$

CREATE PROCEDURE sp_cursor_student_enrollment_report()
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_enrollment_id INT;
    DECLARE v_student_name VARCHAR(110);
    DECLARE v_course_name VARCHAR(100);
    DECLARE v_status VARCHAR(30);

    DECLARE cur_enrollments CURSOR FOR
        SELECT e.Enrollment_ID,
               CONCAT(s.First_Name, ' ', s.Last_Name),
               c.Course_Name,
               e.Enrollment_Status
        FROM Enrollment e
        JOIN Student s ON s.Student_ID = e.Student_ID
        JOIN CourseOffering co ON co.Offering_ID = e.Offering_ID
        JOIN Course c ON c.Course_ID = co.Course_ID
        ORDER BY e.Enrollment_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_enrollment_report;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_enrollment_report;
    CREATE TEMPORARY TABLE tmp_enrollment_report (
        Enrollment_ID INT,
        Student_Name VARCHAR(110),
        Course_Name VARCHAR(100),
        Enrollment_Status VARCHAR(30)
    );

    OPEN cur_enrollments;

    read_loop: LOOP
        FETCH cur_enrollments
        INTO v_enrollment_id, v_student_name, v_course_name, v_status;

        IF v_done THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO tmp_enrollment_report
        VALUES (v_enrollment_id, v_student_name, v_course_name, v_status);
    END LOOP;

    CLOSE cur_enrollments;

    SELECT * FROM tmp_enrollment_report ORDER BY Enrollment_ID;
    DROP TEMPORARY TABLE tmp_enrollment_report;
END$$

DELIMITER ;


DELIMITER $$

CREATE PROCEDURE sp_cursor_fee_payment_report()
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_payment_id INT;
    DECLARE v_student_id INT;
    DECLARE v_student_name VARCHAR(110);
    DECLARE v_amount DECIMAL(10,2);
    DECLARE v_payment_type VARCHAR(30);
    DECLARE v_payment_status VARCHAR(30);

    DECLARE cur_payments CURSOR FOR
        SELECT fp.Payment_ID, s.Student_ID,
               CONCAT(s.First_Name, ' ', s.Last_Name),
               fp.Amount, fp.Payment_Type, fp.Payment_Status
        FROM FeePayment fp
        JOIN Student s ON s.Student_ID = fp.Student_ID
        ORDER BY fp.Payment_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_fee_report;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_fee_report;
    CREATE TEMPORARY TABLE tmp_fee_report (
        Payment_ID INT,
        Student_ID INT,
        Student_Name VARCHAR(110),
        Amount DECIMAL(10,2),
        Payment_Type VARCHAR(30),
        Payment_Status VARCHAR(30)
    );

    OPEN cur_payments;

    read_loop: LOOP
        FETCH cur_payments
        INTO v_payment_id, v_student_id, v_student_name,
             v_amount, v_payment_type, v_payment_status;

        IF v_done THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO tmp_fee_report
        VALUES (v_payment_id, v_student_id, v_student_name,
                v_amount, v_payment_type, v_payment_status);
    END LOOP;

    CLOSE cur_payments;

    SELECT * FROM tmp_fee_report ORDER BY Payment_ID;
    DROP TEMPORARY TABLE tmp_fee_report;
END$$

DELIMITER ;


DELIMITER $$

CREATE PROCEDURE sp_register_student_course(
    IN p_student_id INT,
    IN p_offering_id INT,
    OUT p_message VARCHAR(200)
)
BEGIN
    DECLARE v_student_count INT DEFAULT 0;
    DECLARE v_offering_count INT DEFAULT 0;
    DECLARE v_registered_count INT DEFAULT 0;
    DECLARE v_capacity INT DEFAULT 0;
    DECLARE v_offering_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Registration failed. No change was saved.';
    END;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_student_count
    FROM Student
    WHERE Student_ID = p_student_id;

    IF v_student_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student ID does not exist.';
    END IF;

    SELECT COUNT(*) INTO v_offering_count
    FROM CourseOffering
    WHERE Offering_ID = p_offering_id;

    IF v_offering_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Course offering does not exist.';
    END IF;

    SELECT Offering_Status, Capacity
    INTO v_offering_status, v_capacity
    FROM CourseOffering
    WHERE Offering_ID = p_offering_id;

    IF v_offering_status <> 'Open' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'This course offering is not open.';
    END IF;

    SELECT COUNT(*) INTO v_registered_count
    FROM Enrollment
    WHERE Offering_ID = p_offering_id
      AND Enrollment_Status = 'Registered';

    IF v_registered_count >= v_capacity THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Course offering has reached its capacity.';
    END IF;

    SELECT COUNT(*) INTO v_student_count
    FROM Enrollment
    WHERE Student_ID = p_student_id
      AND Offering_ID = p_offering_id;

    IF v_student_count > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student is already registered in this offering.';
    END IF;

    INSERT INTO Enrollment
        (Student_ID, Offering_ID, Enrollment_Date,
         Enrollment_Status, Attempt_Number, Registration_Type)
    VALUES
        (p_student_id, p_offering_id, CURDATE(),
         'Registered', 1, 'Regular');

    COMMIT;
    SET p_message = 'Student registered successfully.';
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE sp_record_attendance(
    IN p_enrollment_id INT,
    IN p_attendance_date DATE,
    IN p_attendance_status VARCHAR(20),
    IN p_remarks VARCHAR(255),
    OUT p_message VARCHAR(200)
)
BEGIN
    DECLARE v_enrollment_count INT DEFAULT 0;
    DECLARE v_existing_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Attendance could not be recorded.';
    END;

    START TRANSACTION;

    SELECT COUNT(*) INTO v_enrollment_count
    FROM Enrollment
    WHERE Enrollment_ID = p_enrollment_id;

    IF v_enrollment_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Enrollment ID does not exist.';
    END IF;

    IF p_attendance_date IS NULL OR p_attendance_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Attendance date is invalid.';
    END IF;

    IF p_attendance_status IS NULL OR p_attendance_status = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Attendance status is required.';
    END IF;

    SELECT COUNT(*) INTO v_existing_count
    FROM AttendanceRecord
    WHERE Enrollment_ID = p_enrollment_id
      AND Attendance_Date = p_attendance_date;

    IF v_existing_count > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Attendance is already recorded for this date.';
    END IF;

    INSERT INTO AttendanceRecord
        (Enrollment_ID, Attendance_Date, Attendance_Status, Remarks)
    VALUES
        (p_enrollment_id, p_attendance_date, p_attendance_status, p_remarks);

    COMMIT;
    SET p_message = 'Attendance recorded successfully.';
END$$

DELIMITER ;

DELIMITER $$

CREATE FUNCTION fn_attendance_percentage(p_enrollment_id INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_total INT DEFAULT 0;
    DECLARE v_present INT DEFAULT 0;
    DECLARE v_error BOOLEAN DEFAULT FALSE;

    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
        SET v_error = TRUE;

    SELECT COUNT(*),
           COALESCE(SUM(Attendance_Status = 'Present'), 0)
    INTO v_total, v_present
    FROM AttendanceRecord
    WHERE Enrollment_ID = p_enrollment_id;

    IF v_error THEN
        RETURN -1.00;
    END IF;

    IF v_total = 0 THEN
        RETURN 0.00;
    END IF;

    RETURN (v_present * 100.00) / v_total;
END$$

DELIMITER ;


DELIMITER $$

CREATE FUNCTION fn_result_percentage(p_result_id INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_not_found BOOLEAN DEFAULT FALSE;
    DECLARE v_marks DECIMAL(6,2);
    DECLARE v_max_marks DECIMAL(6,2);
    DECLARE v_error BOOLEAN DEFAULT FALSE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_not_found = TRUE;
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
        SET v_error = TRUE;

    SELECT r.Marks_Obtained, a.Max_Marks
    INTO v_marks, v_max_marks
    FROM Result r
    JOIN Assessment a
      ON a.CourseOffering_ID = r.Offering_ID
     AND a.Assessment_Number = r.Assessment_Number
    WHERE r.Result_ID = p_result_id;

    IF v_error OR v_not_found OR v_max_marks IS NULL OR v_max_marks = 0 THEN
        RETURN -1.00;
    END IF;

    RETURN (v_marks * 100.00) / v_max_marks;
END$$

DELIMITER ;


DELIMITER $$

CREATE TRIGGER trg_validate_result_before_insert
BEFORE INSERT ON Result
FOR EACH ROW
BEGIN
    DECLARE v_max_marks DECIMAL(6,2);
    DECLARE v_found BOOLEAN DEFAULT TRUE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_found = FALSE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    SELECT Max_Marks INTO v_max_marks
    FROM Assessment
    WHERE CourseOffering_ID = NEW.Offering_ID
      AND Assessment_Number = NEW.Assessment_Number;

    IF NOT v_found THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Assessment does not exist for this course offering.';
    END IF;

    IF NEW.Marks_Obtained < 0 OR NEW.Marks_Obtained > v_max_marks THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Marks must be between zero and the maximum marks.';
    END IF;
END$$

DELIMITER ;

DELIMITER $$

CREATE TRIGGER trg_validate_fee_payment_before_update
BEFORE UPDATE ON FeePayment
FOR EACH ROW
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    IF NEW.Amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment amount must be greater than zero.';
    END IF;

    IF DATE(NEW.Payment_Date) > CURDATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment date cannot be in the future.';
    END IF;

    IF NEW.Student_ID <> OLD.Student_ID THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A payment cannot be reassigned to another student.';
    END IF;
END$$

DELIMITER ;

-- Valid update test (the transaction is rolled back after verification):
START TRANSACTION;
UPDATE FeePayment
SET Amount = Amount + 100
WHERE Payment_ID = 1;
SELECT Payment_ID, Student_ID, Amount, Payment_Date
FROM FeePayment WHERE Payment_ID = 1;
ROLLBACK;

-- Invalid update test (run separately):
UPDATE FeePayment
SET Amount = 0
WHERE Payment_ID = 1;

