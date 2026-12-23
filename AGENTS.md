# rmap

**The CLI only parses arguments, calls `perform` from `ledger/api`, and prints the result.** NEVER decide in the CLI whether a ledger change is allowed.

**`ledger/api` is the only ledger module that code outside `src/ledger/` imports.** Keep fewer than 70 names in its export list. Keep `perform` the only operation in the list. NEVER add another boundary module.

**Put only the Rust calls that Knave cannot make in a `rust` template.** Write the logic around those calls in Knave.

**If a record has a field list in `src/cli/*-fields.knv`, take its JSON object and text table only from that list.** Add each new output field to that list. NEVER add an output field to a separate JSON encoder or text encoder. A reply sentence or a reply's JSON wrapper, such as `reviewed-text` or `pr-reply-fields`, is not record output and stays hand-written. Two hand-written pieces of record output are the exceptions:

- If a new pull request field belongs in the opening sentence of `src/cli/pr-text.knv`, add it to that sentence for text. Add its JSON to the field list.
- If a new dismissal field belongs in the "Dismissed reviews" table, add it to `dismissal-cells` in `src/cli/dismissal-text.knv` for text. Add its JSON to `src/cli/review-dismissal-fields.knv`.

**NEVER build a refusal's JSON fields in `src/cli/`.** The CLI prints the fields its explanation gives. A not-ready refusal is the one exception: the CLI prints the `:blockage` field of the `explained-failure` that `perform` returns, with the encoders `rmap next` uses.

**A source file that reaches 150 lines has more than one responsibility or leaks its internal details to its callers, so treat it as a design problem, not a space problem.** Step back, then extract each responsibility that does not belong into its own module, or hide the leaked details behind its interface. The limit applies to `src/` and `tasks/` only: a test file under `tests/` has no line limit, so NEVER split a test file for its length.

**Give each source file at most one unit test file, at the same path under `tests/` with a `-tests` suffix.** `src/ledger/operations/deps.knv` is tested in `tests/ledger/operations/deps-tests.knv`. NEVER create a unit test file named after a feature or a behavior. Put tests that run the built binary in `tests/e2e/`.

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

**Run `knave task regenerate-transcript` only when your change is meant to alter rmap's output.** A new migration alters output, since the `ledger-too-new` snapshots name the schema version. The task rewrites every snapshot under `tests/fixtures/transcript/` from the current binary. Read the snapshot diff before you commit it. If a snapshot changed that your change did not mean to alter, fix the code and NEVER commit that snapshot. If the transcript test fails on a change not meant to alter output, fix the code.

**Keep the transcript's data invented.** NEVER read, copy or export a real ledger in `tests/e2e/transcript-tests.knv`, in its steps or in the task. NEVER put a real user name, a home directory or real roadmap text in a step or a snapshot.

**Run each of these checks before you push:**

- `knave check`
- `knave fmt --check`
- `knave lint`
- `knave lint` on each `tasks/*.knv`
- `knave task ledelint`
- `knave task check-migration-numbers`
- `knave test`
