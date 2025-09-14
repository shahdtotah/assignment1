/****** SSMS’ten SelectTopNRows komutu için betik  ******/
-- Interns / Students
INSERT INTO Users (UserName, FirstName, LastName, EmailAddress, PhoneNumber, Role)
VALUES 
('intern1','Ali','Khan','ali.khan@example.com','555-0101','Student'),
('intern2','Sara','Ahmed','sara.ahmed@example.com','555-0102','Student'),
('intern3','John','Doe','john.doe@example.com','555-0103','Student'),
('intern4','Mary','Smith','mary.smith@example.com','555-0104','Student'),
('intern5','Lina','Hassan','lina.hassan@example.com','555-0105','Student');

-- Teachers
INSERT INTO Users (UserName, FirstName, LastName, EmailAddress, PhoneNumber, Role)
VALUES 
('sami','Sami','Yousef','sami.yousef@example.com','555-0201','Teacher'),
('feryal','Feryal','Ali','feryal.ali@example.com','555-0202','Teacher');
INSERT INTO Courses (CourseName, TeacherId, StartDate, EndDate)
VALUES 
('SQL', 1, '2025-09-01', '2025-12-01'),
('C#', 1, '2025-09-01', '2025-12-01'),
('Entity Framework', 2, '2025-09-01', '2025-12-01'),
('Web API', 2, '2025-09-01', '2025-12-01'),
('React', 2, '2025-09-01', '2025-12-01');



INSERT INTO Syllabus (Description) VALUES 
('SQL Basics and Advanced Queries'),
('C# Programming and OOP Concepts'),
('Entity Framework Core and Data Access'),
('Building RESTful APIs with Web API'),
('React JS Frontend Development');

-- Update courses with their syllabus
UPDATE Courses SET SyllabusId = 1 WHERE CourseName='SQL';
UPDATE Courses SET SyllabusId = 2 WHERE CourseName='C#';
UPDATE Courses SET SyllabusId = 3 WHERE CourseName='Entity Framework';
UPDATE Courses SET SyllabusId = 4 WHERE CourseName='Web API';
UPDATE Courses SET SyllabusId = 5 WHERE CourseName='React';



-- Example for SQL Course
INSERT INTO Assignments (CourseId, AssignmentTitle, Description, Weight, MaxGrade, DueDate)
VALUES
(1, 'SQL Assignment 1', 'Basics of SELECT', 20, 100, '2025-09-10'),
(1, 'SQL Assignment 2', 'Joins and Subqueries', 20, 100, '2025-09-20'),
(1, 'SQL Assignment 3', 'Stored Procedures', 20, 100, '2025-09-30'),
(1, 'SQL Assignment 4', 'Functions', 20, 100, '2025-10-10'),
(1, 'SQL Assignment 5', 'Triggers', 20, 100, '2025-10-20');

-- Repeat similar inserts for C#, Entity Framework, Web API, React
INSERT INTO Comments (AssignmentId, CreatedByUserId, CreatedDate, CommentContent)
VALUES
(1, 1, GETDATE(), 'This assignment is clear'),
(2, 2, GETDATE(), 'I found this difficult'),
(3, 3, GETDATE(), 'Good explanation'),
(4, 4, GETDATE(), 'I have a question'),
(5, 5, GETDATE(), 'Excellent!'),
(6, 1, GETDATE(), 'Helpful resources'),
(7, 2, GETDATE(), 'Could be better'),
(8, 3, GETDATE(), 'Loved it'),
(9, 4, GETDATE(), 'Need clarification'),
(10, 5, GETDATE(), 'Thanks for the guidance');


-- Example: Assign random grades 50-100
INSERT INTO Grades (AssignmentId, StudentId, Grade)
SELECT a.AssignmentId, u.UserId, FLOOR(RAND()*51 + 50)
FROM Assignments a CROSS JOIN Users u
WHERE u.Role='Student';


-- List all courses
SELECT * FROM Courses;

-- Find all assignments for a specific course (CourseId = 1)
SELECT * FROM Assignments WHERE CourseId=1;

-- Find all students
SELECT * FROM Users WHERE Role='Student';

