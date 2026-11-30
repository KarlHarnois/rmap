ALTER TABLE roadmaps ADD COLUMN design_review TEXT NOT NULL DEFAULT 'required'
  CHECK (design_review IN ('required', 'off'));
ALTER TABLE roadmaps ADD COLUMN max_design_rounds INTEGER
  CHECK (max_design_rounds IS NULL OR max_design_rounds >= 1);

ALTER TABLE decision_options ADD COLUMN option_id TEXT;
ALTER TABLE decision_options ADD COLUMN effect TEXT
  CHECK (effect IS NULL OR effect IN ('merge-without-design-review', 'another-design-round', 'drop'));
UPDATE decision_options SET option_id = 'o' || number;
CREATE UNIQUE INDEX decision_options_option_id ON decision_options (decision_id, option_id);

ALTER TABLE decisions ADD COLUMN chosen_option_id TEXT;
ALTER TABLE decisions ADD COLUMN head_sha TEXT;
ALTER TABLE decisions ADD COLUMN first_asked_at TEXT;
UPDATE decisions SET chosen_option_id = 'o' || chosen_option WHERE chosen_option IS NOT NULL;
UPDATE decisions SET first_asked_at = asked_at;

CREATE TEMP TABLE saved_item_proposals AS SELECT * FROM item_proposals;
CREATE TEMP TABLE saved_item_proposal_criteria AS SELECT * FROM item_proposal_criteria;
CREATE TEMP TABLE saved_item_proposal_deps AS SELECT * FROM item_proposal_deps;

DROP TABLE item_proposal_deps;
DROP TABLE item_proposal_criteria;
DROP TABLE item_proposals;

CREATE TABLE item_proposals (
  source_item_id TEXT NOT NULL REFERENCES items (id),
  proposal_id TEXT NOT NULL,
  position INTEGER NOT NULL,
  title TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('epic', 'research', 'design', 'build')),
  priority INTEGER NOT NULL,
  description TEXT NOT NULL,
  decision_id TEXT REFERENCES decisions (id),
  decision_option_id TEXT,
  created_item_id TEXT REFERENCES items (id),
  PRIMARY KEY (source_item_id, proposal_id),
  CHECK ((decision_id IS NULL) = (decision_option_id IS NULL))
);

CREATE TABLE item_proposal_criteria (
  source_item_id TEXT NOT NULL,
  proposal_id TEXT NOT NULL,
  position INTEGER NOT NULL,
  text TEXT NOT NULL,
  PRIMARY KEY (source_item_id, proposal_id, position),
  FOREIGN KEY (source_item_id, proposal_id) REFERENCES item_proposals (source_item_id, proposal_id)
);

CREATE TABLE item_proposal_deps (
  source_item_id TEXT NOT NULL,
  proposal_id TEXT NOT NULL,
  position INTEGER NOT NULL,
  on_id TEXT NOT NULL,
  PRIMARY KEY (source_item_id, proposal_id, position),
  FOREIGN KEY (source_item_id, proposal_id) REFERENCES item_proposals (source_item_id, proposal_id)
);

INSERT INTO item_proposals (source_item_id, proposal_id, position, title, kind, priority, description, decision_id, decision_option_id, created_item_id)
  SELECT source_item_id, proposal_id, position, title, kind, priority, description, decision_id,
         CASE WHEN decision_option IS NULL THEN NULL ELSE 'o' || decision_option END,
         created_item_id
  FROM saved_item_proposals;
INSERT INTO item_proposal_criteria SELECT * FROM saved_item_proposal_criteria;
INSERT INTO item_proposal_deps SELECT * FROM saved_item_proposal_deps;

DROP TABLE saved_item_proposals;
DROP TABLE saved_item_proposal_criteria;
DROP TABLE saved_item_proposal_deps;
