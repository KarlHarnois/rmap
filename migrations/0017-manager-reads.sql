ALTER TABLE decisions ADD COLUMN deliver_to TEXT;
ALTER TABLE decisions ADD COLUMN read_at TEXT
  CHECK (read_at IS NULL OR deliver_to IS NOT NULL);
ALTER TABLE rulings ADD COLUMN deliver_to TEXT;
ALTER TABLE rulings ADD COLUMN read_at TEXT
  CHECK (read_at IS NULL OR deliver_to IS NOT NULL);

UPDATE decisions
SET deliver_to = (SELECT roadmaps.manager_session FROM roadmaps WHERE roadmaps.id = decisions.roadmap_id),
    read_at = decided_at
WHERE decided_at IS NOT NULL;

UPDATE rulings
SET deliver_to = (SELECT roadmaps.manager_session FROM items JOIN roadmaps ON roadmaps.id = items.roadmap_id WHERE items.id = rulings.item_id),
    read_at = created_at
WHERE supersedes_id IS NOT NULL;