-- Update a student's role
UPDATE Users SET Role='Teacher' WHERE UserId=1;

-- Delete a specific comment
DELETE FROM Comments WHERE CommentId=1;

-- List students with their grades for a specific course
SELECT u.FirstName, u.LastName, g.Grade, a.AssignmentTitle
FROM Users u
JOIN Grades g ON u.UserId=g.StudentId
JOIN Assignments a ON g.AssignmentId=a.AssignmentId
WHERE a.CourseId=1;

-- Calculate average grade per course
SELECT c.CourseName, AVG(g.Grade) AS AvgGrade
FROM Courses c
JOIN Assignments a ON c.CourseId=a.CourseId
JOIN Grades g ON a.AssignmentId=g.AssignmentId
GROUP BY c.CourseName;

-- List courses with syllabuses
SELECT c.CourseName, s.Description
FROM Courses c
JOIN Syllabus s ON c.SyllabusId=s.SyllabusId;

-- Find all comments for a specific course
SELECT com.CommentContent, u.FirstName, u.LastName
FROM Comments com
JOIN Assignments a ON com.AssignmentId=a.AssignmentId
JOIN Users u ON com.CreatedByUserId=u.UserId
WHERE a.CourseId=1;


-- Add a new student
CREATE PROCEDURE AddStudent
    @UserName VARCHAR(64),
    @FirstName VARCHAR(64),
    @LastName VARCHAR(64),
    @EmailAddress VARCHAR(128),
    @PhoneNumber VARCHAR(16)
AS
BEGIN
    INSERT INTO Users(UserName, FirstName, LastName, EmailAddress, PhoneNumber, Role)
    VALUES (@UserName, @FirstName, @LastName, @EmailAddress, @PhoneNumber, 'Student');
END
GO

-- Add a new assignment, ensuring total weight ≤ 100
CREATE PROCEDURE AddAssignment
    @CourseId INT,
    @AssignmentTitle VARCHAR(128),
    @Description TEXT,
    @Weight FLOAT,
    @MaxGrade INT,
    @DueDate DATE
AS
BEGIN
    DECLARE @TotalWeight FLOAT;
    SELECT @TotalWeight = ISNULL(SUM(Weight),0) FROM Assignments WHERE CourseId=@CourseId;
    
    IF @TotalWeight + @Weight <= 100
    BEGIN
        INSERT INTO Assignments (CourseId, AssignmentTitle, Description, Weight, MaxGrade, DueDate)
        VALUES (@CourseId, @AssignmentTitle, @Description, @Weight, @MaxGrade, @DueDate);
    END
    ELSE
    BEGIN
        RAISERROR('Total assignment weight exceeds 100%', 16, 1);
    END
END
GO

-- Calculate student grade in a course (returns A, B, etc.)
CREATE FUNCTION GetStudentGrade (@StudentId INT, @CourseId INT)
RETURNS CHAR(1)
AS
BEGIN
    DECLARE @FinalGrade FLOAT;

    SELECT @FinalGrade = SUM(g.Grade * a.Weight / 100.0)
    FROM Grades g
    JOIN Assignments a ON g.AssignmentId=a.AssignmentId
    WHERE g.StudentId=@StudentId AND a.CourseId=@CourseId;

    RETURN
        CASE 
            WHEN @FinalGrade >= 90 THEN 'A'
            WHEN @FinalGrade >= 80 THEN 'B'
            WHEN @FinalGrade >= 70 THEN 'C'
            WHEN @FinalGrade >= 60 THEN 'D'
            ELSE 'F'
        END
END
GO

-- Calculate GPA for a student (average grade points)
CREATE FUNCTION CalculateGPA (@StudentId INT)
RETURNS FLOAT
AS
BEGIN
    DECLARE @GPA FLOAT;

    SELECT @GPA = AVG(
        CASE 
            WHEN g.Grade >= 90 THEN 4
            WHEN g.Grade >= 80 THEN 3
            WHEN g.Grade >= 70 THEN 2
            WHEN g.Grade >= 60 THEN 1
            ELSE 0
        END
    )
    FROM Grades g
    WHERE g.StudentId=@StudentId;

    RETURN @GPA;
END
GO

