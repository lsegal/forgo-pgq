ALTER TYPE mood ADD VALUE 'curious';
ALTER TABLE books RENAME COLUMN pages TO page_count;
ALTER TABLE books ADD COLUMN isbn text;
CREATE INDEX books_author_id_idx ON books (author_id);
CREATE FUNCTION touch() RETURNS trigger AS $$
BEGIN
	NEW.created_at = now();
	RETURN NEW;
END;
$$ LANGUAGE plpgsql;
