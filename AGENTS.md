# rmap

**The CLI only parses arguments, calls `ledger/api` and its area modules under `ledger/api/`, and prints the result.** NEVER decide in the CLI whether a ledger change is allowed.

**Put only the Rust calls that Knave cannot make in a `rust` template.** Write the logic around those calls in Knave.

**If a record has a field list in `src/cli/*-fields.knv`, take its JSON object and text table only from that list.** Add each new output field to that list. NEVER add an output field to a separate JSON encoder or text encoder. A reply sentence or a reply's JSON wrapper, such as `reviewed-text` or `pr-reply-fields`, is not record output and stays hand-written. Two hand-written pieces of record output are the exceptions:

- If a new pull request field belongs in the opening sentence of `src/cli/pr-text.knv`, add it to that sentence for text. Add its JSON to the field list.
- If a new dismissal field belongs in the "Dismissed reviews" table, add it to `dismissal-cells` in `src/cli/dismissal-text.knv` for text. Add its JSON to `src/cli/review-dismissal-fields.knv`.

**If a refusal family has a table in `src/ledger/*-refusal-codes.knv`, add a new refusal of that family in four places.** Add one case to the family's enum. Add one arm to its `->explanation` function with the sentence and the fields its JSON error carries. Add one arm to its `-code-text` function and one row to its table. NEVER build a refusal's JSON fields in `src/cli/`, since the CLI prints the fields its explanation gives. A not-ready refusal is the one exception: the CLI prints its blockage, read through `failure->blockage`, with the encoders `rmap next` uses.

**A file that reaches 150 lines has more than one responsibility or leaks its internal details to its callers, so treat it as a design problem, not a space problem.** Step back, then extract each responsibility that does not belong into its own module, or hide the leaked details behind its interface.

**Give each source file at most one unit test file, at the same path under `tests/` with a `-test` suffix.** `src/ledger/operations/deps.knv` is tested in `tests/ledger/operations/deps-test.knv`. NEVER create a unit test file named after a feature or a behavior. Put tests that run the built binary in `tests/e2e/`.

**Build each record in this list in a test only through a factory in `tests/support/factories/`:**

- `pull-request`
- `review`
- `criterion-verdict`
- `item-notice`
- `session-end`
- `finding`
- `decision`

Change a field with `assoc` on the factory's result. If a new field joins a listed record, add the field to its factory.

**Number a new migration with the next free number.** The next free number is one more than the highest number in `migrations/` on `origin/main`. Read the highest number right after `git fetch origin`. If CI reports two migrations with one number, rename the one that is not on main. Give that migration the next free number that the CI message names. If your branch adds more than one migration, renumber all of them in their original order, starting at the next free number. If CI reports a missing number, rename the migration your branch adds to the missing number. NEVER rename or edit a migration that is already on main. Run `knave task embed-migrations` after you add or rename a migration.

**Run each of these checks before you push:**

- `knave check`
- `knave fmt --check`
- `knave lint`
- `knave lint` on each `tasks/*.knv`
- `knave task ledelint`
- `knave task check-migration-numbers`
- `knave test`
