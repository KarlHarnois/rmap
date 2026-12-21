ALTER TABLE review_findings ADD COLUMN outcome TEXT
  CHECK (outcome IS NULL OR outcome IN ('folded', 'follow-up', 'waived'));
ALTER TABLE review_findings ADD COLUMN outcome_reason TEXT;
ALTER TABLE review_findings ADD COLUMN decided_by TEXT;
ALTER TABLE review_findings ADD COLUMN decided_at TEXT
  CHECK ((outcome IS NULL) = (outcome_reason IS NULL)
         AND (outcome IS NULL) = (decided_by IS NULL)
         AND (outcome IS NULL) = (decided_at IS NULL)
         AND (outcome_reason IS NULL OR length(trim(outcome_reason)) > 0));
