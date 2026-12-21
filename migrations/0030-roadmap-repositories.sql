ALTER TABLE roadmaps ADD COLUMN repository TEXT
  CHECK (repository IS NULL OR length(repository) > 0);

CREATE UNIQUE INDEX roadmaps_repository ON roadmaps (repository)
  WHERE repository IS NOT NULL;

UPDATE roadmaps
SET repository = (SELECT repository FROM temp.ledger_origin)
WHERE id = (SELECT id FROM roadmaps ORDER BY created_at, id LIMIT 1);
