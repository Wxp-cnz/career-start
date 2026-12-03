USE sql_drill;
-- 1	每个员工的姓名和他所属部门的名称
SELECT e.name, d.dept_name
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id;
-- 2	同上，但周九也要出现，部门显示为空
SELECT e.name, d.dept_name
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id;
-- 3	每个部门名称 + 该部门所有员工的姓名，法务部也要出现
SELECT d.dept_name,e.name
FROM departments d
LEFT JOIN employees e ON d.dept_id = e.dept_id;
-- 4	工资高于 15000 的员工，显示姓名、工资、所在城市
SELECT e.name,e.salary,d.city
FROM employees e
INNER JOIN departments d ON e.dept_id = d.dept_id
WHERE e.salary > 15000;

