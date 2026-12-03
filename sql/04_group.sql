USE sql_drill;
-- 5	每个部门各有几个人	
SELECT dept_id,COUNT(*) FROM employees GROUP BY dept_id;
-- 6	每个部门的平均工资，保留一位小数
SELECT dept_id,ROUND(AVG(salary), 1) FROM employees GROUP BY dept_id;
-- 7	平均工资高于 18000 的部门
SELECT dept_id,AVG(salary) FROM employees GROUP BY dept_id HAVING AVG(salary) > 18000;
-- 8	只统计工资 ≥ 12000 的人，算每个部门的人数和平均工资
SELECT dept_id,COUNT(*),AVG(salary) FROM employees WHERE salary >= 12000 GROUP BY  dept_id;

-- 每个部门的名称和人数，一个员工都没有的部门也要列出来，人数显示 0。​
SELECT d.dept_name, COUNT(e.dept_id) FROM departments d LEFT JOIN employees e ON d.dept_id = e.dept_id GROUP BY d.dept_id;