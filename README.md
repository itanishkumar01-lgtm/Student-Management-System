# Student Register (SQL Concepts Demo)

A small student management project showing data storage, CRUD and core SQL concepts, using SQLite in the browser.

## Features
- Add, view, search, edit and delete students
- Change log filled automatically by triggers
- Run each SQL topic and see its results
- Data saved in the browser, with a reset button

## Files
- `index.html`: the web page (HTML, CSS, JavaScript), with a copy of the SQL built in
- `project.sql`: all SQL code, grouped by topic

## How to run
Open `index.html` in a modern browser. Internet is needed to load the sql.js library.

If you edit `project.sql`, copy the change into `index.html` too.

## SQL concepts covered
- DDL: CREATE, ALTER, DROP
- DML and queries: INSERT, SELECT, UPDATE, DELETE, UPSERT
- Constraints: primary key, foreign key, unique, not null, check, default
- Filtering and sorting: WHERE, AND/OR/NOT, IN, BETWEEN, LIKE, IS NULL, DISTINCT, ORDER BY, LIMIT
- Aggregates, GROUP BY, HAVING
- Joins: inner, left, right, full, cross, self
- Subqueries, EXISTS, set operations
- CASE and built-in functions
- CTEs, recursive CTEs, window functions
- Views, indexes, triggers
- Transactions: COMMIT, ROLLBACK, SAVEPOINT

## Limitations
SQLite has no GRANT, REVOKE, TRUNCATE or stored procedures. These are included only as commented MySQL examples.
2
