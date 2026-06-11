# docs/tasks/ — task and question tracking

This folder tracks both execution tasks and open questions for this project using a flat markdown + YAML frontmatter convention. Each item is one file; the `type` frontmatter field distinguishes tasks from questions.

## How it works

- One file per item, named with a kebab-case slug (`fix-foo.md`, `q1-some-question.md`).
- Frontmatter is the source of truth for status and metadata.
- `TASK_INDEX.md` is a derived view — if it disagrees with a file, the file wins. Rebuild it with `/opentasks sync`.

## Statuses

| Status    | Tasks                  | Questions                                  |
|-----------|------------------------|--------------------------------------------|
| `todo`    | Not started            | Ready to ask / discuss                     |
| `doing`   | In progress            | Not valid — use `blocked` or `done`        |
| `blocked` | Waiting on dependency  | Waiting for an answer                      |
| `done`    | Completed              | Answered                                   |

## Types

- `type: task` — a concrete unit of work, bucketed by `deliverable`.
- `type: question` — an unresolved decision, owned by whoever must answer it (`owner`).

## Task body template

```markdown
---
status: todo
type: task
deliverable: <D1|D2|…>
created: YYYY-MM-DD
---

# <Title>

## Objective
<One or two sentences — what this is and why it matters.>

## What we need to extract / do
<Concrete bullets describing the actual work.>

## Output
<What gets produced and where it feeds into. "none" if no tracked artifact.>

## Dependencies
<What must exist first.>
```

## Question body template

```markdown
---
status: todo
type: question
owner: <name-or-role>
created: YYYY-MM-DD
---

# Q<N>. <The question, phrased as a question>

**Why it matters:** <impact on design / scope>
- Branch A → consequence A.
- Branch B → consequence B.

**Still open:** <what remains unclear>
```

## Workflow

1. **Create** (`/opentasks new task|question <title>`) — file written with `status: todo`, line added to index.
2. **Start** (`/opentasks start <item>`, tasks only) — `status: doing`, `started:` date added.
3. **Block** (`/opentasks block <item> [reason]`) — `status: blocked`, `## Blocker` section explains what's waited on.
4. **Close** (`/opentasks done <item>`) — `status: done`, `closed:` date added; tasks record `output:` if they produced an artifact; questions get the answer inline.
5. **Reopen** (`/opentasks reopen <item>`) — back to `todo`, `closed:`/`output:` removed.

Closed files are kept as history — never delete them.
