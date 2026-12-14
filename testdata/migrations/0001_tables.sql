CREATE TYPE mood AS ENUM ('happy', 'sad');

CREATE TABLE authors (
	id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
	name text NOT NULL,
	nickname text,
	mood mood NOT NULL DEFAULT 'happy',
	tags text[] NOT NULL DEFAULT '{}',
	settings jsonb,
	visits integer NOT NULL DEFAULT 0,
	big bigint,
	created_at timestamptz NOT NULL DEFAULT now(),
	deleted_at timestamptz
);

CREATE TABLE books (
	id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
	author_id uuid NOT NULL REFERENCES authors (id),
	editor_id uuid REFERENCES authors (id),
	title text NOT NULL,
	pages integer CHECK (pages > 0),
	created_at timestamp(6) NOT NULL DEFAULT now()
);
