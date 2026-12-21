PRAGMA defer_foreign_keys = ON;

CREATE UNIQUE INDEX items_id_roadmap ON items (id, roadmap_id);

CREATE TEMP TABLE saved_pull_requests AS SELECT * FROM pull_requests;

DROP TABLE pull_requests;

CREATE TABLE pull_requests (
  item_id TEXT PRIMARY KEY REFERENCES items (id),
  roadmap_id TEXT NOT NULL,
  number INTEGER NOT NULL,
  head_sha TEXT NOT NULL,
  opened_at TEXT NOT NULL,
  UNIQUE (roadmap_id, number),
  FOREIGN KEY (item_id, roadmap_id) REFERENCES items (id, roadmap_id)
);

INSERT INTO pull_requests (item_id, roadmap_id, number, head_sha, opened_at)
  SELECT saved.item_id, items.roadmap_id, saved.number, saved.head_sha, saved.opened_at
  FROM saved_pull_requests saved
  JOIN items ON items.id = saved.item_id;

DROP TABLE saved_pull_requests;
