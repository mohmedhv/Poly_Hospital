-- ============================================================================
-- Advanced Databases · Chapter 2 · TP seed schema
-- Advanced querying, PL/pgSQL, triggers, exceptions
-- Auto-loaded by PostgreSQL on FIRST container start (runs after 01_...sql).
-- Reload:  docker compose down -v  &&  docker compose --profile sql up -d
-- ============================================================================

CREATE SCHEMA IF NOT EXISTS hr;

DROP TABLE IF EXISTS hr.salary_audit;
DROP TABLE IF EXISTS hr.assignments;
DROP TABLE IF EXISTS hr.projects;
DROP TABLE IF EXISTS hr.employees;
DROP TABLE IF EXISTS hr.departments;

CREATE TABLE hr.departments (
    dept_id  INT PRIMARY KEY,
    dname    TEXT NOT NULL,
    location TEXT
);

CREATE TABLE hr.employees (
    emp_id     INT PRIMARY KEY,
    name       TEXT           NOT NULL,
    dept_id    INT REFERENCES hr.departments(dept_id),
    salary     NUMERIC(10, 2) NOT NULL CHECK (salary >= 0),
    hire_date  DATE           NOT NULL,
    manager_id INT REFERENCES hr.employees(emp_id)   -- self reference
);

CREATE TABLE hr.projects (
    proj_id INT PRIMARY KEY,
    pname   TEXT NOT NULL,
    dept_id INT REFERENCES hr.departments(dept_id)
);

CREATE TABLE hr.assignments (
    emp_id  INT REFERENCES hr.employees(emp_id),
    proj_id INT REFERENCES hr.projects(proj_id),
    hours   NUMERIC(5, 1) NOT NULL,
    PRIMARY KEY (emp_id, proj_id)
);

-- Audit table populated by the trigger built in the TP
CREATE TABLE hr.salary_audit (
    audit_id   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    emp_id     INT,
    old_sal    NUMERIC(10, 2),
    new_sal    NUMERIC(10, 2),
    changed_at TIMESTAMPTZ DEFAULT now()
);

INSERT INTO hr.departments (dept_id, dname, location) VALUES
    (10, 'Engineering', 'Constantine'),
    (20, 'Sales',       'Algiers'),
    (30, 'Marketing',   'Oran'),
    (40, 'Research',    'Constantine');

INSERT INTO hr.employees (emp_id, name, dept_id, salary, hire_date, manager_id) VALUES
    (1,  'Amina',   10,  9500.00, DATE '2019-03-01', NULL),
    (2,  'Karim',   10,  7200.00, DATE '2020-06-15', 1),
    (3,  'Lina',    10,  6800.00, DATE '2021-01-20', 1),
    (4,  'Sofiane', 10,  5100.00, DATE '2022-09-10', 2),
    (5,  'Yasmine', 20,  8800.00, DATE '2018-11-05', NULL),
    (6,  'Mehdi',   20,  6200.00, DATE '2020-02-17', 5),
    (7,  'Nour',    20,  5400.00, DATE '2021-07-30', 5),
    (8,  'Rania',   30,  7000.00, DATE '2019-05-22', NULL),
    (9,  'Bilal',   30,  4800.00, DATE '2022-03-14', 8),
    (10, 'Sara',    40, 10200.00, DATE '2017-08-01', NULL),
    (11, 'Walid',   40,  8100.00, DATE '2019-12-11', 10),
    (12, 'Imene',   40,  6500.00, DATE '2021-10-03', 10);

INSERT INTO hr.projects (proj_id, pname, dept_id) VALUES
    (100, 'Platform',  10),
    (101, 'Mobile App',10),
    (102, 'Campaign Q1',30),
    (103, 'Data Lake', 40);

INSERT INTO hr.assignments (emp_id, proj_id, hours) VALUES
    (1, 100, 120.0), (2, 100, 90.0), (3, 101, 150.0), (4, 101, 60.0),
    (2, 101, 40.0),  (8, 102, 110.0), (9, 102, 80.0),
    (10, 103, 200.0),(11, 103, 130.0),(12, 103, 95.0);

SELECT 'Chapter 2 lab schema loaded: '
       || (SELECT count(*) FROM hr.employees) || ' employees in '
       || (SELECT count(*) FROM hr.departments) || ' departments' AS status;
