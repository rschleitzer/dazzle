-- Generated from the model "library". Do not edit.

-- Someone who wrote a book.
CREATE TABLE author (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  born DATE
);

-- One title of the library.
CREATE TABLE book (
  id INTEGER PRIMARY KEY,
  title TEXT NOT NULL,
  author INTEGER NOT NULL REFERENCES author(id),
  pages INTEGER,
  bought DATE
);
