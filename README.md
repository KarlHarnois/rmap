# rmap

rmap is a CLI that tracks roadmap items in a SQLite ledger and shows which are ready to start.

## Install

Enable [flakes](https://nixos.wiki/wiki/Flakes) in [Nix](https://nixos.org/download/), then run:

```
nix profile add github:KarlHarnois/rmap
```

Without Nix, install [Rust](https://rustup.rs) and [knave](https://crates.io/crates/knave) 0.24.0, then run `knave build`. The build writes the binary to `target/knave/rmap/rmap`.

## Develop

Run these checks before you push:

```
knave check
knave fmt --check
knave lint
failed=0; for task in tasks/*.knv; do knave lint "$task" || failed=1; done; [ "$failed" -eq 0 ]
knave task ledelint
knave test
```

## Version

The version is the `:version` setting of `defcli` in `src/cli/command-line/rmap-cli.knv`. To bump the version, change that setting in a pull request.

`rmap --version` prints that version. A build of the Nix flake adds `-g` and the short hash of its commit, as in `rmap <version>-g3f0a85e`.

## Epics

An epic's status comes from its children. Once every child is closed, the epic shows `merged`, and its `closed_at` is the latest `closed_at` of its children. `rmap item list` and `rmap item show` print that status and time.

`rmap item drop <epic> --reason <text>` drops an epic once none of its children is open, including an epic with no children. The drop records its time as the epic's `closed_at`, and the epic shows `dropped` from then on. rmap refuses the drop of an epic with an open child with `epic-status-computed`.

## Next actions

`rmap next` lists one line per action on each started item and pending decision, with the role that takes it: `controller`, `manager`, `worker` or `user`. A held item shows `wait`, which is a state and not an action. `wait` names no role: its actor is `-` in text and `null` in JSON. `rmap next --taken-by <role>` never lists `wait`.

## External blockers

`rmap item block <item> --external <text>` records what an item waits on outside the ledger. Each blocker has a checker, `user` or `manager`, and a check time. `--checked-by` sets the checker, `manager` by default. `--check-after` sets the check time, the time the blocker is recorded by default.

Once the check time of an uncleared blocker on a started item has passed, `rmap next` lists `check-blocker` for its checker. The line names the blocker and its text. If the blocker still holds, run `rmap item recheck <item> <blocker> --until <time>` to move the check time later. rmap refuses a time that is not later than now with `recheck-not-later`. If the blocker no longer holds, run `rmap item unblock <item> --external <blocker>`.

A time is in UTC, as `YYYY-MM-DDTHH:MM:SSZ` or `YYYY-MM-DDTHH:MM:SS.sssZ`.

## Ledger

rmap keeps every roadmap on the machine in one ledger at `~/.local/share/rmap/ledger.db`. When `XDG_DATA_HOME` is set to an absolute path, the ledger is `rmap/ledger.db` under it instead. The first command creates that ledger and its directory. When neither variable is an absolute path, rmap refuses with `no-data-directory`.

A copy of `ledger.db` alone can miss recent changes, so copy its `-wal` file with it.

To use another ledger, pass `--db <PATH>` or set `RMAP_DB`. `--db` wins over `RMAP_DB`. rmap refuses with `no-ledger` when that path holds no ledger. Run `rmap init` to create it.

## Move ledgers into one

`rmap ledger import <path>` copies every row of another ledger into the ledger rmap opens. That ledger is the machine-wide ledger, or the ledger that `--db` or `RMAP_DB` names. The import runs in one transaction and only reads the other ledger. This ledger keeps its ids. If a text id of an imported row is taken here, the row gets a new id. Every reference to that row changes with it. The integer ids of the imported rows move past the highest id of their table here. The command prints each renumbered id and each shifted table.

To move several ledgers into one:

1. Stop every controller that writes to any of the ledgers. If two ledgers hold a live session of the same name, the import refuses with `import-live-session-taken`.
2. Run any `rmap` command with `--db <path>` on each ledger, so every ledger has the schema version of this rmap. If the versions differ, the import refuses with `import-schema-mismatch`.
3. Import first the ledger whose ids must not change, or import into that ledger. kogworks names sessions, worktrees and branches by item id, so its ledger keeps its ids.
4. Run `rmap ledger import <path>` for each other ledger. If two ledgers hold a roadmap of the same name, the import refuses with `import-roadmap-name-taken` and writes nothing. If a roadmap of the other ledger has a repository that a roadmap here holds, the import refuses with `repository-has-roadmap`.
5. Check the result with `rmap list` and `rmap export`. Then remove each old ledger file, with its `-wal` and `-shm` files.

## Scope

`rmap next`, `rmap ready`, `rmap item list`, `rmap stats` and `rmap export` show only the roadmap of the repository they run in. `--roadmap <name>` shows that roadmap instead, from any directory. Outside a repository that a roadmap records, they show every roadmap.

## Fix requests

When a review of a build asks for changes, `rmap next` lists `request-fixes` for the manager. The manager records what the worker must fix with `rmap fix request <build> --head <sha> --text <text>`, or `--file <path|->`. The request moves the build from `in_review` or `merging` to `fixing`.

`--file` reads plain instructions, or a JSON document that also names the findings to fix. `rmap fix request --help --json` shows the shape of that document. If the request leaves a blocking finding unanswered, rmap refuses the request and lists the finding. This rule covers each `changes` review on the current head that is not dismissed. A finding is answered when the request names it or when the user decided it.

`rmap next` then lists `deliver-fixes` for the controller, with the build's live work or fix session and the fix request's id. Whoever takes the controller actions tells that session to run `rmap fix read <build> --session <name>`. The worker reads the instructions, each finding the request names and each criterion that failed on the request's head, with its note. rmap records the first read by that session, and `rmap next` lists `fix` for the worker from then on. A session that takes the build over has not read the request, so `deliver-fixes` lists again.

The worker pushes the fixes and records them with `rmap report add <build> --session <name> --kind fixed --head <sha>`. If that head differs from the fix request's head, rmap gives each finding the request names the outcome `folded`, decided by whoever requested the fixes, if that was the user or the roadmap's manager. A request by anyone else folds nothing, and `rmap next` lists its findings for triage. A finding that already has an outcome keeps it. The manager can decide a folded finding again with `rmap finding decide`.

`rmap item show` prints the newest fix request in text and every fix request in JSON, each with the ids of its findings, the session that read it and when. `rmap export` lists them under `fix_requests`, and each link to a finding under `fix_request_findings`.

## Follow-ups from findings

`rmap finding decide <finding> --follow-up --reason <text> --file <path|->` turns a review's finding into a proposal of its build. `rmap finding decide --help --json` prints the shape of the proposal document.

When the build closes as `merged`, each proposal becomes an open item. The item links to the build by `discovered_from`. A dropped build creates no item. `rmap proposal list <build>` lists each proposal with its finding and the item it became.

## Usage

```text
Track roadmap items, decisions and reviews for agent sessions

Usage: rmap [OPTIONS] <COMMAND>

Commands:
  init                Create the machine-wide ledger
  new                 Create a roadmap
  list                List the roadmaps
  ready               List the items that can start
  next                List the next action on each started item and decision
  log                 Print the ledger's events
  item                Add, change and move items
  dep                 Add or remove a dependency between items
  stats               Show each roadmap's progress and pace
  pause               Pause a roadmap
  resume              Resume a paused roadmap
  roadmap             Change a roadmap's settings or status
  decision            Propose, settle and read decisions
  ruling              Record and read rulings
  settled             List the accepted decisions and live rulings
  proposal            Record and list follow-up proposals
  report              Record and read session reports
  fix                 Record and read what a build's worker must fix
  review              Start a review session
  pr                  Record reviews and heads on a build's pull request
  finding             Decide the outcome of a review's findings
  session             End sessions and record notices about ended sessions
  export              Print the ledger as JSON
  ledger              Work on the ledger file as a whole
  help                Print the help of a command

Topics:
  decision-document   The JSON document decision propose and revise read
  environment         The environment variables rmap reads
  exit-codes          What each exit code means
  refusals            Every refusal code and what it means

Options:
      --db <PATH>     The ledger file; ~/.local/share/rmap/ledger.db, or
                      rmap/ledger.db under XDG_DATA_HOME, by default [env:
                      RMAP_DB]
      --actor <NAME>  Who runs the command; RMAP_ACTOR, then USER, by default
  -j, --json          Print JSON [env: RMAP_JSON]
  -h, --help          Print help
  -V, --version       Print version

More help:
  Run rmap help <topic> to read a topic, and rmap <command> --help for a
  command's flags and refusals.
```
