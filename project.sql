-- Student Management System (SQLite)
-- @@ 1. Setup: tables and constraints (DDL)
PRAGMA foreign_keys = ON;
CREATE TABLE departments (
  id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE);
CREATE TABLE students (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  email TEXT UNIQUE,
  marks INTEGER DEFAULT 0 CHECK (marks BETWEEN 0 AND 100),
  dept_id INTEGER REFERENCES departments(id) ON DELETE SET NULL,
  mentor_id INTEGER REFERENCES students(id) ON DELETE SET NULL);
CREATE TABLE courses (id INTEGER PRIMARY KEY, title TEXT NOT NULL);
CREATE TABLE enrollments (
  student_id INTEGER REFERENCES students(id) ON DELETE CASCADE,
  course_id INTEGER REFERENCES courses(id) ON DELETE CASCADE,
  PRIMARY KEY (student_id, course_id));
CREATE TABLE audit_log (id INTEGER PRIMARY KEY, action TEXT, at TEXT DEFAULT CURRENT_TIMESTAMP);

-- @@ 2. Setup: sample data (INSERT)
INSERT INTO departments VALUES (1,'CSE'), (2,'ECE'), (3,'ME'), (4,'Civil');
INSERT INTO students (name,email,marks,dept_id,mentor_id) VALUES
 ('Aman','aman@uni.edu',88,1,NULL), ('Riya','riya@uni.edu',92,1,1),
 ('Karan','karan@uni.edu',67,2,1), ('Neha','neha@uni.edu',74,3,NULL),
 ('Vikas',NULL,45,NULL,NULL);
INSERT INTO courses VALUES (1,'DBMS'), (2,'Python'), (3,'Networks');
INSERT INTO enrollments VALUES (1,1), (1,2), (2,1), (3,3);

-- @@ 3. Setup: view, index, triggers
CREATE VIEW student_report AS
  SELECT s.id, s.name, s.marks, COALESCE(d.name,'None') AS dept
  FROM students s LEFT JOIN departments d ON d.id = s.dept_id;
CREATE INDEX idx_students_dept ON students(dept_id);
CREATE TRIGGER log_add AFTER INSERT ON students
  BEGIN INSERT INTO audit_log(action) VALUES ('Added ' || NEW.name); END;
CREATE TRIGGER log_edit AFTER UPDATE ON students
  BEGIN INSERT INTO audit_log(action) VALUES ('Updated ' || NEW.name); END;
CREATE TRIGGER log_delete AFTER DELETE ON students
  BEGIN INSERT INTO audit_log(action) VALUES ('Deleted ' || OLD.name); END;

-- @@ SELECT, WHERE, AND, OR, NOT
SELECT name, marks FROM students WHERE marks > 60 AND NOT dept_id = 2 OR name = 'Vikas';

-- @@ IN, BETWEEN, LIKE, IS NULL
SELECT name FROM students WHERE dept_id IN (1,2) AND marks BETWEEN 60 AND 90 AND name LIKE '%a%';
SELECT name FROM students WHERE email IS NULL;

-- @@ DISTINCT, ORDER BY, LIMIT, OFFSET
SELECT DISTINCT dept_id FROM students WHERE dept_id IS NOT NULL;
SELECT name, marks FROM students ORDER BY marks DESC LIMIT 3 OFFSET 1;

-- @@ Aggregates, GROUP BY, HAVING
SELECT COUNT(*) AS total, SUM(marks) AS total_marks, AVG(marks) AS average, MIN(marks) AS low, MAX(marks) AS high FROM students;
SELECT dept_id, COUNT(*) AS n, AVG(marks) AS average FROM students GROUP BY dept_id HAVING COUNT(*) > 1;

-- @@ INNER, LEFT and RIGHT JOIN
SELECT s.name, c.title FROM students s
  INNER JOIN enrollments e ON e.student_id = s.id
  INNER JOIN courses c ON c.id = e.course_id;
SELECT s.name, d.name AS dept FROM students s LEFT JOIN departments d ON d.id = s.dept_id;
SELECT s.name, d.name AS dept FROM students s RIGHT JOIN departments d ON d.id = s.dept_id;

