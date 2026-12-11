"""SQLite: сотрудники испытательного центра наземных роботов.
Все кадровые и денежные сведения вымышлены. Расчётная дата 31.12.2026.
"""
from pathlib import Path
import sqlite3,json,csv
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
ROOT=Path(__file__).resolve().parent
QUERIES={
 '6_1':"""SELECT e.EmployeeID,a.RobotID,e.LastName||' '||e.FirstName||' '||e.Patronymic AS FullName,e.TenureYears FROM EmployeeAnnual e LEFT JOIN RobotAssignment a USING(EmployeeID) ORDER BY e.EmployeeID,a.RobotID""",
 '6_2':"""SELECT EmployeeID,LastName||' '||FirstName||' '||Patronymic AS FullName,TenureYears FROM EmployeeAnnual ORDER BY EmployeeID LIMIT 3""",
 '6_3':'SELECT * FROM Robot ORDER BY RobotID',
 '6_4':"SELECT DISTINCT EmployeeID FROM QuarterGrade WHERE Year=2026 AND Grade IN('D','E') ORDER BY EmployeeID",
 '6_5':'SELECT ROUND(AVG(SalaryCents)/100.0,2) AS AverageSalaryRUB FROM Employee',
 '6_6':"SELECT d.DepartmentName,COUNT(e.EmployeeID) AS Employees FROM Department d LEFT JOIN Employee e USING(DepartmentID) GROUP BY d.DepartmentID HAVING COUNT(e.EmployeeID)=(SELECT MIN(n) FROM(SELECT COUNT(*) n FROM Employee GROUP BY DepartmentID))",
 '6_7':"SELECT 'employee' AS Entity,EmployeeID AS ID FROM Employee WHERE IsNew=1 UNION ALL SELECT 'robot',RobotID FROM Robot WHERE IsNew=1",
 '6_8':'SELECT EmployeeID,LastName,BonusCoefficient FROM Employee ORDER BY EmployeeID',
 'a':'SELECT LastName,SalaryCents/100.0 AS SalaryRUB FROM Employee WHERE SalaryCents=(SELECT MAX(SalaryCents) FROM Employee)',
 'b':'SELECT LastName FROM Employee ORDER BY LastName COLLATE RUSSIAN DESC,EmployeeID',
 'c':'SELECT Level,MAX(TenureYears) AS MaxTenureYears FROM EmployeeAnnual GROUP BY Level ORDER BY Level',
 'd':'SELECT e.LastName,d.DepartmentName FROM Employee e JOIN Department d USING(DepartmentID) ORDER BY e.EmployeeID',
 'e':"SELECT d.DepartmentName,ROUND(SUM(e.SalaryCents*e.BonusCoefficient)/100.0,2) AS BonusRUB FROM Department d JOIN Employee e USING(DepartmentID) GROUP BY d.DepartmentID HAVING SUM(e.SalaryCents*e.BonusCoefficient)=(SELECT MAX(total) FROM(SELECT SUM(SalaryCents*BonusCoefficient) AS total FROM Employee GROUP BY DepartmentID))",
}
REPORT_SQL="""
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
"""
def russian_key(text):
    alphabet=' абвгдеёжзийклмнопрстуфхцчшщъыьэюя'
    return tuple(alphabet.find(c) if c in alphabet else ord(c)+100 for c in text.casefold())
def open_database(path):
    conn=sqlite3.connect(path);conn.row_factory=sqlite3.Row
    conn.execute('PRAGMA foreign_keys=ON')
    conn.create_collation('RUSSIAN',lambda a,b:(russian_key(a)>russian_key(b))-(russian_key(a)<russian_key(b)))
    return conn
