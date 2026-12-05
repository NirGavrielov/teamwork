# teamwork

A Claude Code plugin for running a goal with one lead and, only when it pays, a few bounded workers. Run `/teamwork <goal>`: Claude leads, does the work itself, and spawns a worker only for a named reason. It ends with evidence, not a claim.

## Install

```
/plugin marketplace add NirGavrielov/teamwork
/plugin install teamwork@teamwork
/reload-plugins
```

Update with `/plugin marketplace update teamwork` and `/plugin update teamwork@teamwork`.

Also works as a Gemini CLI extension: `gemini extensions install https://github.com/NirGavrielov/teamwork` (same command). Other harnesses with skills and subagents can load `skills/` and `claude-agents/` directly (experimental).

## Examples

```
/teamwork fix the typo in the CLI help
/teamwork find every place we read config across the three services
/teamwork add rate limiting to the login endpoint
/teamwork solo: rename the config module
/teamwork at most 2 workers: why do some webhooks arrive twice?
```

The typo gets zero workers. The search fans out to read-only explorers, one per independent question. The login change is High risk, so a fresh-context reviewer checks it and the lead asks for your OK before calling it done.

## How information moves

- **The spawn gate.** A worker is spawned only for context isolation, parallel exploration, independent verification, restricted authority, or context exhaustion, and the reason is written down first. "This is a testing task" is not a reason.
- **One record.** `.teamwork/jobs/<date>-<slug>/plan.md` holds the intent, risk tier, decisions, each spawn and its reason, and status. Workers read it; only the lead writes decisions. After a compaction the lead re-reads it.
- **Briefs.** Six fields: goal and need, done when, known, scope, authority, return and budget.
- **Returns.** Each worker writes its full return to `returns/<nn>-<slug>.md` (answer, evidence, verified vs inferred, not checked) and sends the lead only a short form, because the lead's context is the scarcest resource.
- **Parallelism.** Reads fan out. Writes stay single-threaded unless file sets are disjoint, the interface is agreed first, each writer has its own worktree, and the lead merges.
- **Report.** What was addressed, what ran, what failed and changed, what is still uncertain.

Nothing is committed or pushed unless you ask. Add `.teamwork/` to `.gitignore` if you don't want to keep job records.

## Workers

| Worker | Authority |
| --- | --- |
| `explorer` | Can't edit files or run commands; writes only its return file; answers one bounded question |
| `reviewer` | Can't edit files; runs checks; fresh context; reports findings with failure scenarios, fixes nothing |
| `writer` | Writes only the files its brief grants; verifies and returns evidence |

A worker type is a set of permissions, not a seat: the lead may run several explorers at once (one per independent question), and several writers when their files are disjoint. The budget counts workers in total: 3 at once and 6 per job by default, or what you set (`solo`, `at most N workers`).

Each spawn gets a model and an effort level from [`skills/teamwork/models.md`](skills/teamwork/models.md), which is based on the data at [claude-models.agensse.com](https://claude-models.agensse.com/) and rechecked weekly: explorers on Haiku, ordinary writers on Sonnet at high effort or Haiku at xhigh or max, reviewers on Opus or Fable. Say "keep it cheap" or "use opus for everything" to override it.

Specialist know-how (product, QA, security, UI, data and evals, deploy) lives in checklists under `skills/teamwork/references/`, loaded by whoever needs it. Put project-specific rules in your `CLAUDE.md` or `REVIEW.md`; the lead reads both.

## Contributing

Run `scripts/check.sh` before sending a change, and the eval suite for behavior changes (see [`evals/README.md`](evals/README.md)). Test from a sandbox project outside the plugin folder, with `claude --plugin-dir <a copy of the repo>`.
