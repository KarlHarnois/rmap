CREATE TEMP TABLE saved_reports AS SELECT * FROM reports;

DROP TABLE reports;

CREATE TABLE reports (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  item_id TEXT REFERENCES items (id),
  session_id INTEGER REFERENCES sessions (id),
  kind TEXT CHECK (kind IN ('done', 'fixed', 'question', 'blocked')),
  body TEXT NOT NULL,
  created_at TEXT NOT NULL,
  read_at TEXT
);

CREATE INDEX reports_item ON reports (item_id);

INSERT INTO reports (id, item_id, session_id, kind, body, created_at, read_at)
  SELECT id, item_id, session_id, kind, body, created_at, read_at FROM saved_reports;

DROP TABLE saved_reports;
