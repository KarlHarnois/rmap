CREATE TABLE verdict_carries (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  item_id TEXT NOT NULL REFERENCES pull_requests (item_id),
  from_head TEXT NOT NULL,
  to_head TEXT NOT NULL,
  reason TEXT NOT NULL CHECK (length(trim(reason)) > 0),
  actor TEXT NOT NULL,
  created_at TEXT NOT NULL
);

CREATE INDEX verdict_carries_item ON verdict_carries (item_id);

ALTER TABLE reviews ADD COLUMN carry_id INTEGER REFERENCES verdict_carries (id);
ALTER TABLE reviews ADD COLUMN carried_from_review_id INTEGER REFERENCES reviews (id)
  CHECK ((carry_id IS NULL) = (carried_from_review_id IS NULL));

ALTER TABLE criterion_verdicts ADD COLUMN carry_id INTEGER REFERENCES verdict_carries (id);
ALTER TABLE criterion_verdicts ADD COLUMN carried_from_verdict_id INTEGER REFERENCES criterion_verdicts (id)
  CHECK ((carry_id IS NULL) = (carried_from_verdict_id IS NULL));
