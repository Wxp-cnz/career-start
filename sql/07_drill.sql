-- SQL 综合练习 20 题
-- 题目基于 sql_drill 库的 departments 与 employees 两张表
-- 在每题 "-- 答案：" 下方写 SQL，全部写完后一次性执行：
--   mysql -u root -h 127.0.0.1 --default-character-set=utf8mb4 < sql/07_drill.sql
-- USE sql_drill;

-- CREATE TABLE departments (
--     dept_id   INT PRIMARY KEY,
--     dept_name VARCHAR(20) NOT NULL,
--     city      VARCHAR(20)
-- );

-- CREATE TABLE employees (
--     emp_id    INT PRIMARY KEY,
--     name      VARCHAR(20) NOT NULL,
--     dept_id   INT,
--     salary    INT,
--     hire_date DATE
-- );

-- INSERT INTO departments VALUES
--     (1, '研发部', '北京'),
--     (2, '市场部', '上海'),
--     (3, '财务部', '北京'),
--     (4, '人事部', '广州'),
--     (5, '法务部', '深圳');

-- INSERT INTO employees VALUES
--     (1,  '张三', 1,    18000, '2020-03-15'),
--     (2,  '李四', 1,    22000, '2019-07-01'),
--     (3,  '王五', 2,    12000, '2021-09-10'),
--     (4,  '赵六', 2,     9500, '2022-01-05'),
--     (5,  '钱七', 3,    15000, '2018-11-20'),
--     (6,  '孙八', 1,    30000, '2017-05-08'),
--     (7,  '周九', NULL,  8000, '2023-02-14'),
--     (8,  '吴十', 4,    11000, NULL),
--     (9,  '郑一', 3,    13500, '2021-06-30'),
--     (10, '王二', 2,    22000, '2020-12-01');

-- SELECT '建库完成' AS 状态,
--        (SELECT COUNT(*) FROM departments) AS 部门数,
--        (SELECT COUNT(*) FROM employees) AS 员工数;

USE sql_drill;

-- ==================== 一、单表筛选 ====================

-- 1. 查出工资低于 12000 的员工姓名和工资（预期 3 行）
-- 答案：
SELECT name,salary
FROM employees e
WHERE salary < 12000;

-- 2. 查出姓名中含"王"的员工姓名（预期 2 行）
-- 答案：
SELECT name
FROM employees e
WHERE name LIKE '%王%'; 
-- LIKE前有对应列

-- 3. 查出工资在 10000 到 15000 之间（含两端）的员工姓名和工资（预期 4 行）
-- 答案：
SELECT name,salary
FROM employees e
WHERE salary>=10000 AND salary<=15000;

-- 4. 查出没有入职日期的员工姓名（预期 1 行）
-- 答案：
SELECT name
FROM employees e
WHERE hire_date IS NULL;

-- ==================== 二、排序与限制 ====================

-- 5. 按工资从高到低排列，工资相同时按姓名升序，取前 5 行（预期 5 行）
-- 答案：
SELECT name
FROM employees e
ORDER BY salary DESC,name ASC
LIMIT 5;
-- 6. 按入职日期从早到晚排列，跳过前 4 位，取接下来的 3 位。
--    没有入职日期的人不参与（预期 3 行）
-- 答案：
SELECT name
FROM employees e
WHERE hire_date IS NOT NULL
ORDER BY hire_date
LIMIT 3 OFFSET 4;
-- 7. 查出工资最高的 3 个不同工资值（预期 3 行：30000、22000、18000）
-- 答案：
-- 要求不同先去重
SELECT DISTINCT salary
FROM employees e
ORDER BY salary DESC
LIMIT 3;

-- ==================== 三、多表连接 ====================

-- 8. 查出每个员工的姓名和他所属的部门名，没有部门的员工也要出现（预期 10 行）
-- 答案：
SELECT e.name,d.dept_name
FROM employees e 
LEFT JOIN departments d
ON e.dept_id = d.dept_id;
-- 9. 查出每个部门的名称和人数，一个员工都没有的部门也要出现且人数为 0（预期 5 行）
-- 答案：
SELECT dept_name,COUNT(e.emp_id) AS 员工总数
FROM departments d
LEFT JOIN employees e
ON d.dept_id = e.dept_id
GROUP BY d.dept_id;

