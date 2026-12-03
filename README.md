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
for task in tasks/*.knv; do knave lint "$task"; done
knave task ledelint
knave test
```

## Usage

```text
Track roadmap items, decisions and reviews for agent sessions

Usage: rmap [OPTIONS] <COMMAND>

Commands:
  init                Create the ledger for this repository
  new                 Create a roadmap
  list                List the roadmaps
  ready               List the items that can start
  next                List the next action on each open item and decision
  log                 Print the ledger's events
  item                Add, change and move items
  dep                 Add or remove a dependency between items
  graph               Print the roadmaps as a Mermaid flowchart
  stats               Show each roadmap's progress and pace
  pause               Pause a roadmap
  resume              Resume a paused roadmap
  roadmap             Change a roadmap's settings
  decision            Propose, settle and read decisions
  ruling              Record and read rulings
  settled             List the accepted decisions and live rulings
  proposal            Record and list follow-up proposals
  report              Record and read session reports
  review              Start a review session
  pr                  Record reviews and heads on a build's pull request
  session             End live sessions
  export              Print the whole ledger as JSON
  help                Print the help of a command

Options:
      --db <PATH>     The ledger file; ledger.db in the git directory by default
      --actor <NAME>  Who runs the command; RMAP_ACTOR, then USER, by default
      --json          Print JSON [env: RMAP_JSON]
  -h, --help          Print help
```

## Stats

`rmap stats` reports each roadmap's progress and pace. `--roadmap <name>` limits the report to one roadmap. The command computes every number on each call and changes nothing in the ledger. Epics count in no figure.

The text output starts each roadmap with its name, its percent and a 20-cell bar. The lines after the bar give the same numbers as the JSON.

`rmap stats --json` prints an object with these keys:

| Key | Value |
| --- | --- |
| `schema_version` | The output schema version, as in every JSON output. |
| `stats` | One object per roadmap, in the order `rmap list` gives. |

Each object in `stats` has these keys:

| Key | Value |
| --- | --- |
| `roadmap` | The roadmap's name. |
| `computed_at` | The UTC time the numbers were computed at. |
| `items.statuses` | One count per status, keyed by the status name that `rmap item list` shows. |
| `items.live` | The items that are not dropped. |
| `items.finished` | The live items that are merged or accepted. |
| `items.left` | `live` minus `finished`. |
| `items.percent` | `finished` divided by `live`, as a whole percent rounded down. The percent is 0 when no item is live. |
| `merges_per_day` | 7 objects, oldest first, one per UTC day of the last 7 days, today included. Each has `day`, as `YYYY-MM-DD`, and `count`, the items merged or accepted that day. |
| `merges_per_hour` | 6 objects, oldest first, one per clock hour of the last 6 hours, the current hour included. Each has `hour`, as `YYYY-MM-DDTHH:00:00Z`, and `count`. |
| `hourly_median_7d` | The median of the 168 hourly merge counts of the last 7 days. |
| `recent_builds.count` | The merged builds measured: the last 20 by merge time. A roadmap with fewer merged builds measures them all. |
| `recent_builds.median_dispatch_to_merge_seconds` | The median whole seconds from a build's first dispatch to its merge, or null. |
| `recent_builds.median_review_rounds` | The median number of reviews recorded on each build's pull request, carried verdicts excluded, or null. |
| `recent_builds.phase_shares` | The share of the builds' time in each phase, as numbers from 0 to 1 that sum to 1. The keys are `building`, `awaiting_review`, `review`, `fixing` and `merging`. The value is null when no measured build has time in a phase. |
| `decisions.proposed` | The proposed decisions. |
| `decisions.oldest_proposed_age_seconds` | The age in seconds of the oldest proposed decision, or null. |

A median of an even count is the mean of the two middle values. Each phase covers one status: `building` covers `dispatched`, `awaiting_review` covers `reported`, and `review` covers `in_review`. The `fixing` and `merging` phases cover the status of the same name.
