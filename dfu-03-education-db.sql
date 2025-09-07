/* 0) Opret DB hvis den ikke findes */
IF DB_ID(N'SchoolExampleDB') IS NULL
BEGIN
  CREATE DATABASE [SchoolExampleDB];
END
GO

/* 1) Brug DB */
USE [SchoolExampleDB];
GO

/* 2) Ryd op (kompatibelt med ældre SQL Server via OBJECT_ID) */
IF OBJECT_ID(N'dbo.Enrollments', N'U') IS NOT NULL DROP TABLE dbo.Enrollments;
IF OBJECT_ID(N'dbo.Exams',       N'U') IS NOT NULL DROP TABLE dbo.Exams;
IF OBJECT_ID(N'dbo.Courses',     N'U') IS NOT NULL DROP TABLE dbo.Courses;
IF OBJECT_ID(N'dbo.Students',    N'U') IS NOT NULL DROP TABLE dbo.Students;
IF OBJECT_ID(N'dbo.Programs',    N'U') IS NOT NULL DROP TABLE dbo.Programs;
GO

/* 3) Opret tabeller */
CREATE TABLE dbo.Programs (
  id    INT IDENTITY(1,1) NOT NULL,
  name  VARCHAR(200)      NOT NULL,
  level VARCHAR(100)      NOT NULL,
  CONSTRAINT pk_programs_id PRIMARY KEY (id)
);

CREATE TABLE dbo.Students (
  id        INT IDENTITY(1,1) NOT NULL,
  name      VARCHAR(200)      NOT NULL,
  programId INT               NULL,
  CONSTRAINT pk_students_id PRIMARY KEY (id),
  CONSTRAINT fk_Students_Programs_id
    FOREIGN KEY (programId) REFERENCES dbo.Programs(id)
);

CREATE TABLE dbo.Courses (
  id        INT IDENTITY(1,1) NOT NULL,
  name      VARCHAR(200)      NOT NULL,
  programId INT               NULL,
  CONSTRAINT pk_courses_id PRIMARY KEY (id),
  CONSTRAINT fk_Courses_Programs_id
    FOREIGN KEY (programId) REFERENCES dbo.Programs(id)
);

CREATE TABLE dbo.Enrollments (
  studentId INT NOT NULL,
  courseId  INT NOT NULL,
  CONSTRAINT pk_composite_studentId_courseId
    PRIMARY KEY (studentId, courseId),
  CONSTRAINT fk_Enrollments_Students_id
    FOREIGN KEY (studentId) REFERENCES dbo.Students(id),
  CONSTRAINT fk_Enrollments_Courses_id
    FOREIGN KEY (courseId)  REFERENCES dbo.Courses(id)
);

CREATE TABLE dbo.Exams (
  studentId INT NOT NULL,
  programId INT NOT NULL,
  grade     INT NOT NULL,
  CONSTRAINT pk_composite_studentId_programId
    PRIMARY KEY (studentId, programId),
  CONSTRAINT fk_Exams_Studends_id
    FOREIGN KEY (studentId) REFERENCES dbo.Students(id),
  CONSTRAINT fk_Exams_Programs_id
    FOREIGN KEY (programId) REFERENCES dbo.Programs(id)
);
GO

/* 4) Seed data
   Fordi id-kolonner er IDENTITY, skal vi slå IDENTITY_INSERT til,
   når vi indsætter specifikke id'er. */
SET IDENTITY_INSERT dbo.Programs ON;
INSERT INTO dbo.Programs (id, name, level) VALUES
  (1, 'Multimediedesigner', 'AP'),
  (2, 'Datamatiker', 'AP'),
  (3, 'Webudvikling', 'Top-op'),
  (4, 'Softwareudvikling', 'Top-op'),
  (5, 'Digital konceptudvikling', 'Top-op');
SET IDENTITY_INSERT dbo.Programs OFF;

SET IDENTITY_INSERT dbo.Courses ON;
INSERT INTO dbo.Courses (id, name, programId) VALUES
  (1, 'Multimedieproduktion 1', 1),
  (2, 'Multimedieproduktion 2', 1),
  (3, 'Programmering 1', 2),
  (4, 'Systemudvikling 1', 2),
  (5, 'Teknologi 1', 2);
SET IDENTITY_INSERT dbo.Courses OFF;

SET IDENTITY_INSERT dbo.Students ON;
INSERT INTO dbo.Students (id, name, programId) VALUES
  (1, 'Jakob Varring', 1),
  (2, 'John-John', 5),
  (3, 'Kim-Arne', 3),
  (4, 'John Doe', 2),
  (5, 'Jane Doe', 4),
  (6, 'Nalla Eobleh', 1);
SET IDENTITY_INSERT dbo.Students OFF;

INSERT INTO dbo.Enrollments (studentId, courseId) VALUES
  (1, 1),
  (1, 2),
  (4, 3),
  (4, 4),
  (6, 1),
  (6, 2);

INSERT INTO dbo.Exams (studentId, programId, grade) VALUES
  (1, 1, 2),
  (2, 5, 12),
  (3, 3, 4),
  (4, 2, 10),
  (5, 4, 7),
  (6, 1, 0);
GO
