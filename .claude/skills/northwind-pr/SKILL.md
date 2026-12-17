---
name: northwind-pr
description: Write a pull request description for the current branch in the Northwind team's required format (title, What changed, How I verified it, Acceptance criteria, Deliberately not done), built from the branch diff, git log and ticket. Use when the user asks for a Northwind PR description, a PR write-up or a PR body, or invokes /northwind-pr.
---

# /northwind-pr

Write the pull request description for the work in this branch, in the team's format. Every claim in it must trace back to the diff, the log, the ticket, or a command that was actually run.

## What to do

### 1. Read before writing anything

Collect all of these before you draft a word:

- **Ticket ID.** Take it from the branch name (`NWP-101-export-options` gives `NWP-101`), or else from the commit subjects. If neither has one, ask the user. Do not invent one.
- **The diff.** Run `git diff main...HEAD --stat`, then read the full `git diff main...HEAD`. That is what actually changed.
- **The log.** Run `git log main..HEAD --oneline` to see how the work was sequenced, and note any commits that are not part of the ticket.
- **The ticket.** Read `docs/tickets/<TICKET-ID>.md`. Copy its acceptance criteria word for word, and note its out-of-scope list and its team notes.
- **The spec, if there is one.** Read `docs/specs/<TICKET-ID>-*.md` for what was planned and where the build departed from it.

If `main` is behind the branch's real base (for example in a fork), use `git merge-base HEAD main` and say which base you diffed against.

### 2. Collect the verification evidence

Only these count as evidence:

- commands run in this session, together with the output they actually printed;
- output the user pastes or describes as having run themselves.

For each check, record the exact command and the summary line it printed (for example `Tests  37 passed (37)`). For a browser check, record what was clicked, what appeared, and whether a person or an automated script did it.

If an obvious check has not been run, such as `npm test` in `build-battle/merchant-console`, offer to run it now and use its real output. If the user declines, or the check cannot be run (for example a manual click-through), leave it out of "How I verified it" and list it under "Deliberately not done" as not verified.

### 3. Check each acceptance criterion against the code

Go through the ticket's criteria one at a time. For each, find the code in the diff that meets it, or establish that nothing does.

- **Met:** tick it, and point to the evidence from step 2 if there is any.
- **Partial:** leave it unticked and add a note saying which half is done and which is not.
- **Not met:** leave it unticked, and say so in the note.

Intending to meet a criterion is not meeting it.

### 4. Write the description

Use exactly this format:

```markdown
**Title:** <TICKET-ID>: <what it does>

## What changed

<One plain-language paragraph: what the app can do now that it could not before. Not a list of files; the diff already is one.>

## How I verified it

<Each command that was actually run, followed by the output it actually printed, usually the summary line. Then what was clicked and what appeared, naming who or what did the clicking.>

## Acceptance criteria

- [x] <criterion, verbatim from the ticket>
- [ ] <criterion, verbatim>. Partial: <which part is done, which is not>

## Deliberately not done

- <out-of-scope item, or follow-up, and why>
- <check that was not run, stated as not verified>
```

Section notes:

- **Title:** the ticket ID, a colon, then what the change does, in the imperative and in lower case after the colon, for example `NWP-101: add export options`.
- **How I verified it:** paste real output inside code blocks. Do not round it or paraphrase it: `37 passed (37)`, not "all tests pass".
- **Deliberately not done:** include the ticket's own out-of-scope items that you touched on, problems you found and left for a follow-up (with file and line), commits on the branch that are not part of the ticket, and any checks that were not run. If there is genuinely nothing to list, write "Nothing.", which should be rare.

### 5. Hand it over

Print the finished description. Then offer to open the pull request, naming the target repository and the head branch explicitly. Do not rely on `gh` picking them:

```bash
gh pr create --repo <owner>/<repo> --base main --head <fork-owner>:<branch> --title "<TICKET-ID>: <what it does>" --body-file <file>
```

Ask before running it. Opening a pull request is the user's call.

## Rules

- **Never claim a verification step that was not run.** No "tests pass" without the run and its output, and no "checked in the browser" without a click-through that actually happened. An automated browser script is reported as automated, never as something a person clicked. If you are unsure whether something was run, it was not: leave it out, or run it now.
- **Read first, write second.** No draft until the diff, the log and the ticket have all been read.
- **Criteria are verbatim and ticked honestly.** Do not reword them to fit the work. A partial is a partial.
- **Plain language.** "Ops can choose which columns to export" beats "implemented configurable export functionality".
- **No guessing to fill a gap.** An unknown ticket ID, a missing ticket file or an unclear base branch is a question for the user, not a placeholder to fill in.
- **No emoji, no filler, no summary of the summary.**
