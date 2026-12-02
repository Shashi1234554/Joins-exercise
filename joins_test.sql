CREATE DATABASE IF NOT EXISTS join_practice;
USE join_practice;
CREATE TABLE departments (
department_id INT PRIMARY KEY,
department_name VARCHAR(50),
location VARCHAR(50)
);
CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(50),
    department_id INT,
    salary DECIMAL(10,2),
    manager_id INT,

    FOREIGN KEY (department_id)
    REFERENCES departments(department_id),

    FOREIGN KEY (manager_id)
    REFERENCES employees(employee_id)
);
INSERT INTO departments (department_id, department_name, location) VALUES
(10, 'IT', 'Noida'),
(20, 'HR', 'Delhi'),
(30, 'Sales', 'Noida'),
(40, 'Finance', 'Delhi'),
(50, 'Marketing', 'Gurugram');

INSERT INTO employees (employee_id, employee_name, department_id, salary, manager_id) VALUES
(101, 'Amit', 10, 65000, NULL),
(102, 'Neha', 10, 50000, 101),
(103, 'Ravi', 20, 45000, NULL),
(104, 'Priya', 20, 55000, 103),
(105, 'Karan', 30, 40000, NULL),
(106, 'Simran', NULL, 35000, 101),
(107, 'Anjali', 10, 65000, 101),
(108, 'Vikram', NULL, 42000, NULL);
USE join_practice;

DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS departments;

-- 01. HR wants employees who belong to a department. Display their names and department names.
select employees.employee_name,departments.department_name
from employees
inner join  departments
on employees.department_id=departments.department_id;

-- 02. HR wants every employee, including those without a department.
select employees.employee_name,departments.department_name
from employees
left join  departments
on employees.department_id=departments.department_id;

-- 03. Management wants every department, including empty departments, with employee names.
select employees.employee_name,departments.department_name
from employees
right join  departments
on employees.department_id=departments.department_id;

-- 04. Find employees who have not been assigned any department.
select employees.employee_name,departments.department_name
from employees
left join  departments
on employees.department_id=departments.department_id
where departments.department_name IS NULL;

-- 05. Find departments that have no employees.
select departments.department_name
from employees
right join  departments
on employees.department_id=departments.department_id
where employees.employee_name IS NULL;

-- 06. Find employees working in Noida-based departments.
select employees.employee_name,departments.department_name
from employees
inner join departments
on employees.department_id=departments.department_id
where departments.location='Noida';

-- 07. Find IT employees earning more than 55,000.
select employees.employee_name,departments.department_name
from employees
inner join departments
on employees.department_id=departments.department_id
where employees.salary>55000;

-- 08. Show employee names, department names and salaries, highest salary first.
select employees.employee_name,employees.salary,departments.department_name
from employees
inner join departments
on employees.department_id=departments.department_id
order by employees.salary DESC;

-- 09. Display every possible employee-department pairing for a planning exercise.
select employees.employee_name,departments.department_name
from employees
cross join departments;


-- 10. Show all employees and departments, including unmatched records on both sides.
select employees.employee_name,departments.department_name
from employees
left join departments
on employees.department_id=departments.department_id
union
select employees.employee_name,departments.department_name
from employees
right join departments
on employees.department_id=departments.department_id;

-- 11. Count employees in each department, including empty departments.
select departments.department_name,Count(employee_id) AS total_employee
from employees
right join departments
on employees.department_id=departments.department_id
group by departments.department_name;

-- 12. Calculate each department’s total salary expense, showing zero for empty departments.
select departments.department_name,coalesce(SUM(salary),0)AS Total_salary
from employees
right join departments
on employees.department_id=departments.department_id
group by departments.department_name;

-- 13. Find departments with at least two employees.
select departments.department_name ,Count(employee_id)
from employees
inner join departments
on employees.department_id=departments.department_id
group by departments.department_name
having count(employee_id)>=2;

-- 14. Find the average salary for each department with employees.
select departments.department_name ,AVG(salary)
from employees
inner join departments
on employees.department_id=departments.department_id
group by departments.department_name;

-- 15. Find the highest-paid employee(s) in each department, including ties.
SELECT 
    d.department_name,
    e.employee_name,
    e.salary
FROM employees e
INNER JOIN departments d
ON e.department_id = d.department_id
WHERE e.salary = (
    SELECT MAX(e2.salary)
    FROM employees e2
    WHERE e2.department_id = e.department_id
);

-- 16 16. Find employees earning more than their department average.
SELECT 
    e.employee_name,
    d.department_name,
    e.salary
FROM employees e
INNER JOIN departments d
ON e.department_id = d.department_id
WHERE e.salary > (
    SELECT AVG(e2.salary)
    FROM employees e2
    WHERE e2.department_id = e.department_id
);

-- 17. Display every employee with their manager name, including employees without a manager.
SELECT
    e.employee_name AS Employee,
    m.employee_name AS Manager
FROM employees e
LEFT JOIN employees m
ON e.manager_id = m.employee_id;

-- 18. Find pairs of employees working in the same department without duplicate or reversed pairs.
SELECT
    e1.employee_name AS Employee_1,
    e2.employee_name AS Employee_2,
    e1.department_id
FROM employees e1
INNER JOIN employees e2
ON e1.department_id = e2.department_id
AND e1.employee_id < e2.employee_id;

-- 19. Show all departments and only employees earning over 50,000, retaining departments with no qualifying employee.
SELECT
    d.department_name,
    e.employee_name,
    e.salary
FROM departments d
LEFT JOIN employees e
ON d.department_id = e.department_id
AND e.salary > 50000;


-- 20. Find managers with at least two direct reports.
SELECT
    m.employee_name AS Manager,
    COUNT(e.employee_id) AS Total_Reports
FROM employees e
INNER JOIN employees m
ON e.manager_id = m.employee_id
GROUP BY m.employee_id, m.employee_name
HAVING COUNT(e.employee_id) >= 2;