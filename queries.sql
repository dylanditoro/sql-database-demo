-- Example queries for the library database. Run after schema.sql and seed.sql.
-- "Today" is fixed at 2026-10-19 so the results match the sample data.


-- 1. Loans with the book and member names (joins across all three tables).
SELECT l.loan_id, b.title, m.full_name, l.loan_date, l.due_date, l.return_date
FROM loans l
JOIN books   b ON b.book_id   = l.book_id
JOIN members m ON m.member_id = l.member_id
ORDER BY l.loan_date;


-- 2. Copies currently available for each book.
--    Total copies minus loans that have not been returned.
SELECT b.title,
       b.copies_total,
       b.copies_total - COUNT(l.loan_id) AS copies_available
FROM books b
LEFT JOIN loans l ON l.book_id = b.book_id AND l.return_date IS NULL
GROUP BY b.book_id, b.title, b.copies_total
ORDER BY b.title;


-- 3. Overdue loans: not returned and past the due date.
SELECT m.full_name, m.email, b.title, l.due_date
FROM loans l
JOIN books   b ON b.book_id   = l.book_id
JOIN members m ON m.member_id = l.member_id
WHERE l.return_date IS NULL
  AND l.due_date < '2026-10-19'
ORDER BY l.due_date;


-- 4. Number of loans per member, including members who have never borrowed.
SELECT m.full_name, COUNT(l.loan_id) AS total_loans
FROM members m
LEFT JOIN loans l ON l.member_id = m.member_id
GROUP BY m.member_id, m.full_name
ORDER BY total_loans DESC, m.full_name;


-- 5. The three most borrowed books.
SELECT b.title, COUNT(*) AS times_borrowed
FROM loans l
JOIN books b ON b.book_id = l.book_id
GROUP BY b.book_id, b.title
ORDER BY times_borrowed DESC, b.title
LIMIT 3;


-- 6. Members who have never borrowed a book.
SELECT m.full_name
FROM members m
WHERE NOT EXISTS (SELECT 1 FROM loans l WHERE l.member_id = m.member_id);


-- 7. Late returns: loans handed back after the due date.
SELECT m.full_name, b.title, l.due_date, l.return_date
FROM loans l
JOIN books   b ON b.book_id   = l.book_id
JOIN members m ON m.member_id = l.member_id
WHERE l.return_date > l.due_date
ORDER BY l.return_date;


-- 8. Insert and update examples (these change the data).
--    Lend book 6 to member 4, then mark that loan returned.
INSERT INTO loans (loan_id, book_id, member_id, loan_date, due_date)
VALUES (8, 6, 4, '2026-10-19', '2026-11-02');

UPDATE loans
SET return_date = '2026-10-30'
WHERE loan_id = 8;
