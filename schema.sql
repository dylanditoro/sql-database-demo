-- Library database schema.
-- Plain SQL that runs unchanged on SQLite, PostgreSQL and MySQL/MariaDB.
-- Ids are supplied by the inserts in seed.sql so no engine-specific
-- auto-increment syntax is needed.

DROP TABLE IF EXISTS loans;
DROP TABLE IF EXISTS members;
DROP TABLE IF EXISTS books;

CREATE TABLE books (
    book_id        INTEGER      PRIMARY KEY,
    title          VARCHAR(200) NOT NULL,
    author         VARCHAR(120) NOT NULL,
    isbn           VARCHAR(17)  NOT NULL UNIQUE,
    published_year INTEGER      CHECK (published_year BETWEEN 1400 AND 2100),
    copies_total   INTEGER      NOT NULL DEFAULT 1 CHECK (copies_total >= 0)
);

CREATE TABLE members (
    member_id   INTEGER      PRIMARY KEY,
    full_name   VARCHAR(120) NOT NULL,
    email       VARCHAR(160) NOT NULL UNIQUE,
    joined_date DATE         NOT NULL
);

-- One row per borrowing. A NULL return_date means the copy is still out.
CREATE TABLE loans (
    loan_id     INTEGER PRIMARY KEY,
    book_id     INTEGER NOT NULL,
    member_id   INTEGER NOT NULL,
    loan_date   DATE    NOT NULL,
    due_date    DATE    NOT NULL,
    return_date DATE,
    FOREIGN KEY (book_id)   REFERENCES books (book_id),
    FOREIGN KEY (member_id) REFERENCES members (member_id),
    CHECK (due_date >= loan_date),
    CHECK (return_date IS NULL OR return_date >= loan_date)
);

CREATE INDEX idx_loans_book   ON loans (book_id);
CREATE INDEX idx_loans_member ON loans (member_id);