def build():
    p=ROOT/'results'/'robot_staff.sqlite'
    if p.exists():p.unlink() # Пересоздаётся только выходная БД этой работы.
    c=open_database(p);c.executescript((ROOT/'schema.sql').read_text(encoding='utf-8'))
    c.execute('BEGIN')
    c.executemany('INSERT INTO Department VALUES(?,?,?,?)',[(1,'Эксплуатация наземных роботов',1,2),(2,'Разработка систем управления',4,2)])
    employees=[
      (1,'Ахметов','Ильдар','Ринатович','1982-04-15','2017-05-10','Начальник смены','lead',17000000,1,1,0),
      (2,'Белов','Денис','Олегович','1991-08-03','2021-03-01','Инженер эксплуатации','senior',12500000,1,1,0),
      (3,'Власова','Анна','Игоревна','2001-10-12','2025-02-14','Техник','junior',6500000,1,0,0),
      (4,'Галимов','Тимур','Наилевич','1985-02-19','2018-09-10','Руководитель разработки','lead',21000000,2,1,0),
      (5,'Демина','Елена','Сергеевна','1994-06-11','2022-04-20','Разработчик навигации','senior',15500000,2,0,0),
      (6,'Егоров','Павел','Андреевич','1999-12-09','2024-01-15','Программист','middle',11000000,2,1,0),
      (7,'Жуков','Марат','Фаридович','1988-03-04','2026-01-12','Руководитель анализа','lead',19000000,3,1,1),
      (8,'Зайцева','Дарья','Ильинична','2002-05-20','2026-02-02','Аналитик','junior',8000000,3,0,1),
      (9,'Исаев','Руслан','Маратович','1996-07-07','2026-02-02','Инженер данных','middle',13500000,3,1,1)]
    c.execute('INSERT INTO Department VALUES(3,?,?,?)',('Интеллектуальный анализ данных',7,1))
    c.executemany('INSERT INTO Employee VALUES('+','.join('?'*12)+')',employees)
    robots=[(1,'Courier-M','KAI-26101','2021-06-01',1,'Li-ion',90,1.8,88,1,0),(2,'Courier-M','KAI-26102','2021-06-01',1,'Li-ion',90,1.8,63,1,0),
      (3,'Survey-S','KAI-26103','2022-09-10',1,'LiFePO4',35,1.2,74,1,0),(4,'Research-R','KAI-26104','2023-02-15',1,'Li-ion',60,1.5,91,2,0),
      (5,'Research-R','KAI-26105','2023-04-01',0,'Li-ion',60,1.5,35,2,0),(6,'Telemetry-T','KAI-26106','2026-02-05',1,'LiFePO4',45,1.4,95,3,1),
      (7,'Telemetry-T','KAI-26107','2026-02-05',1,'LiFePO4',45,1.4,92,3,1)]
    c.executemany('INSERT INTO Robot VALUES('+','.join('?'*11)+')',robots)
    c.executemany('INSERT INTO RobotAssignment VALUES(?,?)',[(1,1),(2,2),(3,3),(4,4),(5,5),(6,4),(7,6),(8,7)])
    grades=['ABCD','AABB','CDEE','AAAA','ABBC','BCCD','ABBC','CCCD','ABCC']
    c.executemany('INSERT INTO QuarterGrade VALUES(?,?,?,?)',[(i,2026,q,g) for i,s in enumerate(grades,1) for q,g in enumerate(s,1)])
    c.commit()
    c.execute('ALTER TABLE Employee ADD COLUMN BonusCoefficient REAL NOT NULL DEFAULT 1')
    c.execute('ALTER TABLE Employee ADD COLUMN IndexedSalaryCents INTEGER NOT NULL DEFAULT 0')
    c.execute('UPDATE Employee SET BonusCoefficient=(SELECT BonusPoints/10.0 FROM EmployeeAnnual a WHERE a.EmployeeID=Employee.EmployeeID)')
    indexing="UPDATE Employee SET IndexedSalaryCents=CAST(ROUND(SalaryCents*CASE WHEN BonusCoefficient>1.2 THEN 1.2 WHEN BonusCoefficient>=1.0 THEN 1.1 ELSE 1.0 END) AS INTEGER)"
    c.execute(indexing);c.commit()
    (ROOT/'queries.sql').write_text('\n\n'.join('-- Задание '+k+'\n'+q+';' for k,q in QUERIES.items())+'\n\n-- f. Индексация\n'+indexing+';\n\n-- g. Сводный отчёт\n'+REPORT_SQL+';',encoding='utf-8')
    results={}
    for key,query in {**QUERIES,'f':'SELECT EmployeeID,LastName,SalaryCents/100.0 AS BeforeRUB,BonusCoefficient,IndexedSalaryCents/100.0 AS AfterRUB FROM Employee ORDER BY EmployeeID','g':REPORT_SQL}.items():
        rows=[dict(r) for r in c.execute(query)];results[key]=rows
        with (ROOT/'results'/f'query_{key}.csv').open('w',encoding='utf-8-sig',newline='') as f:
            writer=csv.DictWriter(f,fieldnames=list(rows[0]));writer.writeheader();writer.writerows(rows)
    assert not c.execute('PRAGMA foreign_key_check').fetchall()
    assert c.execute('PRAGMA integrity_check').fetchone()[0]=='ok'
    assert c.execute('SELECT BonusCoefficient FROM Employee WHERE EmployeeID=1').fetchone()[0]==1.2
    assert all(r['GradesA']+r['GradesB']+r['GradesC']+r['GradesD']+r['GradesE']==r['Employees']*4 for r in results['g'])
    (ROOT/'results'/'all_results.json').write_text(json.dumps(results,ensure_ascii=False,indent=2),encoding='utf-8')
    (ROOT/'data.sql').write_text('\n'.join(c.iterdump()),encoding='utf-8')
    fig,ax=plt.subplots(figsize=(9,4));x=range(len(results['g']));labels=[r['DepartmentName'].replace(' ','\n',1) for r in results['g']]
    ax.bar([i-.18 for i in x],[r['AnnualBeforeRUB']/1e6 for r in results['g']],width=.36,label='До индексации',color='#326b8b')
    ax.bar([i+.18 for i in x],[r['AnnualAfterRUB']/1e6 for r in results['g']],width=.36,label='После индексации',color='#d58c3c')
    ax.set_xticks(list(x),labels,fontsize=9);ax.set_ylabel('Годовые выплаты с премией, млн руб.');ax.legend();plt.tight_layout();fig.savefig(ROOT/'figures'/'annual_payments.png',dpi=160);plt.close()
    print(json.dumps({'employees':len(employees),'robots':len(robots),'grades':36,'integrity':'ok','department_report':results['g']},ensure_ascii=False,indent=2));c.close();return results
if __name__=='__main__':build()
