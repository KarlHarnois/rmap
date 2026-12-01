# rmap

**The CLI only parses arguments, calls `ledger/api` and prints the result.** NEVER decide in the CLI whether a ledger change is allowed.

**Put only the Rust calls that Knave cannot make in a `rust` template.** Write the logic around those calls in Knave.

**Take the CLI output of a record only from its field list in `src/cli/*-fields.knv`.** Add each new output field to that list. NEVER add an output field to a separate JSON encoder or text encoder. The pull request's opening sentence in `src/cli/pr-text.knv` is the one exception. If a new pull request field belongs in that sentence, add it to the sentence for text. Add its JSON to the field list.

**If CI reports a file over 150 lines, move a concept that deserves its own name into its own module.** NEVER split a file only to cut its length.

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

**Run `knave check`, `knave fmt --check`, `knave lint`, `knave lint` on each `tasks/*.knv`, `knave task ledelint` and `knave test` before you push.**
