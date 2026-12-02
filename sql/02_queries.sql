-- 单表查询练习答案
-- 文件里只写 SQL 语句，不写 mysql 命令
USE sql_drill;

-- 1. 所有员工的姓名和工资
SELECT name, salary FROM employees;

-- 2. 工资大于 15000 的员工
SELECT name, salary FROM employees WHERE salary > 15000;

-- 3. 研发部里工资低于 20000 的员工
SELECT name FROM employees WHERE dept_id = 1 AND salary < 20000;

-- 4. 所有姓王的员工
SELECT name FROM employees WHERE name LIKE '王%';

-- 5. 没有分配部门的员工
SELECT name FROM employees WHERE dept_id IS NULL;

-- 6. 按工资从高到低
SELECT name, salary FROM employees ORDER BY salary DESC;

-- 7. 工资最高的 3 个人
SELECT name, salary FROM employees ORDER BY salary DESC LIMIT 3;

-- 8. 按部门升序，同部门内工资降序
SELECT name, dept_id, salary FROM employees ORDER BY dept_id, salary DESC;

-- 9. 按工资降序，跳过前 3 个取 3 个
SELECT name, salary FROM employees ORDER BY salary DESC LIMIT 3 OFFSET 3;

-- 10. 入职时间最早的 3 位
SELECT name, hire_date
FROM employees
WHERE hire_date IS NOT NULL
ORDER BY hire_date
LIMIT 3;
