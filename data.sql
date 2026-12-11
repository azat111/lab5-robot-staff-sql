BEGIN TRANSACTION;
CREATE TABLE Department(
 DepartmentID INTEGER PRIMARY KEY, DepartmentName TEXT NOT NULL UNIQUE,
 HeadEmployeeID INTEGER REFERENCES Employee(EmployeeID) DEFERRABLE INITIALLY DEFERRED,
 ExpertCount INTEGER NOT NULL CHECK(ExpertCount>=0)
);
INSERT INTO "Department" VALUES(1,'Эксплуатация наземных роботов',1,2);
INSERT INTO "Department" VALUES(2,'Разработка систем управления',4,2);
INSERT INTO "Department" VALUES(3,'Интеллектуальный анализ данных',7,1);
CREATE TABLE Employee(
 EmployeeID INTEGER PRIMARY KEY, LastName TEXT NOT NULL, FirstName TEXT NOT NULL,
 Patronymic TEXT NOT NULL, BirthDate TEXT NOT NULL, HireDate TEXT NOT NULL,
 Position TEXT NOT NULL, Level TEXT NOT NULL CHECK(Level IN('junior','middle','senior','lead')),
 SalaryCents INTEGER NOT NULL CHECK(SalaryCents>0), DepartmentID INTEGER NOT NULL REFERENCES Department,
 HasDrivingLicence INTEGER NOT NULL CHECK(HasDrivingLicence IN(0,1)), IsNew INTEGER NOT NULL CHECK(IsNew IN(0,1)), BonusCoefficient REAL NOT NULL DEFAULT 1, IndexedSalaryCents INTEGER NOT NULL DEFAULT 0,
 CHECK(BirthDate<HireDate)
);
INSERT INTO "Employee" VALUES(1,'Ахметов','Ильдар','Ринатович','1982-04-15','2017-05-10','Начальник смены','lead',17000000,1,1,0,1.2,18700000);
INSERT INTO "Employee" VALUES(2,'Белов','Денис','Олегович','1991-08-03','2021-03-01','Инженер эксплуатации','senior',12500000,1,1,0,1.6,15000000);
INSERT INTO "Employee" VALUES(3,'Власова','Анна','Игоревна','2001-10-12','2025-02-14','Техник','junior',6500000,1,0,0,0.5,6500000);
INSERT INTO "Employee" VALUES(4,'Галимов','Тимур','Наилевич','1985-02-19','2018-09-10','Руководитель разработки','lead',21000000,2,1,0,1.8,25200000);
INSERT INTO "Employee" VALUES(5,'Демина','Елена','Сергеевна','1994-06-11','2022-04-20','Разработчик навигации','senior',15500000,2,0,0,1.4,18600000);
INSERT INTO "Employee" VALUES(6,'Егоров','Павел','Андреевич','1999-12-09','2024-01-15','Программист','middle',11000000,2,1,0,1.0,12100000);
INSERT INTO "Employee" VALUES(7,'Жуков','Марат','Фаридович','1988-03-04','2026-01-12','Руководитель анализа','lead',19000000,3,1,1,1.4,22800000);
INSERT INTO "Employee" VALUES(8,'Зайцева','Дарья','Ильинична','2002-05-20','2026-02-02','Аналитик','junior',8000000,3,0,1,0.9,8000000);
INSERT INTO "Employee" VALUES(9,'Исаев','Руслан','Маратович','1996-07-07','2026-02-02','Инженер данных','middle',13500000,3,1,1,1.3,16200000);
CREATE TABLE QuarterGrade(
 EmployeeID INTEGER REFERENCES Employee,Year INTEGER NOT NULL,Quarter INTEGER CHECK(Quarter BETWEEN 1 AND 4),
 Grade TEXT NOT NULL CHECK(Grade IN('A','B','C','D','E')),
 PRIMARY KEY(EmployeeID,Year,Quarter)
);
INSERT INTO "QuarterGrade" VALUES(1,2026,1,'A');
INSERT INTO "QuarterGrade" VALUES(1,2026,2,'B');
INSERT INTO "QuarterGrade" VALUES(1,2026,3,'C');
INSERT INTO "QuarterGrade" VALUES(1,2026,4,'D');
INSERT INTO "QuarterGrade" VALUES(2,2026,1,'A');
INSERT INTO "QuarterGrade" VALUES(2,2026,2,'A');
INSERT INTO "QuarterGrade" VALUES(2,2026,3,'B');
INSERT INTO "QuarterGrade" VALUES(2,2026,4,'B');
INSERT INTO "QuarterGrade" VALUES(3,2026,1,'C');
INSERT INTO "QuarterGrade" VALUES(3,2026,2,'D');
INSERT INTO "QuarterGrade" VALUES(3,2026,3,'E');
INSERT INTO "QuarterGrade" VALUES(3,2026,4,'E');
INSERT INTO "QuarterGrade" VALUES(4,2026,1,'A');
INSERT INTO "QuarterGrade" VALUES(4,2026,2,'A');
INSERT INTO "QuarterGrade" VALUES(4,2026,3,'A');
INSERT INTO "QuarterGrade" VALUES(4,2026,4,'A');
INSERT INTO "QuarterGrade" VALUES(5,2026,1,'A');
INSERT INTO "QuarterGrade" VALUES(5,2026,2,'B');
INSERT INTO "QuarterGrade" VALUES(5,2026,3,'B');
INSERT INTO "QuarterGrade" VALUES(5,2026,4,'C');
INSERT INTO "QuarterGrade" VALUES(6,2026,1,'B');
INSERT INTO "QuarterGrade" VALUES(6,2026,2,'C');
INSERT INTO "QuarterGrade" VALUES(6,2026,3,'C');
INSERT INTO "QuarterGrade" VALUES(6,2026,4,'D');
INSERT INTO "QuarterGrade" VALUES(7,2026,1,'A');
INSERT INTO "QuarterGrade" VALUES(7,2026,2,'B');
INSERT INTO "QuarterGrade" VALUES(7,2026,3,'B');
INSERT INTO "QuarterGrade" VALUES(7,2026,4,'C');
INSERT INTO "QuarterGrade" VALUES(8,2026,1,'C');
INSERT INTO "QuarterGrade" VALUES(8,2026,2,'C');
INSERT INTO "QuarterGrade" VALUES(8,2026,3,'C');
INSERT INTO "QuarterGrade" VALUES(8,2026,4,'D');
INSERT INTO "QuarterGrade" VALUES(9,2026,1,'A');
INSERT INTO "QuarterGrade" VALUES(9,2026,2,'B');
INSERT INTO "QuarterGrade" VALUES(9,2026,3,'C');
INSERT INTO "QuarterGrade" VALUES(9,2026,4,'C');
CREATE TABLE Robot(
 RobotID INTEGER PRIMARY KEY, Model TEXT NOT NULL, SerialNumber TEXT NOT NULL UNIQUE,
 CommissioningDate TEXT NOT NULL, Status INTEGER NOT NULL CHECK(Status IN(0,1)),
 PowerType TEXT NOT NULL, MaxLoad REAL NOT NULL CHECK(MaxLoad>0),MaxSpeed REAL NOT NULL CHECK(MaxSpeed>0),
 ChargeLevel REAL NOT NULL CHECK(ChargeLevel BETWEEN 0 AND 100),
 DepartmentID INTEGER NOT NULL REFERENCES Department,IsNew INTEGER NOT NULL CHECK(IsNew IN(0,1))
);
INSERT INTO "Robot" VALUES(1,'Courier-M','KAI-26101','2021-06-01',1,'Li-ion',90.0,1.8,88.0,1,0);
INSERT INTO "Robot" VALUES(2,'Courier-M','KAI-26102','2021-06-01',1,'Li-ion',90.0,1.8,63.0,1,0);
INSERT INTO "Robot" VALUES(3,'Survey-S','KAI-26103','2022-09-10',1,'LiFePO4',35.0,1.2,74.0,1,0);
INSERT INTO "Robot" VALUES(4,'Research-R','KAI-26104','2023-02-15',1,'Li-ion',60.0,1.5,91.0,2,0);
INSERT INTO "Robot" VALUES(5,'Research-R','KAI-26105','2023-04-01',0,'Li-ion',60.0,1.5,35.0,2,0);
INSERT INTO "Robot" VALUES(6,'Telemetry-T','KAI-26106','2026-02-05',1,'LiFePO4',45.0,1.4,95.0,3,1);
INSERT INTO "Robot" VALUES(7,'Telemetry-T','KAI-26107','2026-02-05',1,'LiFePO4',45.0,1.4,92.0,3,1);
CREATE TABLE RobotAssignment(
 EmployeeID INTEGER REFERENCES Employee,RobotID INTEGER REFERENCES Robot,
 PRIMARY KEY(EmployeeID,RobotID)
);
INSERT INTO "RobotAssignment" VALUES(1,1);
INSERT INTO "RobotAssignment" VALUES(2,2);
INSERT INTO "RobotAssignment" VALUES(3,3);
INSERT INTO "RobotAssignment" VALUES(4,4);
INSERT INTO "RobotAssignment" VALUES(5,5);
INSERT INTO "RobotAssignment" VALUES(6,4);
INSERT INTO "RobotAssignment" VALUES(7,6);
INSERT INTO "RobotAssignment" VALUES(8,7);
CREATE VIEW EmployeeAnnual AS
SELECT e.*,ROUND((julianday('2026-12-31')-julianday(HireDate))/365.2425,2) AS TenureYears,
 10+SUM(CASE g.Grade WHEN 'A' THEN 2 WHEN 'B' THEN 1 WHEN 'D' THEN -1 WHEN 'E' THEN -2 ELSE 0 END) AS BonusPoints
FROM Employee e JOIN QuarterGrade g ON e.EmployeeID=g.EmployeeID AND g.Year=2026
GROUP BY e.EmployeeID HAVING COUNT(*)=4;
COMMIT;