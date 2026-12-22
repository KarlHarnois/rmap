ALTER TABLE item_proposals ADD COLUMN finding_id INTEGER REFERENCES review_findings (id)
  CHECK (finding_id IS NULL OR decision_id IS NULL);
CREATE UNIQUE INDEX item_proposals_finding ON item_proposals (finding_id);
