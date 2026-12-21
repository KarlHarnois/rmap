CREATE TEMP TABLE saved_external_blockers AS SELECT * FROM external_blockers;

DROP TABLE external_blockers;

CREATE TABLE external_blockers (
  id TEXT PRIMARY KEY,
  item_id TEXT NOT NULL REFERENCES items (id),
  text TEXT NOT NULL CHECK (length(trim(text)) > 0),
  created_at TEXT NOT NULL,
  created_by TEXT NOT NULL,
  cleared_at TEXT,
  cleared_by TEXT,
  clear_note TEXT,
  checked_by TEXT NOT NULL CHECK (checked_by IN ('user', 'manager')),
  check_after TEXT NOT NULL
);

CREATE INDEX external_blockers_item ON external_blockers (item_id);

INSERT INTO external_blockers (id, item_id, text, created_at, created_by, cleared_at, cleared_by, clear_note, checked_by, check_after)
  SELECT id, item_id, text, created_at, created_by, cleared_at, cleared_by, clear_note, 'manager', created_at
  FROM saved_external_blockers
  ORDER BY id;

DROP TABLE saved_external_blockers;
