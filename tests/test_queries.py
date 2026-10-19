import sqlite3
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parent.parent


def statements(path):
    text = (ROOT / path).read_text()
    for chunk in text.split(";"):
        body = "\n".join(l for l in chunk.splitlines() if not l.strip().startswith("--")).strip()
        if body:
            yield body


@pytest.fixture
def db():
    conn = sqlite3.connect(":memory:")
    conn.execute("PRAGMA foreign_keys = ON")
    conn.executescript((ROOT / "schema.sql").read_text())
    conn.executescript((ROOT / "seed.sql").read_text())
    yield conn
    conn.close()


def query(db, number):
    """Return the rows of the numbered SELECT in queries.sql."""
    selects = [s for s in statements("queries.sql") if s.upper().startswith("SELECT")]
    return db.execute(selects[number - 1]).fetchall()


def test_schema_and_seed_load(db):
    assert db.execute("SELECT COUNT(*) FROM books").fetchone()[0] == 6
    assert db.execute("SELECT COUNT(*) FROM members").fetchone()[0] == 4
    assert db.execute("SELECT COUNT(*) FROM loans").fetchone()[0] == 7


def test_loans_join_returns_every_loan(db):
    assert len(query(db, 1)) == 7


def test_copies_available(db):
    available = {title: left for title, _, left in query(db, 2)}
    assert available["Clean Code"] == 0
    assert available["Introduction to Algorithms"] == 2


def test_overdue_loans(db):
    titles = {row[2] for row in query(db, 3)}
    assert titles == {"Clean Code", "Introduction to Algorithms"}


def test_members_with_no_loans_still_listed(db):
    counts = dict(query(db, 4))
    assert counts["Riley Moore"] == 0
    assert counts["Jordan Lee"] == 3


def test_top_books(db):
    assert query(db, 5)[0] == ("Introduction to Algorithms", 3)


def test_member_who_never_borrowed(db):
    assert query(db, 6) == [("Riley Moore",)]


def test_late_returns(db):
    assert [row[0] for row in query(db, 7)] == ["Alex Nguyen"]


def test_foreign_key_blocks_unknown_book(db):
    with pytest.raises(sqlite3.IntegrityError):
        db.execute("INSERT INTO loans VALUES (99, 77, 1, '2026-10-19', '2026-11-01', NULL)")


def test_due_date_cannot_precede_loan_date(db):
    with pytest.raises(sqlite3.IntegrityError):
        db.execute("INSERT INTO loans VALUES (99, 1, 1, '2026-10-19', '2026-10-01', NULL)")


def test_duplicate_isbn_rejected(db):
    with pytest.raises(sqlite3.IntegrityError):
        db.execute("INSERT INTO books VALUES (9, 'Copy', 'Someone', '978-0135957059', 2020, 1)")


def test_insert_and_update_example_runs(db):
    for stmt in list(statements("queries.sql"))[-2:]:
        db.execute(stmt)
    assert db.execute("SELECT return_date FROM loans WHERE loan_id = 8").fetchone()[0] == "2026-10-30"
