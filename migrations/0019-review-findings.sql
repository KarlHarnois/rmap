CREATE TABLE review_findings (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  review_id INTEGER NOT NULL REFERENCES reviews (id),
  kind TEXT NOT NULL CHECK (kind IN ('blocking', 'non-blocking')),
  file TEXT,
  line INTEGER CHECK (line IS NULL OR (file IS NOT NULL AND line >= 1)),
  text TEXT NOT NULL CHECK (length(trim(text)) > 0)
);

CREATE INDEX review_findings_review ON review_findings (review_id);
