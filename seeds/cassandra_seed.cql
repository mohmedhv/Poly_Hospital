-- ============================================================================
-- Advanced Databases · Chapter 4 · Cassandra seed
-- Load:  docker exec -i advdb-cassandra cqlsh < cassandra_seed.cql
-- (Cassandra can take ~60s after start before it accepts connections.)
-- ============================================================================
CREATE KEYSPACE IF NOT EXISTS company
  WITH replication = {'class':'SimpleStrategy','replication_factor':1};

USE company;

-- Table designed query-first: "give me the employees of a department".
DROP TABLE IF EXISTS emp_by_dept;
CREATE TABLE emp_by_dept (
    dept    text,
    emp_id  int,
    name    text,
    salary  int,
    PRIMARY KEY (dept, emp_id)   -- partition key = dept, clustering = emp_id
);

INSERT INTO emp_by_dept (dept, emp_id, name, salary) VALUES ('Engineering', 1, 'Amina', 9500);
INSERT INTO emp_by_dept (dept, emp_id, name, salary) VALUES ('Engineering', 2, 'Karim', 7200);
INSERT INTO emp_by_dept (dept, emp_id, name, salary) VALUES ('Sales',       5, 'Yasmine', 8800);
INSERT INTO emp_by_dept (dept, emp_id, name, salary) VALUES ('Sales',       7, 'Nour',    5400);
INSERT INTO emp_by_dept (dept, emp_id, name, salary) VALUES ('Research',   10, 'Sara',   10200);

SELECT dept, emp_id, name FROM emp_by_dept WHERE dept = 'Engineering';
