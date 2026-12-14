CREATE UNIQUE INDEX books_isbn_idx ON books (isbn) WHERE isbn IS NOT NULL;
