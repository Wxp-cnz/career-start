USE sql_drill;
-- 5	每个部门工资最低的那个人
SELECT t.name,t.dept_name,t.salary
FROM(
    SELECT e.name,d.dept_name,e.salary,
    ROW_NUMBER() OVER(PARTITION BY e.dept_id ORDER BY e.salary ASC) AS `名次`
    FROM employees e JOIN departments d ON e.dept_id = d.dept_id 

) t
WHERE t.`名次` = 1;
-- 6	工资高于全公司平均工资的员工，显示姓名和工资
SELECT name,salary FROM employees
WHERE salary >(
    SELECT AVG(salary) FROM employees
);
-- 7	用 CTE 重写第 5 题
WITH ranked AS(
    SELECT e.name,d.dept_name,e.salary,
    RANK() OVER(PARTITION BY e.dept_id ORDER BY e.salary ASC) AS `名次`
    FROM employees e JOIN departments d ON e.dept_id = d.dept_id
)
SELECT name,dept_name,salary 
FROM ranked WHERE `名次` = 1;
-- 8	找出一个员工都没有的部门
SELECT d.dept_name 
FROM departments d
WHERE NOT EXISTS(
    SELECT 1 FROM employees e
    WHERE e.dept_id = d.dept_id
);