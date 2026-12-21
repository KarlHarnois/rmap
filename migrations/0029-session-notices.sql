CREATE TABLE session_notices (
  session_id INTEGER NOT NULL REFERENCES sessions (id),
  kind TEXT NOT NULL CHECK (length(kind) > 0),
  manager_session TEXT NOT NULL,
  count INTEGER NOT NULL CHECK (count >= 1),
  notified_at TEXT NOT NULL,
  PRIMARY KEY (session_id, kind)
);
