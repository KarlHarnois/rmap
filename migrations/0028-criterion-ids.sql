CREATE TEMP TABLE saved_item_criteria AS
  SELECT ROW_NUMBER() OVER (ORDER BY item_id, position) AS id, item_id, position, text
  FROM item_criteria;
CREATE TEMP TABLE saved_criterion_verdicts AS SELECT * FROM criterion_verdicts;
CREATE TEMP TABLE saved_verdict_sequence AS
  SELECT seq FROM sqlite_sequence WHERE name = 'criterion_verdicts';

DROP TABLE criterion_verdicts;
DROP TABLE item_criteria;

CREATE TABLE item_criteria (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  item_id TEXT NOT NULL REFERENCES items (id),
  text TEXT NOT NULL,
  retired_at TEXT
);

CREATE INDEX item_criteria_item ON item_criteria (item_id);

CREATE TABLE criterion_verdicts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  criterion_id INTEGER NOT NULL REFERENCES item_criteria (id),
  verdict TEXT NOT NULL CHECK (verdict IN ('met', 'failed')),
  note TEXT,
  reviewer_session_id INTEGER NOT NULL REFERENCES sessions (id),
  head TEXT,
  created_at TEXT NOT NULL,
  carry_id INTEGER REFERENCES verdict_carries (id),
  carried_from_verdict_id INTEGER REFERENCES criterion_verdicts (id)
    CHECK ((carry_id IS NULL) = (carried_from_verdict_id IS NULL))
);

CREATE INDEX criterion_verdicts_criterion ON criterion_verdicts (criterion_id);

INSERT INTO item_criteria (id, item_id, text)
  SELECT id, item_id, text FROM saved_item_criteria ORDER BY id;

INSERT INTO criterion_verdicts (id, criterion_id, verdict, note, reviewer_session_id, head, created_at, carry_id, carried_from_verdict_id)
  SELECT v.id, c.id, v.verdict, v.note, v.reviewer_session_id, v.head, v.created_at, v.carry_id, v.carried_from_verdict_id
  FROM saved_criterion_verdicts v
  LEFT JOIN saved_item_criteria c ON c.item_id = v.item_id AND c.position = v.position
  ORDER BY v.id;

DELETE FROM sqlite_sequence WHERE name = 'criterion_verdicts';
INSERT INTO sqlite_sequence (name, seq)
  SELECT 'criterion_verdicts', seq FROM saved_verdict_sequence;

DROP TABLE saved_verdict_sequence;
DROP TABLE saved_criterion_verdicts;
DROP TABLE saved_item_criteria;
