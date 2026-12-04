USE sql_drill;
-- 1	每个员工的姓名、工资，以及他所在部门的平均工资
SELECT e.name,e.salary,
AVG(e.salary) over(PARTITION BY e.dept_id) AS '平均工资'
FROM employees e;
-- 2	每个部门内部按工资从高到低排名，显示姓名、部门、工资、名次
SELECT e.name,e.salary,d.dept_name,
RANK() over(PARTITION BY e.dept_id ORDER BY salary DESC) AS '名次'
FROM employees e JOIN departments d ON e.dept_id = d.dept_id;
-- 3	按入职时间从早到晚，显示姓名、工资、以及累计工资
SELECT e.name,e.salary,
SUM(e.salary) over(ORDER BY e.hire_date,e.emp_id) AS '累计工资'
FROM employees e
WHERE e.hire_date IS NOT NULL;
-- 查出每个部门工资最高的那个人的姓名、部门和工资。
SELECT t.name,t.dept_name,t.salary
FROM(
    SELECT e.name,d.dept_name,e.salary,
    RANK() OVER(PARTITION BY e.dept_id ORDER BY e.salary DESC) AS `名次`
    FROM employees e JOIN departments d ON e.dept_id = d.dept_id 

) t
WHERE t.`名次` = 1;