CREATE TABLE fix_requests (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  item_id TEXT NOT NULL REFERENCES items (id),
  head_sha TEXT NOT NULL CHECK (length(head_sha) > 0),
  instructions TEXT NOT NULL CHECK (length(trim(instructions)) > 0),
  requested_by TEXT NOT NULL,
  created_at TEXT NOT NULL,
  read_session_id INTEGER REFERENCES sessions (id),
  read_at TEXT,
  CHECK ((read_session_id IS NULL) = (read_at IS NULL))
);

CREATE INDEX fix_requests_item ON fix_requests (item_id);
