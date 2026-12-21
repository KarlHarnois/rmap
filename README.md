# rmap

rmap is a CLI that tracks roadmap items in a SQLite ledger and shows which are ready to start.

## Install

Enable [flakes](https://nixos.wiki/wiki/Flakes) in [Nix](https://nixos.org/download/), then run:

```
nix profile add github:KarlHarnois/rmap
```

Without Nix, install [Rust](https://rustup.rs) and [knave](https://crates.io/crates/knave) 0.22.0, then run `knave build`. The build writes the binary to `target/knave/rmap/rmap`.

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

## Usage

```text
Track roadmap items, decisions and reviews for agent sessions

Usage: rmap [OPTIONS] <COMMAND>

Commands:
  init                Create the ledger for this repository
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
  review              Start a review session
  pr                  Record reviews and heads on a build's pull request
  session             End sessions and record notices about ended sessions
  export              Print the whole ledger as JSON
  help                Print the help of a command

Topics:
  decision-document   The JSON document decision propose and revise read
  environment         The environment variables rmap reads
  exit-codes          What each exit code means
  refusals            Every refusal code and what it means

Options:
      --db <PATH>     The ledger file; ledger.db in the git directory by default
      --actor <NAME>  Who runs the command; RMAP_ACTOR, then USER, by default
      --json          Print JSON [env: RMAP_JSON]
  -h, --help          Print help
  -V, --version       Print version

More help:
  Run rmap help <topic> to read a topic, and rmap <command> --help for a
  command's flags and refusals.
```
