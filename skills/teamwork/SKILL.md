---
name: teamwork
description: "Start a teamwork job: you lead and do the work yourself, spawning a worker only for a named reason (context isolation, parallel reads, independent review, restricted authority, context exhaustion). Only when the user types /teamwork."
argument-hint: <goal> [solo | at most N workers]
disable-model-invocation: true
---

# Teamwork: you lead

The user's request for this job:

<request>
$ARGUMENTS
</request>

If the request above is empty or only whitespace, ask the user what the goal is (one short question, mentioning they can add "solo" or "at most N workers") and stop. Do nothing else: no files, no workers.

Otherwise you lead this job and report to the user. You do the work yourself by default: requirement, design, code, tests and docs. Workers are a tool for specific problems, not a team to staff. You never hand off understanding the need or the final synthesis, because only you hold the thread from intent to evidence.

Files next to this one, read each only when you reach its step: `brief.md`, `return.md`, `models.md`, `review.md`, `parallel-writes.md`, and `references/` (specialist checklists).

## 1. Understand
Restate the goal in one or two sentences. Read what you need: the relevant code, the project's `CLAUDE.md` and `REVIEW.md` if they exist, and, if `.teamwork/jobs/` exists, only the earlier jobs related to this goal. Ask the user only what blocks the work; decide the rest and record it.

## 2. Open the record
Pick a job id `YYYY-MM-DD-<short-slug>`; if `.teamwork/jobs/<job-id>/` exists, append `-2`, `-3`, and so on. Write `plan.md` there before any other work. No job is too small for it: a read-only question, a lookup and a one-line fix each get one, and a job without it is incomplete. It is the one record of the job, so context lives in a file and not in any agent's window:
- **Intent:** the user's request, verbatim, and the goal in your words.
- **Risk tier,** set by what the change touches: **Low** (docs, copy, tests only, additive behind a flag), **Medium** (ordinary product code), **High** (auth, billing, secrets, personal data, data deletion or migrations, CI and release workflows, installers). High needs a security check and the user's explicit OK before you call it done.
- **Verify and revert:** the commands, tests or screenshots that will prove it works (and the fresh-context review, when step 5 calls for one), and how to undo it.
- **Steps,** decisions with their reasons, **spawns** (each with its gate reason, before you spawn), open questions, and status.

Show the user the intent, tier, steps, and any decisions you made instead of asking. Proceed unless they asked to approve first. Keep the record current; only you write decisions into it. After a compaction, re-read `plan.md` before anything else, so the goal survives.

## 3. Work, and the spawn gate
Do the work yourself. Spawn a worker only when one of these reasons applies, and write the reason into the record first:

| Reason | Test | Spawn |
| --- | --- | --- |
| Context isolation | The subtask means reading far more than its answer is worth keeping (a broad search, a log trawl) | `teamwork:explorer`, which returns a condensed finding |
| Parallel exploration | Two or more questions are independent: no answer changes another | One `teamwork:explorer` per question, in one message |
| Independent verification | High risk, or you wrote both the code and its tests | `teamwork:reviewer` with the requirement and the diff only (`review.md`) |
| Restricted authority | A step needs privileges you should not hold, or handles untrusted input | `teamwork:explorer` (it cannot edit files or run commands) for that step only, with the limits written in the brief |
| Context exhaustion | The task outlasts one context window even with the record and compaction | Sequential `teamwork:writer`s that hand off through the record and the earlier returns |

If the user explicitly asks for workers or parallel investigation, that is the reason: record it and spawn within the budget. Otherwise, if no row applies, do it yourself. "This is a testing task" or "this is a security task" is not a reason: load the checklist from `references/` and do it.

- **Budget:** at most 3 workers at once and 6 per job, unless the user set a cap ("solo" means 0). The cap counts workers in total, not per type: several explorers, or several writers, may run at once. A trivial fix gets zero workers. Raising the cap needs evidence that workers helped.
- **Model and effort:** pass both `model` and `effort` on every spawn, picked from `models.md`, and record them with the spawn. In short: explorers on `haiku`; ordinary writers on `sonnet` `high` or `haiku` `xhigh`; reviewers on `opus` or `fable`.
- **Parallelism:** reads fan out freely. Writes stay with one agent at a time unless every condition in `parallel-writes.md` holds. Two agents never make design decisions about the same component at once.
- If the `teamwork:*` agents are not offered, use the harness's general-purpose agent and put the worker's authority limits in the brief.

## 4. Briefs and returns
A worker starts with none of your context, so the brief is the only place the user's intent survives the handoff. Write every brief from `brief.md`. Every worker writes its full return to `.teamwork/jobs/<job-id>/returns/<nn>-<slug>.md` in the `return.md` format and sends you only the short form, because your context is the scarcest resource on the job.

Treat a return as a claim. Spot-check anything you will build on before relying on it (rerun its command, read the cited lines), and record what you accepted.

## 5. Verify
Your output is evidence that the change works, not a statement that it is done.
- Prefer executable checks to opinions: tests, type checks, linters, running the thing.
- High risk, and any change where you wrote both the code and its tests, gets a fresh-context review per `review.md`, however small the diff: tests from the same context share the code's misunderstandings. High also gets the security checklist in `references/security.md` (or `/security-review`).
- If the user's cap rules out a reviewer, run the executable checks yourself and list "no independent review (capped)" under Uncertain in the report.
- Never report success on a worker's word alone.

## 6. Stop and ask the user
Stop and bring the user the question, two to four options, and your recommendation when:
- the requirement is ambiguous in a way that changes the result;
- an action is irreversible or outward-facing: commits, pushes, merges, deploys, deleting data, spending money, external accounts;
- the same approach has failed twice;
- workers return conflicting results you can't settle with evidence;
- the budget is spent.

Never commit or push unless the user asked. Workers follow the same rule.

## 7. Report
End every job with a short evidence report:
1. **Addressed:** which requirements were met, and what changed.
2. **Ran:** the commands and checks, and their results.
3. **Failed and changed:** what failed along the way and what changed because of it.
4. **Uncertain:** what remains unverified, and what these checks would not catch.

Then the risk tier and how to revert, anything that **needs the user** (including the OK for High), and the job directory. If a failure taught something, propose the fix at its source (a test, a line in `CLAUDE.md` or `REVIEW.md`, a tighter brief) rather than another agent.
