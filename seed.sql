-- Sample data for the library database. Run after schema.sql.

INSERT INTO books (book_id, title, author, isbn, published_year, copies_total) VALUES
    (1, 'The Pragmatic Programmer',          'Andrew Hunt and David Thomas', '978-0135957059', 2019, 2),
    (2, 'Clean Code',                        'Robert C. Martin',             '978-0132350884', 2008, 1),
    (3, 'Introduction to Algorithms',        'Thomas H. Cormen',             '978-0262046305', 2022, 3),
    (4, 'Designing Data-Intensive Applications', 'Martin Kleppmann',         '978-1449373320', 2017, 1),
    (5, 'The C Programming Language',         'Brian W. Kernighan',           '978-0131103627', 1988, 2),
    (6, 'Structure and Interpretation of Computer Programs', 'Harold Abelson', '978-0262510875', 1996, 1);

INSERT INTO members (member_id, full_name, email, joined_date) VALUES
    (1, 'Alex Nguyen',  'alex.nguyen@example.com',  '2025-02-10'),
    (2, 'Sam Patel',    'sam.patel@example.com',    '2025-06-01'),
    (3, 'Jordan Lee',   'jordan.lee@example.com',   '2026-01-15'),
    (4, 'Riley Moore',  'riley.moore@example.com',  '2026-08-20');

INSERT INTO loans (loan_id, book_id, member_id, loan_date, due_date, return_date) VALUES
    (1, 1, 1, '2026-08-01', '2026-08-15', '2026-08-12'),
    (2, 3, 1, '2026-09-05', '2026-09-19', '2026-09-30'),
    (3, 2, 2, '2026-09-20', '2026-10-04', NULL),
    (4, 3, 2, '2026-10-01', '2026-10-15', NULL),
    (5, 5, 3, '2026-10-10', '2026-10-24', NULL),
    (6, 1, 3, '2026-09-01', '2026-09-15', '2026-09-14'),
    (7, 3, 3, '2026-07-04', '2026-07-18', '2026-07-17');
