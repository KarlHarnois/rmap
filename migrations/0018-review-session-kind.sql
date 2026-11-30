ALTER TABLE sessions ADD COLUMN review_kind TEXT
  CHECK (review_kind IS NULL OR (kind = 'review' AND review_kind IN ('behavior', 'design')));