-- @@ FULL, CROSS and SELF JOIN
SELECT s.name, d.name AS dept FROM students s FULL OUTER JOIN departments d ON d.id = s.dept_id;
SELECT d.name, c.title FROM departments d CROSS JOIN courses c LIMIT 6;
SELECT s.name AS student, m.name AS mentor FROM students s JOIN students m ON m.id = s.mentor_id;

-- @@ Subqueries and EXISTS
SELECT name, marks FROM students WHERE marks > (SELECT AVG(marks) FROM students);
SELECT name FROM students s WHERE EXISTS (SELECT 1 FROM enrollments e WHERE e.student_id = s.id);
SELECT name FROM students s WHERE marks = (SELECT MAX(marks) FROM students x WHERE x.dept_id = s.dept_id);

-- @@ UNION, UNION ALL, INTERSECT, EXCEPT
SELECT name FROM departments UNION SELECT title FROM courses;
SELECT dept_id FROM students UNION ALL SELECT id FROM departments;
SELECT id FROM departments INTERSECT SELECT dept_id FROM students;
SELECT id FROM departments EXCEPT SELECT dept_id FROM students WHERE dept_id IS NOT NULL;

-- @@ CASE, string, number and date functions
SELECT UPPER(name) AS name, LENGTH(name) AS len, SUBSTR(name,1,3) AS short,
  ROUND(marks/10.0, 1) AS cgpa, DATE('now') AS today,
  CASE WHEN marks >= 80 THEN 'A' WHEN marks >= 60 THEN 'B' ELSE 'C' END AS grade
FROM students;

-- @@ CTE and recursive CTE
WITH toppers AS (SELECT name, marks FROM students WHERE marks > 80)
SELECT * FROM toppers;
WITH RECURSIVE n(x) AS (SELECT 1 UNION ALL SELECT x+1 FROM n WHERE x < 5)
SELECT x FROM n;

-- @@ Window functions
SELECT name, dept_id, marks,
  RANK() OVER (ORDER BY marks DESC) AS overall,
  ROW_NUMBER() OVER (PARTITION BY dept_id ORDER BY marks DESC) AS in_dept,
  SUM(marks) OVER (ORDER BY id) AS running_total
FROM students;

-- @@ UPDATE, DELETE and UPSERT (DML)
UPDATE students SET marks = marks + 5 WHERE marks < 50;
DELETE FROM students WHERE name = 'Neha';
INSERT INTO departments VALUES (1,'Computer Science')
  ON CONFLICT(id) DO UPDATE SET name = excluded.name;
SELECT * FROM student_report;
SELECT * FROM audit_log;

-- @@ Transactions: COMMIT, ROLLBACK, SAVEPOINT (TCL)
BEGIN;
DELETE FROM students;
ROLLBACK;
BEGIN;
UPDATE students SET marks = 100 WHERE id = 1;
SAVEPOINT sp1;
UPDATE students SET marks = 0 WHERE id = 2;
ROLLBACK TO sp1;
COMMIT;
SELECT id, name, marks FROM students;

-- @@ ALTER and DROP
ALTER TABLE students ADD COLUMN phone TEXT;
ALTER TABLE students RENAME COLUMN phone TO mobile;
SELECT name, mobile FROM students LIMIT 2;
ALTER TABLE students DROP COLUMN mobile;
CREATE TABLE temp_notes (x TEXT);
DROP TABLE temp_notes;
SELECT type, name FROM sqlite_master WHERE name NOT LIKE 'sqlite%';

-- @@ GRANT, REVOKE, procedures (MySQL only, reference)
-- SQLite has no users or stored procedures, so these are comments.
-- GRANT SELECT, INSERT ON college.students TO 'clerk'@'localhost';
-- REVOKE INSERT ON college.students FROM 'clerk'@'localhost';
-- CREATE PROCEDURE toppers() SELECT * FROM students WHERE marks > 80;
-- CALL toppers();
-- TRUNCATE TABLE audit_log;
SELECT 'Reference only: run these on MySQL' AS note;
