ALTER TABLE reviews ADD COLUMN dismissed_at TEXT;
ALTER TABLE reviews ADD COLUMN dismissed_by TEXT;
ALTER TABLE reviews ADD COLUMN dismissal_reason TEXT
  CHECK ((dismissed_at IS NULL) = (dismissed_by IS NULL)
         AND (dismissed_at IS NULL) = (dismissal_reason IS NULL)
         AND (dismissal_reason IS NULL OR length(trim(dismissal_reason)) > 0));

ALTER TABLE review_findings ADD COLUMN rebuts_review_id INTEGER REFERENCES reviews (id);
ALTER TABLE review_findings ADD COLUMN rebuttal TEXT
  CHECK ((rebuts_review_id IS NULL) = (rebuttal IS NULL)
         AND (rebuttal IS NULL OR (kind = 'blocking' AND length(trim(rebuttal)) > 0)));

CREATE TABLE review_accepted_dismissals (
  review_id INTEGER NOT NULL REFERENCES reviews (id),
  dismissed_review_id INTEGER NOT NULL REFERENCES reviews (id),
  PRIMARY KEY (review_id, dismissed_review_id)
);
