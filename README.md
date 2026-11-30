# rmap

rmap is a CLI that tracks roadmap items in a SQLite ledger and shows which are ready to start.

## Install

Enable [flakes](https://nixos.wiki/wiki/Flakes) in [Nix](https://nixos.org/download/), then run:

```sh
nix profile add github:KarlHarnois/rmap
```

Without Nix, install [Rust](https://rustup.rs) and [knave](https://crates.io/crates/knave) 0.21.0, then run `knave build`. The build writes the binary to `target/knave/rmap/rmap`.

## Develop

Run these checks before you push:

```sh
knave check
knave fmt --check
knave lint
for task in tasks/*.knv; do knave lint "$task"; done
knave task ledelint
knave test
```

## Usage

```text
Usage: rmap [--db <path>] [--actor <name>] [--json] [--help] <command> <operands> [--<flag> <value>]

Commands:
  help
    Prints this help.
  init
    Creates the ledger for this repository, as ledger.db in its git directory. Pass --db to keep it elsewhere, and pass the same --db to every command.
  new <name> --manager <session>
    Creates a roadmap that a manager session runs.
  list
    Lists the roadmaps.
  ready [--roadmap <name>] [--limit <whole number, at least 1>]
    Lists the items that can start, and what holds back the others. With --limit, picks up to that many ready items.
  next [--roadmap <name>] [--manager <session>] [--taken-by controller|manager|worker|user]
    Lists the next action for each open item, each proposed decision, and each settled decision or superseding ruling the roadmap's manager has not read, and who takes it. Each actor names a role. The controller takes the mechanical steps, which a person, the manager session or a program may take. The manager takes the judgment steps. The worker does the work, the fixes and the live review. The user is the owner. Until a controller runs, the manager takes controller actions. The manager asks an unanswered decision, the user answers an asked one, and a rejected decision that holds an item sends it back for a replan. A build's review step follows its pull request's current head: review when a reviewer must start, with the kind of review needed when the roadmap requires a design review, behavior first and design once the behavior review approves and every criterion is met, review with the live review session's name when one is live, send-fixes for the manager when a reviewer asked for changes on that head and the manager did not dismiss that review, and verify when the head is approved but acceptance criteria still need verdicts. While a stop decision the build raised has been asked and is not yet answered, even after a revise, the build lists only await-decision for the user, and once the owner rejects it, only replan for the manager. A decision entry lists its options' ids and effects. When the owner accepts or rejects a decision, or a ruling supersedes another, deliver-decision or deliver-ruling names the manager session for the controller, who tells that session to run `rmap decision read` or `rmap ruling read` and records each notice with `rmap decision notify` or `rmap ruling notify`. Each deliver line shows the last notice time, or none. The manager's first read ends the delivery. Each item's lines name the notices about it recorded with `rmap item notify`, and each proposed decision's lines those recorded with `rmap decision notify --notice`: each kind with its count and last time. The notices cover only the current lines: when an item's or a decision's lines change their actions or actors, its notices are cleared. With --taken-by, it keeps only the lines that actor takes. A manager with no roadmaps gives an empty list, not an error.
  log [--item <id>] [--decision <id>] [--since <event id>]
    Prints the events, for one item, for one decision or after one event id when given.
  item add --roadmap <name> --title <text> [--description <text>] [--description-file <path|->] [--criterion <text>] [--criteria-file <path|->] --kind epic|research|design|build [--parent <epic id>] [--after <ids, comma-separated>] [--from <id>] [--origin planned|user-bug|follow-up] [--priority <0 (highest) to 4 (lowest), default 2>] [--exclusive]
    Adds an item to a roadmap. Every item needs a description and at least one acceptance criterion, for example "WHEN I run item show, rmap SHALL print the acceptance criteria." Repeat --criterion for each one, or read one per non-blank line from --criteria-file. An exclusive item runs alone across every roadmap.
  item list [--roadmap <name>]
    Lists the items.
  item show <id>
    Shows one item with its dependencies, the latest verdict on each acceptance criterion, a carried verdict with the head it came from and the carry's reason, its pull request, the decisions it raised with their options' ids and effects and the chosen option, and each kind of notice about it sent to the roadmap's manager with its count and last time.
  item edit <id> [--title <text>] [--priority <0 (highest) to 4 (lowest)>] [--description <text>] [--description-file <path|->] [--criterion <text>] [--criteria-file <path|->] [--exclusive] [--not-exclusive]
    Changes an item's title, priority, description, acceptance criteria or exclusivity. Give at least one of the flags. --criterion and --criteria-file replace the whole list. Give only one of --exclusive or --not-exclusive. A finished item takes only a description or criteria change.
  item verify <id> <position> [--met] [--failed] --reviewer <session> [--head <commit sha>] [--note <text>]
    Records a reviewer session's verdict on one acceptance criterion: --met or --failed, by a live review session of the item that is not the item's work or fix session and not the roadmap's manager. A build needs --head, the pull request's current head. The latest verdict on each criterion counts, and a verdict on an older head stops counting when the head moves, unless pr carry copies it to the new head.
  item claim <id> --session <name> [--branch <name>] [--base <branch>]
    Gives a ready item with at least one acceptance criterion to a new session and marks it dispatched. The branch defaults to the session name and the base to the repository's default branch.
  item advance <id> <open|dispatched|reported|in_review|fixing|merging|merged|accepted|dropped> [--kind build]
    Moves an item to another status. A research or design item reaches reported only through a done report, and a build reaches in_review only through a done or fixed report or pr head. A build moves to merging only when the reviews on its pull request's head approve it and every acceptance criterion has a met verdict on that head. Among each reviewer's latest verdict on the head that the manager did not dismiss, approval needs one approve and no changes. When the roadmap requires a design review, it needs that of the behavior reviews and of the design reviews, and an accepted merge-without-design-review option on that head stands in for the design approval. It closes as merged only when that still holds.
  item close <id>
    Marks a merging build merged once the reviews on its pull request's head still approve it and every acceptance criterion still has a met verdict on that head, or a reported research or design item accepted.
  item drop <id> --reason <text>
    Drops an item and records the reason.
  dep add <item> <on>
    Makes an item come after another.
  dep rm <item> <on>
    Removes the dependency between two items.
  graph [--roadmap <name>] [--all] [--level item|epic|roadmap] [--format mermaid]
    Prints the roadmaps, their items and dependencies as a Mermaid flowchart. Merged items show only with --all. --level epic or roadmap draws one node per epic or roadmap.
  item block <id> --external <text>
    Records what an open item or an unfinished epic waits on outside the ledger. An epic's blocker holds its open children.
  item unblock <id> --external <blocker id> [--note <text>]
    Clears an external blocker the item recorded, with an optional note.
  item notify <id> --session <manager session> --notice <kind>
    Records that the roadmap's manager session was sent a notice of one kind about an unfinished item, at the current time, and shows the item. A controller uses it for a notice that asks the manager for an rmap change, such as a merge failure or a stall notice. rmap keeps, per item and notice kind, the latest notice time and the number of notices since the item's lines in rmap next last changed their actions or actors. Such a change clears the item's notices, so the next one counts 1. rmap item show and rmap next show them, and the log keeps each notice. A kind is lowercase letters and digits in words joined by single hyphens, starts with a letter, and has at most 40 characters, such as merge-failure. It refuses a session that is not the roadmap's manager, an unknown item and a finished item.
  pause <name>
    Pauses a roadmap: its open items wait, while work already started continues.
  resume <name>
    Resumes a paused roadmap.
  roadmap set <name> [--max-active <whole number, at least 1>] [--no-max-active] [--manager <session>] [--design-review required|off] [--max-design-rounds <whole number, at least 1>] [--no-max-design-rounds]
    Caps how many of a roadmap's items may be active at once, or clears the cap with --no-max-active. Active means dispatched, reported, in review, fixing or merging, and epics never count. While a roadmap has that many active items, rmap ready lists its other startable items as blocked at capacity and rmap item claim refuses them. --manager names the session that now manages the roadmap, for a manager that was renamed or replaced; every rule and command that reads the roadmap's manager, such as rmap next --manager, uses the new name. Unread deliveries move to the new manager with no notice recorded, and the notices about the roadmap's items and proposed decisions are cleared, since the notices went to the former one. --design-review required, the default for every roadmap, makes each build need an approving behavior review and an approving design review on its pull request's current head before it merges. With off, one approving review of either kind is enough. --max-design-rounds stops a build's design reviews after that many design reviews that asked for changes since its last approving design review or its last accepted stop, and --no-max-design-rounds clears the limit. While the design review is required, a design review whose blocking findings do not fall below the previous one's also stops them. A stop raises a decision for the owner; see `rmap pr review`. Give at least one of the flags; given together, they change the roadmap in one transaction.
  decision propose --roadmap <name> --file <path|-> [--item <id>] [--blocks <ids, comma-separated>] [--supersedes <decision id>]
    Proposes a decision for the owner to settle, read from the JSON document in --file (- reads stdin). It needs at least 2 options. id, description, pros, cons, skips and effect may be left out, and keys the document shape does not list are ignored. An option's id stays with it through every revision and reorder: give one, a lowercase letter followed by lowercase letters, digits or dashes, or rmap generates one. The recommendation names its option by option_id, by number, or both, and option_id wins. An effect is what rmap applies to the raising item when the owner accepts that option: merge-without-design-review waives the design review on the pull request head the build had at the proposal, another-design-round sends the findings back for fixes and lets the next design review that asks for changes raise a new stop, and drop drops the item. An effect needs --item, and the two design effects need a build, merge-without-design-review one with a pull request. --item names the item that raised it, --blocks the open items or unfinished epics of its roadmap that wait on it, --supersedes the decision it would replace: accepted, or rejected in the same roadmap.
    Document:
      {
        "context": "<text>",
        "options": [
          {
            "cons": [
              "<text>"
            ],
            "description": "<text, may be left out>",
            "effect": "drop",
            "id": "<option id, may be left out>",
            "pros": [
              "<text>"
            ],
            "skips": [
              "<proposal id>"
            ],
            "title": "<text>"
          }
        ],
        "recommendation": {
          "option": 1,
          "option_id": "<option id, may be left out, wins over option>",
          "reason": "<text>"
        },
        "title": "<text>"
      }
  decision revise <id> --file <path|-> [--supersedes <decision id>] [--no-supersedes]
    Replaces the title, context, options and recommendation of a proposed decision with the JSON document in --file (- reads stdin), the same shape propose takes, and clears when it was asked. An option keeps its id when the document gives it, and an option without one gets a new id. Once the decision was asked, a revision must keep the same option ids with the same effects, and may reword or reorder them. The output of `decision show --json` is accepted as is. --supersedes retargets the decision it would replace, under the same rule, and --no-supersedes removes the link. The two flags cannot be given together.
    Document:
      {
        "context": "<text>",
        "options": [
          {
            "cons": [
              "<text>"
            ],
            "description": "<text, may be left out>",
            "effect": "drop",
            "id": "<option id, may be left out>",
            "pros": [
              "<text>"
            ],
            "skips": [
              "<proposal id>"
            ],
            "title": "<text>"
          }
        ],
        "recommendation": {
          "option": 1,
          "option_id": "<option id, may be left out, wins over option>",
          "reason": "<text>"
        },
        "title": "<text>"
      }
  decision show <id>
    Shows one decision with its options, their ids and effects, the recommendation, the head it was raised on, the outcome with the chosen option's id, and each kind of notice about it sent to the roadmap's manager with its count and last time.
  decision read <id> --session <name>
    Shows one decision with its outcome and consequences to the session that reads it. When the roadmap's manager session reads a settled decision for the first time, it records the read, and rmap next stops listing deliver-decision for it. A read by another session shows the decision and records nothing.
  decision notify <id> --session <name> [--notice <kind>]
    Records that the roadmap's manager session was sent a notice about a decision, at the current time, and shows the decision. Without --notice, it is a notice of a settled decision waiting for its read. A later notice replaces the time, and the log keeps each one. A notice is not a read: rmap next keeps listing deliver-decision, with the last notice time, until the manager reads the decision. With --notice, it is a notice of one kind about a proposed decision, such as a request to ask it or a reminder that it waits on the owner. rmap keeps, per decision and notice kind, the number of notices and the latest time, as item notify does for an item; decision show and rmap next show them, and the log keeps each notice. It refuses a session that is not the roadmap's manager, a decision that is no longer proposed with --notice, and without --notice a decision rmap next does not list for delivery.
  decision list [--roadmap <name>] [--status proposed|accepted|rejected|deprecated|superseded] [--item <id>]
    Lists the decisions in every status, oldest first. --item keeps those the item raised or that block it.
  decision ask <id>
    Puts a proposed decision to the owner. It needs at least 2 options and can be asked once, until a revision clears the ask.
  decision accept <id> --option <option id or number> --justification <text> --consequences <text>
    Accepts a proposed decision with one of its options, named by its id or its number, and records who decided, why, and the chosen option's id. In the same call, rmap applies the chosen option's effect: drop drops the raising item with the justification as its reason, and the design effects change what rmap next lists for it. When the decision supersedes another, that one becomes superseded in the same call. The accepted decision waits for the roadmap's manager to read it.
  decision reject <id> --reason <text>
    Rejects a proposed decision and records the reason. The rejected decision waits for the roadmap's manager to read it.
  decision deprecate <id> --reason <text>
    Deprecates an accepted decision and records the reason.
  decision block <id> <item>
    Makes a proposed decision hold an open item or an unfinished epic of its roadmap; an epic holds all its open children, including ones added later.
  decision unblock <id> <item>
    Removes an item from what a decision blocks, in any decision status.
  ruling add --item <id> --question <text> --choice <text> --reason <text> [--supersedes <ruling id>]
    Records a ruling: the question, the choice made without asking the owner, and why. Rulings never change; --supersedes names the ruling this one corrects, and a ruling takes at most one successor. A superseding ruling waits for the roadmap's manager to read it.
  ruling list [--roadmap <name>] [--item <id>] [--all]
    Lists the rulings, oldest first. Superseded rulings show only with --all.
  ruling show <id>
    Shows one ruling.
  ruling read <id> --session <name>
    Shows one ruling to the session that reads it. When the roadmap's manager session reads a superseding ruling for the first time, it records the read, and rmap next stops listing deliver-ruling for it. A read by another session shows the ruling and records nothing.
  ruling notify <id> --session <name>
    Records that the roadmap's manager session was sent a notice of a superseding ruling waiting for its read, at the current time, and shows the ruling. A later notice replaces the time, and the log keeps each one. A notice is not a read: rmap next keeps listing deliver-ruling, with the last notice time, until the manager reads the ruling. It refuses a session that is not the roadmap's manager, and a ruling rmap next does not list for delivery.
  settled [--roadmap <name>]
    Lists the accepted decisions and the rulings nothing supersedes, for every roadmap by default. Read it before proposing anything.
  export
    Prints the whole ledger as one JSON document, with or without --json: every roadmap, item, acceptance criterion, criterion verdict, dependency, session, report, pull request, review with its dismissal, review finding with its rebuttal, accepted dismissal, decision, decision option, decision option point, decision block, decision notice, item notice, proposal, proposal criterion, proposal dependency, option skip, ruling and event.
  proposal add <source> --file <path|-> --session <name>
    Records one document of the follow-up items a research or design item's report proposes. Every proposal needs an id, a title, a kind, a priority, a description and at least one acceptance criterion. after names other proposals in the same document or items in the ledger it comes after, and decision links it to one option, by its option_id, of a decision the source item raised. The document replaces the source item's proposals, all or nothing, and only the item's live session or the roadmap's manager records them.
    Document:
      {
        "proposals": [
          {
            "after": [
              "<proposal id or item id>"
            ],
            "criteria": [
              "<text>"
            ],
            "decision": {
              "id": "<decision id>",
              "option_id": "<option id>"
            },
            "description": "<text>",
            "id": "<text>",
            "kind": "build",
            "priority": 2,
            "title": "<text>"
          }
        ]
      }
  proposal list <source>
    Lists the follow-up proposals a research or design item's report makes, and the items each became once the item closed.
  report list [--item <id>] [--unread]
    Lists the reports, oldest first. --item keeps those on one item, --unread those not read yet.
  report show <id>
    Shows one report with its body.
  report read <id>
    Marks a report read. Reading the done report of a research or design item ends the session that sent it, if it is still live.
  report <item> --session <name> --kind done|fixed|question [--text <text>] [--file <path|->] [--pr <number>] [--head <commit sha>]
    Records a report from the item's live session, with its body in --text, or in --file (- reads stdin). done moves a dispatched research or design item to reported, and a dispatched build to in_review with its pull request in --pr and its head in --head. fixed moves a fixing build to in_review with the head it pushed in --head, and a build with no pull request yet attaches one there with --pr. question leaves the status as it is.
  review start <item> --session <name> [--kind behavior|design]
    Starts a live review session on a build that is in_review, so the reviewer can record its verdict with pr review, and lists the findings of the pull request's earlier reviews so the reviewer can check them, and each dismissed review on the current head with who dismissed it, when and why. A live work or fix session and one live review session may run together. --kind records whether the session runs a behavior or a design review, and its pr review must then give the same --kind.
  pr review <item> --verdict changes|approve --kind behavior|design --head <commit sha> --reviewer <session> [--findings <path|->] [--accepts-dismissal <review id>]
    Records a review of the build's pull request at --head, which must be the pull request's current head in the ledger, by the reviewer session's live review session, and ends that session. A session started with --kind must record that same kind. It never moves the item. --findings reads the review's findings from a JSON document (- reads stdin): each has a kind, blocking or non-blocking, and a text, and may name a file and, with a file, a line. An approve holds no blocking finding. A changes verdict holds at least one, unless it is a behavior review whose session's latest verdict on some criterion is failed on the head. On a head with a dismissed review, a changes verdict answers each dismissal once: by a blocking finding that gives rebuts, the dismissed review's id, and a rebuttal, or by --accepts-dismissal with that id, repeated once per dismissal. An approve needs neither. A refused review writes nothing and leaves the review session live. The build moves to merging, and closes as merged, only when the reviews on the head approve it, as `rmap item advance` describes. A design review that asks for changes stops the build's design reviews when the build reaches the roadmap's max design rounds, or, with the design review required, when its blocking findings do not fall below the previous round's. Rounds count from the later of the build's latest approving design review and its latest accepted stop, and an accepted another-design-round allows one round. The stop raises a decision in the same call, raised by the build, asked of the owner, with the options merge, another-round and drop and their effects, and the reply names it.
    Document:
      {
        "findings": [
          {
            "file": "<path>",
            "kind": "blocking",
            "line": 12,
            "rebuts": 3,
            "rebuttal": "<text>",
            "text": "<text>"
          }
        ]
      }
  pr dismiss <item> --review <review id> --reason <text> --by <session>
    Dismisses a changes review of the build's pull request, by its id, with a reason, while the build is in_review. Only the roadmap's manager session, named by --by, may dismiss, and never a work or fix session of the item. The review stays in the history, but its verdict stops counting toward approval on its head, as if the head had moved. A dismissal never approves: the build still needs an approve from a reviewer on that head, so a fresh reviewer reviews the same head. The reviewer whose review was dismissed may not review that head again. The manager may dismiss at most one review per head; a second dismissal on that head needs --actor user.
  pr head <item> <commit sha>
    Records a new head for the build's pull request when its branch moved without a fixed report, and moves an in_review or merging build back to in_review. Any live review session ends as superseded, and reviews and criterion verdicts on older heads stop counting toward its approval, unless pr carry copies them to the new head.
  pr carry <item> --from <commit sha> --to <commit sha> --reason <text>
    Carries a build's verdicts from --from, the head of its pull request's latest review, to --to, the current head that pr head recorded, when the caller has checked that --to only merges the base branch cleanly into --from. rmap does not read the repository, so that check is the caller's. Each reviewer's latest review on --from that the manager did not dismiss, and each criterion's latest verdict on --from, are copied to --to, marked with the source head and --reason, and count toward approval and acceptance criteria as if given on --to. It is refused when --from has no approve or a reviewer's latest verdict there that the manager did not dismiss asks for changes, when --to already has a review or criterion verdict, when a review session is live, or when --reason is blank. It never moves the item.
  pr show <item>
    Shows the build's pull request with its reviews and their findings, each dismissed review with who dismissed it, when and why, each carried review with the head it came from and the carry's reason, whether the reviews approve its head, and each live or ended review session with the kind it started with.
  session end <name> --reason abandoned
    Ends a live session by name. The only reason it records today is abandoned.

Environment:
  RMAP_JSON   Set to 1 to print JSON, as --json does.
  RMAP_ACTOR  Names the actor when --actor is not given.
  USER        Names the actor when neither --actor nor RMAP_ACTOR is given.

Exit codes:
  0  The command ran.
  1  The ledger refused the command. The error holds a code and a message.
  2  The call cannot be completed. The error has the code usage when the arguments match no command or a decision's --file cannot be read or holds no proposal, no-repository when no --db was given outside a git repository, no-ledger when no ledger exists at the path yet, description-unreadable when a --description-file or stdin read fails, or report-unreadable when a report's --file or stdin read fails.
  3  The database could not be opened, read or written. The error has the code busy when the wait for the lock timed out, ledger-too-new when a newer rmap migrated the ledger, otherwise database.

Refusal codes:
  roadmap-not-found                 No roadmap has that name.
  roadmap-exists                    A roadmap already has that name.
  roadmap-already-paused            A pause changes nothing: the roadmap is already paused.
  roadmap-not-paused                A resume changes nothing: the roadmap is not paused.
  max-active-out-of-range           A max active must be at least 1.
  max-design-rounds-out-of-range    A max design rounds must be at least 1.
  manager-unchanged                 A manager change changes nothing: the session already manages the roadmap.
  blank-manager                     A roadmap's manager needs a session name.
  item-not-found                    No item has that id.
  item-closed                       A merged, accepted or dropped item is closed.
  exclusive-not-open                Only an open item can become exclusive. The error names the item's status.
  description-required              An item needs a description.
  criteria-required                 An item needs at least one acceptance criterion.
  blank-criterion                   An acceptance criterion cannot be blank.
  parent-not-epic                   The parent is not an epic.
  parent-in-other-roadmap           The parent belongs to another roadmap.
  epic-has-parent                   An epic cannot have a parent.
  priority-out-of-range             A priority must be from 0 (highest) to 4 (lowest).
  epic-status-computed              An epic's status comes from its children, so no command moves it.
  invalid-kind-change               Only an advance to dispatched can turn an item into a build.
  invalid-transition                The transition table has no such move for this item.
  not-ready                         The item is blocked. The error lists whether the roadmap is paused, its capacity, its blockers, its dropped_blockers, its blocking_decisions, its external_blockers and its exclusive_hold.
  cycle                             The dependency would close a cycle of blocks dependencies.
  dep-exists                        The blocks dependency already exists.
  dep-not-found                     No such blocks dependency exists.
  decision-not-found                No decision has that id.
  decision-frozen                   Only a proposed decision can change.
  decision-incomplete               A proposal needs a title, a context, at least 2 options with titles, and a recommendation that names one of them with a reason.
  invalid-decision-transition       The transition table has no such move for this decision.
  option-not-found                  The decision has no option with that id or number.
  already-asked                     The decision was already put to the owner.
  not-blockable                     Only an open item or an unfinished epic can take a blocker.
  decision-in-other-roadmap         The item belongs to another roadmap than the decision.
  decision-block-exists             The decision already blocks that item.
  decision-block-not-found          The decision does not block that item.
  supersede-target-not-accepted     Only a decision that is accepted, or rejected in the same roadmap, can be superseded.
  ruling-not-found                  No ruling has that id.
  ruling-superseded                 The ruling was already superseded, and a ruling has one successor at most.
  session-busy                      A live session already has that name.
  session-not-live                  No live session has that name.
  session-not-claimant              The session is not the item's live session.
  report-empty                      A report needs a body.
  report-not-found                  No report has that id.
  report-already-read               The report was already read.
  pr-required                       A done report on a build, or a fixed report on a build with no pull request yet, needs --pr and --head.
  head-required                     A fixed report on a build needs --head.
  pr-not-allowed                    Only a done or fixed report on a build takes --pr or --head, and --pr only when the build has no pull request yet.
  pr-number-taken                   Another item already has a pull request with that number.
  pr-not-found                      The item has no pull request.
  invalid-head                      A head is a full 40-character commit SHA in lowercase hex.
  head-not-current                  A review names a head other than the pull request's current head in the ledger.
  head-unchanged                    pr head names the head the pull request is already at.
  reviewer-is-worker                The reviewer is a work or fix session of the item, live or ended.
  reviewer-not-fresh                The reviewer already reviewed another head of the same pull request. A new head needs a new reviewer. The error names the reviewer, the head it reviewed and the head it tried.
  review-not-in-review              A review can start only while the item is in_review.
  review-already-live               The item already has a live review session.
  review-session-required           The reviewer has no live review session for this item. Start one with review start.
  review-kind-mismatch              The reviewer started its review session with one --kind and records its verdict with the other. The error names the reviewer, the started_kind and the recorded_kind.
  blank-finding                     A finding in the findings document of pr review has blank text. The error names the finding by its place in the document.
  finding-line-without-file         A finding in the findings document of pr review gives a line and no file. The error names the finding by its place in the document.
  invalid-finding-line              A finding in the findings document of pr review gives a line below 1. The error names the finding by its place in the document.
  approve-with-blocking-finding     An approve holds a blocking finding.
  changes-without-blocking-finding  A changes verdict holds no blocking finding. A behavior review may leave it out only when its review session's latest verdict on some criterion is failed on the head. A design review always needs one.
  not-approved                      Among each reviewer's latest verdict on the pull request's head, none approves or one asks for changes. The error lists the head, approved_by, changes_requested and stale_heads.
  dismisser-is-worker               The session that dismisses a review is a work or fix session of the item, live or ended.
  dismisser-not-manager             Only the roadmap's manager session may dismiss a review. The error names the session and the manager.
  blank-dismissal-reason            pr dismiss needs a --reason that is not blank.
  review-not-found                  No review has that id.
  review-of-other-item              The review belongs to another item's pull request. The error names the review and its item.
  review-already-dismissed          The review is already dismissed.
  dismissal-of-approve              The review approves. Only a changes review may be dismissed. The error names the review.
  dismissal-not-in-review           A review can be dismissed only while the build is in_review. The error names the item and its status.
  reviewer-dismissed                The manager dismissed this reviewer's review on the head, so the reviewer may not review that head again. A fresh reviewer must. The error names the reviewer and the head.
  second-dismissal-on-head          The manager may dismiss at most one review per head. A second dismissal on that head needs --actor user. The error names the head and the review already dismissed on it.
  dismissal-unaddressed             A changes verdict on a head with a dismissal leaves that dismissal unanswered. Answer it with a blocking finding that carries rebuts and a rebuttal, or with --accepts-dismissal. The error names the dismissed review.
  dismissal-addressed-twice         A review answers one dismissed review more than once, by two rebuttals, two --accepts-dismissal, or one of each. The error names the dismissed review.
  not-a-dismissal                   A rebuttal or --accepts-dismissal names a review that is not a dismissed review of the head under review. The error names the review.
  blank-rebuttal                    A finding in the findings document of pr review gives rebuts with a blank or missing rebuttal. The error names the finding by its place in the document.
  rebuttal-without-review           A finding in the findings document of pr review gives a rebuttal without rebuts. The error names the finding by its place in the document.
  rebuttal-on-non-blocking          A non-blocking finding in the findings document of pr review rebuts a review. Only a blocking finding may. The error names the finding by its place in the document.
  invalid-option-id                 An option id starts with a lowercase letter and holds only lowercase letters, digits and dashes. The error names the id.
  duplicate-option-id               Two options of one decision share an id. The error names the id.
  options-frozen                    The decision was asked, so a revise must keep the same option ids with the same effects. It may still reword, reorder and change everything else.
  effect-without-item               An option with an effect needs a decision raised by an item, with --item.
  design-effect-not-build           merge-without-design-review and another-design-round need a decision raised by a build. The error names the item.
  merge-effect-without-head         merge-without-design-review needs the raising build to have a pull request, whose head at the proposal it waives the design review for. The error names the item.
  blank-carry-reason                pr carry needs a non-blank --reason.
  carry-target-not-current          pr carry --to names a head other than the pull request's current head in the ledger. Record the new head with pr head first.
  carry-during-review               A review session is live on the item, so pr carry carries nothing.
  carry-target-reviewed             The --to head already has a review or a criterion verdict, carried or given.
  carry-source-not-latest           pr carry --from names a head other than the head of the pull request's latest review.
  carry-source-not-approved         Among each reviewer's latest verdict on the --from head, none approves or one asks for changes.
  criteria-unmet                    A build needs a met verdict on the pull request's current head for every acceptance criterion before it can move to merging. The error lists each criterion without one or with failed.
  verifier-not-reviewer             The verifier has no live review session for this item. Start one with review start.
  verifier-is-worker                The verifier is a work or fix session of the item, live or ended.
  verifier-is-manager               The verifier is the roadmap's manager session.
  criterion-not-found               The item has no acceptance criterion at that position.
  verdict-head-required             A criterion verdict on a build needs --head.
  verdict-head-not-current          The criterion verdict names a head other than the pull request's current head. The error names both heads.
  decisions-pending                 An item cannot close while a decision it raised is proposed or rejected. The error lists those decisions.
  proposal-incomplete               A proposal needs an id, a title, a description, at least one acceptance criterion, a priority from 0 to 4, and no epic kind when the source belongs to an epic.
  proposal-duplicate                Two proposals in one document share an id.
  proposal-target-not-found         A proposal comes after an id that is neither a proposal in the document nor an item in the ledger.
  proposal-cycle                    The proposals come after each other in a cycle.
  proposal-source-kind              Only a research or design item records proposals.
  proposal-writer                   Only the source item's live session or the roadmap's manager records its proposals.
  proposal-decision-not-raised      A proposal links to a decision the source item did not raise.
  unknown-skip                      A chosen option of an accepted decision skips a proposal id the closing item does not have. The error names the decision, the option and the unknown ids.
  blank-external-blocker            An external blocker needs a text.
  external-blocker-not-found        No external blocker has that id.
  external-blocker-cleared          The external blocker was already cleared.
  external-blocker-in-other-item    The external blocker belongs to another item.
  delivery-not-listed               The decision or ruling does not wait for the roadmap's manager to read it, so rmap next lists no delivery to notify.
  notice-not-manager                Only the roadmap's manager session can be sent a notice of a delivery, or about an item or a proposed decision.
  notice-kind-invalid               A notice kind is lowercase letters and digits in words joined by single hyphens, starts with a letter, and has at most 40 characters, such as merge-failure.
  notice-decision-settled           A notice of a kind about a decision goes only to a proposed decision. A settled decision waits for the manager's read: notify it without --notice.
```
