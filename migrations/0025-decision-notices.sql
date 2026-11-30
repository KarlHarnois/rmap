CREATE TABLE decision_notices (
  decision_id TEXT NOT NULL REFERENCES decisions (id),
  kind TEXT NOT NULL CHECK (length(kind) > 0),
  notified_at TEXT NOT NULL,
  count INTEGER NOT NULL CHECK (count >= 1),
  PRIMARY KEY (decision_id, kind)
);
