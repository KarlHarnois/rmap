CREATE TEMP TABLE saved_fix_requests AS SELECT * FROM fix_requests;

DROP TABLE fix_requests;

CREATE TABLE fix_requests (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  item_id TEXT NOT NULL REFERENCES items (id),
  head_sha TEXT NOT NULL CHECK (length(head_sha) > 0),
  instructions TEXT NOT NULL,
  requested_by TEXT NOT NULL,
  created_at TEXT NOT NULL,
  read_session_id INTEGER REFERENCES sessions (id),
  read_at TEXT,
  CHECK ((read_session_id IS NULL) = (read_at IS NULL))
);

CREATE INDEX fix_requests_item ON fix_requests (item_id);

INSERT INTO fix_requests (id, item_id, head_sha, instructions, requested_by, created_at, read_session_id, read_at)
  SELECT id, item_id, head_sha, instructions, requested_by, created_at, read_session_id, read_at FROM saved_fix_requests;

DROP TABLE saved_fix_requests;

CREATE TABLE fix_request_findings (
  fix_request_id INTEGER NOT NULL REFERENCES fix_requests (id),
  finding_id INTEGER NOT NULL REFERENCES review_findings (id),
  PRIMARY KEY (fix_request_id, finding_id)
);
