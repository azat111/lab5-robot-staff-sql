-- Задание 6_1
SELECT e.EmployeeID,a.RobotID,e.LastName||' '||e.FirstName||' '||e.Patronymic AS FullName,e.TenureYears FROM EmployeeAnnual e LEFT JOIN RobotAssignment a USING(EmployeeID) ORDER BY e.EmployeeID,a.RobotID;

-- Задание 6_2
SELECT EmployeeID,LastName||' '||FirstName||' '||Patronymic AS FullName,TenureYears FROM EmployeeAnnual ORDER BY EmployeeID LIMIT 3;

-- Задание 6_3
SELECT * FROM Robot ORDER BY RobotID;

-- Задание 6_4
SELECT DISTINCT EmployeeID FROM QuarterGrade WHERE Year=2026 AND Grade IN('D','E') ORDER BY EmployeeID;

-- Задание 6_5
SELECT ROUND(AVG(SalaryCents)/100.0,2) AS AverageSalaryRUB FROM Employee;

-- Задание 6_6
SELECT d.DepartmentName,COUNT(e.EmployeeID) AS Employees FROM Department d LEFT JOIN Employee e USING(DepartmentID) GROUP BY d.DepartmentID HAVING COUNT(e.EmployeeID)=(SELECT MIN(n) FROM(SELECT COUNT(*) n FROM Employee GROUP BY DepartmentID));

-- Задание 6_7
SELECT 'employee' AS Entity,EmployeeID AS ID FROM Employee WHERE IsNew=1 UNION ALL SELECT 'robot',RobotID FROM Robot WHERE IsNew=1;

-- Задание 6_8
SELECT EmployeeID,LastName,BonusCoefficient FROM Employee ORDER BY EmployeeID;

-- Задание a
SELECT LastName,SalaryCents/100.0 AS SalaryRUB FROM Employee WHERE SalaryCents=(SELECT MAX(SalaryCents) FROM Employee);

-- Задание b
SELECT LastName FROM Employee ORDER BY LastName COLLATE RUSSIAN DESC,EmployeeID;

-- Задание c
SELECT Level,MAX(TenureYears) AS MaxTenureYears FROM EmployeeAnnual GROUP BY Level ORDER BY Level;

-- Задание d
SELECT e.LastName,d.DepartmentName FROM Employee e JOIN Department d USING(DepartmentID) ORDER BY e.EmployeeID;

-- Задание e
SELECT d.DepartmentName,ROUND(SUM(e.SalaryCents*e.BonusCoefficient)/100.0,2) AS BonusRUB FROM Department d JOIN Employee e USING(DepartmentID) GROUP BY d.DepartmentID HAVING SUM(e.SalaryCents*e.BonusCoefficient)=(SELECT MAX(total) FROM(SELECT SUM(SalaryCents*BonusCoefficient) AS total FROM Employee GROUP BY DepartmentID));

-- f. Индексация
UPDATE Employee SET IndexedSalaryCents=CAST(ROUND(SalaryCents*CASE WHEN BonusCoefficient>1.2 THEN 1.2 WHEN BonusCoefficient>=1.0 THEN 1.1 ELSE 1.0 END) AS INTEGER);

-- g. Сводный отчёт

WITH GradeCounts AS(
 SELECT EmployeeID,SUM(Grade='A') AS GradesA,SUM(Grade='B') AS GradesB,SUM(Grade='C') AS GradesC,SUM(Grade='D') AS GradesD,SUM(Grade='E') AS GradesE
 FROM QuarterGrade WHERE Year=2026 GROUP BY EmployeeID
), Totals AS(
 SELECT d.DepartmentName,head.LastName AS HeadLastName,COUNT(*) AS Employees,
 ROUND(AVG(e.TenureYears),2) AS MeanTenureYears,
 ROUND(AVG(e.SalaryCents)/100.0,2) AS MeanSalaryBeforeRUB,
 ROUND(AVG(e.IndexedSalaryCents)/100.0,2) AS MeanSalaryAfterRUB,
 SUM(e.Level='junior') AS Junior,SUM(e.Level='middle') AS Middle,SUM(e.Level='senior') AS Senior,SUM(e.Level='lead') AS Lead,
 SUM(e.SalaryCents)/100.0 AS PayrollBeforeRUB,SUM(e.IndexedSalaryCents)/100.0 AS PayrollAfterRUB,
 SUM(g.GradesA) AS GradesA,SUM(g.GradesB) AS GradesB,SUM(g.GradesC) AS GradesC,SUM(g.GradesD) AS GradesD,SUM(g.GradesE) AS GradesE,
 ROUND(AVG(e.BonusCoefficient),4) AS MeanBonusCoefficient,
 ROUND(SUM(e.SalaryCents*e.BonusCoefficient)/100.0,2) AS TotalBonusRUB
 FROM EmployeeAnnual e JOIN Department d USING(DepartmentID) JOIN Employee head ON head.EmployeeID=d.HeadEmployeeID JOIN GradeCounts g ON g.EmployeeID=e.EmployeeID
 GROUP BY d.DepartmentID
)
SELECT *,ROUND(12*PayrollBeforeRUB+TotalBonusRUB,2) AS AnnualBeforeRUB,
 ROUND(12*PayrollAfterRUB+TotalBonusRUB,2) AS AnnualAfterRUB,
 ROUND(100.0*(12*PayrollBeforeRUB+TotalBonusRUB)/(12*PayrollAfterRUB+TotalBonusRUB),3) AS BeforeToAfterPercent,
 ROUND(100.0*((12*PayrollAfterRUB+TotalBonusRUB)/(12*PayrollBeforeRUB+TotalBonusRUB)-1),3) AS GrowthPercent
FROM Totals ORDER BY DepartmentName
;