# SQL Database Demo: Library System

A small relational database for a library, with a schema, sample data and example queries.

## Tables

```
books (book_id PK, title, author, isbn UNIQUE, published_year, copies_total)
members (member_id PK, full_name, email UNIQUE, joined_date)
loans (loan_id PK, book_id FK -> books, member_id FK -> members,
       loan_date, due_date, return_date)
```

A loan with no `return_date` means the copy is still out. The schema uses primary keys, unique keys, foreign keys, `NOT NULL` and `CHECK` constraints (for example, a due date cannot be before the loan date) and indexes on the foreign key columns.

## Files

| File | Contents |
|---|---|
| `schema.sql` | Drops and recreates the three tables and indexes. |
| `seed.sql` | Sample books, members and loans. |
| `queries.sql` | Eight example queries: joins, grouping, `LEFT JOIN`, `NOT EXISTS`, overdue loans, top borrowed books, and an insert and update. |
| `tests/test_queries.py` | Runs the files on SQLite and checks results and constraints. |

## Run it

Run the three files in order. Each example makes a new database called `library`.

SQLite:

```bash
sqlite3 library.db < schema.sql
sqlite3 library.db < seed.sql
sqlite3 -header -column library.db < queries.sql
```

PostgreSQL:

```bash
createdb library
psql -d library -f schema.sql
psql -d library -f seed.sql
psql -d library -f queries.sql
```

MySQL or MariaDB:

```bash
mysql -e "CREATE DATABASE library"
mysql library < schema.sql
mysql library < seed.sql
mysql -t library < queries.sql
```

SQLite and PostgreSQL 16 were both tested. The files use only common SQL, so MySQL 8.0.16 or later should work (earlier versions ignore `CHECK` constraints), but I have not run it there. In SQLite, foreign keys are only enforced after `PRAGMA foreign_keys = ON;`.

The queries treat today as 2026-10-19 so the overdue results match the sample data. Change that date in query 3 to use the current date.

## Example result

Query 2, copies available for each book, against the sample data:

```
Clean Code                                   1   0
Designing Data-Intensive Applications        1   1
Introduction to Algorithms                   3   2
...
```

## Tests

```bash
python3 -m pytest
```
