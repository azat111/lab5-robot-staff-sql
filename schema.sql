PRAGMA foreign_keys=ON;
CREATE TABLE Department(
 DepartmentID INTEGER PRIMARY KEY, DepartmentName TEXT NOT NULL UNIQUE,
 HeadEmployeeID INTEGER REFERENCES Employee(EmployeeID) DEFERRABLE INITIALLY DEFERRED,
 ExpertCount INTEGER NOT NULL CHECK(ExpertCount>=0)
);
CREATE TABLE Employee(
 EmployeeID INTEGER PRIMARY KEY, LastName TEXT NOT NULL, FirstName TEXT NOT NULL,
 Patronymic TEXT NOT NULL, BirthDate TEXT NOT NULL, HireDate TEXT NOT NULL,
 Position TEXT NOT NULL, Level TEXT NOT NULL CHECK(Level IN('junior','middle','senior','lead')),
 SalaryCents INTEGER NOT NULL CHECK(SalaryCents>0), DepartmentID INTEGER NOT NULL REFERENCES Department,
 HasDrivingLicence INTEGER NOT NULL CHECK(HasDrivingLicence IN(0,1)), IsNew INTEGER NOT NULL CHECK(IsNew IN(0,1)),
 CHECK(BirthDate<HireDate)
);
CREATE TABLE Robot(
 RobotID INTEGER PRIMARY KEY, Model TEXT NOT NULL, SerialNumber TEXT NOT NULL UNIQUE,
 CommissioningDate TEXT NOT NULL, Status INTEGER NOT NULL CHECK(Status IN(0,1)),
 PowerType TEXT NOT NULL, MaxLoad REAL NOT NULL CHECK(MaxLoad>0),MaxSpeed REAL NOT NULL CHECK(MaxSpeed>0),
 ChargeLevel REAL NOT NULL CHECK(ChargeLevel BETWEEN 0 AND 100),
 DepartmentID INTEGER NOT NULL REFERENCES Department,IsNew INTEGER NOT NULL CHECK(IsNew IN(0,1))
);
CREATE TABLE RobotAssignment(
 EmployeeID INTEGER REFERENCES Employee,RobotID INTEGER REFERENCES Robot,
 PRIMARY KEY(EmployeeID,RobotID)
);
CREATE TABLE QuarterGrade(
 EmployeeID INTEGER REFERENCES Employee,Year INTEGER NOT NULL,Quarter INTEGER CHECK(Quarter BETWEEN 1 AND 4),
 Grade TEXT NOT NULL CHECK(Grade IN('A','B','C','D','E')),
 PRIMARY KEY(EmployeeID,Year,Quarter)
);
CREATE VIEW EmployeeAnnual AS
SELECT e.*,ROUND((julianday('2026-12-31')-julianday(HireDate))/365.2425,2) AS TenureYears,
 10+SUM(CASE g.Grade WHEN 'A' THEN 2 WHEN 'B' THEN 1 WHEN 'D' THEN -1 WHEN 'E' THEN -2 ELSE 0 END) AS BonusPoints
FROM Employee e JOIN QuarterGrade g ON e.EmployeeID=g.EmployeeID AND g.Year=2026
GROUP BY e.EmployeeID HAVING COUNT(*)=4;
