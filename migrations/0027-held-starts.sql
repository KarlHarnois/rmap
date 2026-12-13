CREATE TABLE held_starts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  item_id TEXT NOT NULL REFERENCES items (id),
  session_id INTEGER NOT NULL REFERENCES sessions (id),
  status TEXT NOT NULL CHECK (status IN ('dispatched', 'reported', 'in_review', 'fixing', 'merging')),
  held_at TEXT NOT NULL
);

CREATE INDEX held_starts_item ON held_starts (item_id);
