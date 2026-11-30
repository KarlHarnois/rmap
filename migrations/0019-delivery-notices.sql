ALTER TABLE decisions ADD COLUMN notified_at TEXT
  CHECK (notified_at IS NULL OR deliver_to IS NOT NULL);
ALTER TABLE rulings ADD COLUMN notified_at TEXT
  CHECK (notified_at IS NULL OR deliver_to IS NOT NULL);