-- 10. 查出在北京的部门里工作的员工姓名和部门名（预期 5 行）
-- 答案：
SELECT e.name,d.dept_name
FROM employees e
JOIN departments d
ON e.dept_id = d.dept_id
WHERE d.city = '北京';
-- 11. 查出一个员工都没有的部门的名称和城市（预期 1 行：法务部、深圳）
-- 答案：
SELECT d.dept_name,d.city
FROM departments d
left join employees e
ON d.dept_id = e.dept_id
WHERE e.emp_id IS  NULL;
-- ==================== 四、分组聚合 ====================

-- 12. 查出每个部门的平均工资，保留 2 位小数（预期 5 行，含 dept_id 为 NULL 的一组）
-- 答案：
SELECT e.dept_id, ROUND(AVG(e.salary), 2) AS avg_salary
FROM employees e
GROUP BY e.dept_id;
-- 13. 查出员工数大于 2 的部门编号和人数（预期 2 行）
-- 答案：
SELECT e.dept_id, COUNT(*) AS cnt
FROM employees e
GROUP BY e.dept_id
HAVING COUNT(*) > 2;
-- 14. 查出每个部门的最高工资和最低工资（预期 5 行）
-- 答案：
SELECT e.dept_id, MAX(e.salary) AS max_sal, MIN(e.salary) AS min_sal
FROM employees e
GROUP BY e.dept_id;
-- 15. 查出全公司的员工总数、工资总和、平均工资（一行结果，预期 3 个数字）
-- 答案：
SELECT COUNT(*) AS total_cnt, SUM(salary) AS sum_sal, ROUND(AVG(salary),2) AS avg_sal
FROM employees;
-- 16. 按城市统计员工人数，没有部门的人归到 NULL 城市（预期 4 行）
-- 答案：
SELECT d.city, COUNT(e.emp_id) AS cnt
FROM employees e
LEFT JOIN departments d ON e.dept_id = d.dept_id
GROUP BY d.city;
-- ==================== 五、窗口函数与子查询 ====================

-- 17. 查出每个员工的姓名、工资、全公司平均工资、以及他的工资减去平均工资的差值
--     平均工资保留 2 位小数，差值保留 2 位小数（预期 10 行）
-- 答案：
SELECT
    name,
    salary,
    ROUND(AVG(salary) OVER (), 2) AS company_avg,
    ROUND(salary - AVG(salary) OVER (), 2) AS diff
FROM employees;
-- 18. 查出每个部门工资排名前 2 的员工姓名、部门名和工资（预期 7 行）
-- 答案：
SELECT name, dept_name, salary
FROM (
    SELECT
        e.name, d.dept_name, e.salary,
        RANK() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS rk
    FROM employees e
    JOIN departments d ON e.dept_id = d.dept_id
) t
WHERE t.rk <= 2;
-- 19. 查出工资高于本部门平均工资的员工姓名、工资和本部门平均工资（预期 3 行）
-- 答案：
SELECT name, salary, dept_avg
FROM (
    SELECT
        name, salary,
        AVG(salary) OVER (PARTITION BY dept_id) AS dept_avg
    FROM employees
) t
WHERE t.salary > t.dept_avg;
-- 20. 查出每个部门的名称、人数，以及该部门工资最高者的姓名（预期 4 行，不含无人部门）
-- 答案：
WITH base AS (
    SELECT e.name, e.salary, d.dept_name,
           ROW_NUMBER() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS rk,
           COUNT(*)     OVER (PARTITION BY e.dept_id) AS cnt
    FROM employees e
    JOIN departments d ON e.dept_id = d.dept_id
)
SELECT dept_name, cnt, name AS top_name
FROM base
WHERE rk = 1;
