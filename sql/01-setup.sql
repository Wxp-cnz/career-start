-- 建练习库与示例数据
-- 执行：mysql -u root -h 127.0.0.1 --default-character-set=utf8mb4 < sql/01-setup.sql

DROP DATABASE IF EXISTS sql_drill;
CREATE DATABASE sql_drill CHARACTER SET utf8mb4;
USE sql_drill;

CREATE TABLE departments (
    dept_id   INT PRIMARY KEY,
    dept_name VARCHAR(20) NOT NULL,
    city      VARCHAR(20)
);

CREATE TABLE employees (
    emp_id    INT PRIMARY KEY,
    name      VARCHAR(20) NOT NULL,
    dept_id   INT,
    salary    INT,
    hire_date DATE
);

INSERT INTO departments VALUES
    (1, '研发部', '北京'),
    (2, '市场部', '上海'),
    (3, '财务部', '北京'),
    (4, '人事部', '广州'),
    (5, '法务部', '深圳');

INSERT INTO employees VALUES
    (1,  '张三', 1,    18000, '2020-03-15'),
    (2,  '李四', 1,    22000, '2019-07-01'),
    (3,  '王五', 2,    12000, '2021-09-10'),
    (4,  '赵六', 2,     9500, '2022-01-05'),
    (5,  '钱七', 3,    15000, '2018-11-20'),
    (6,  '孙八', 1,    30000, '2017-05-08'),
    (7,  '周九', NULL,  8000, '2023-02-14'),
    (8,  '吴十', 4,    11000, NULL),
    (9,  '郑一', 3,    13500, '2021-06-30'),
    (10, '王二', 2,    22000, '2020-12-01');

SELECT '建库完成' AS 状态,
       (SELECT COUNT(*) FROM departments) AS 部门数,
       (SELECT COUNT(*) FROM employees) AS 员工数;
