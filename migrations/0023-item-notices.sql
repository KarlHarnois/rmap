CREATE TABLE item_notices (
  item_id TEXT NOT NULL REFERENCES items (id),
  kind TEXT NOT NULL CHECK (length(kind) > 0),
  notified_at TEXT NOT NULL,
  count INTEGER NOT NULL CHECK (count >= 1),
  PRIMARY KEY (item_id, kind)
);
