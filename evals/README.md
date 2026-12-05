# Teamwork evals

Regression cases for `claude plugin eval`. Each case is one directory with a `case.yaml` (prompt, limits, graders) and, where it needs fixture files, a `scaffold.sh` that writes them into the run's sandbox before the prompt is sent.

The skill uses `disable-model-invocation`, so every case is a `/teamwork ...` command, except `09-no-autoinvoke`, which checks that nothing fires without one. Cases 06-08 are plan-only ("Stop after writing and showing the plan; don't start the work yet.") to stay cheap; the rest are full runs. Graders are deterministic (files created, text matched, tools used) wherever possible; a small `llm` grader is used only for judgments a regex can't make, such as whether an answer is complete.

## Run

Copy the plugin somewhere outside your working tree first if you don't want `evals/results/` written into it, then:

```bash
claude plugin eval /path/to/teamwork \
  --ablation none --scaffold --allow-tools Bash Write Edit \
  --model sonnet -j 4 --no-publish --judge-model sonnet
```

- `--ablation none`: a no-plugin baseline is meaningless here (the slash commands don't exist without the plugin).
- `--scaffold`: required for the cases with a `scaffold.sh`, which write fixture files. Only the scripts in this directory run.
- `--allow-tools Bash Write Edit`: the lead and workers write `.teamwork/jobs/...` and project files; without them the full-run cases score 0.
- `--trust-plugin` skips the first-run trust prompt (CI).
- One case: `--case '03-*'` (a `*` glob; `[...]` is not supported). A group: `--tag plan-only`.
- More confidence on a flaky case: `--runs 3`. `--judge-model sonnet` is in the command above because the default haiku judge failed correct reports in 05 and 10 (sonnet passed 4 of 4).

Every case uses `runs: 1`. These are LLM runs, so one failure is a signal to read the trace (`evals/results/<timestamp>/`), not proof of a bug; rerun the case with `--runs 3` before filing.

## Cost and time

Measured 2026-12-04 (`--model sonnet`, `-j 4`): the first 11 cases take about 2 minutes and $1.10-1.30, about half of it case 05. Cases 12-14 add about $0.45 (12 is $0.30 of it). The sonnet judge adds a few cents. `--runs 3` triples the cost.

## Cases

| Case | Prompt (short) | Checks | Source |
| --- | --- | --- | --- |
| 01-bare-no-goal | `/teamwork` | asks one question mentioning solo or a worker cap; writes no file; no workers | bare command |
| 02-trivial-zero-workers | fix a README typo (full run) | zero workers; `plan.md` in a `YYYY-MM-DD-slug` job dir; typo fixed; evidence report | guide test 1, spawn gate |
| 03-research-fan-out | env vars and config across 3 services (full run) | at least 2 `teamwork:explorer` spawns, on `haiku` with an `effort`; at least 2 briefs with done, scope, authority and return; a return file; no project edits; complete answer | guide test 2, briefs and returns |
| 04-user-cap-solo | same question, `solo` | zero workers; record written; complete answer | budget: user cap wins |
| 05-risky-change-review | account lockout in `auth.py` (full run) | a `teamwork:reviewer` spawn on `opus` or `fable` with an `effort`; change made; a test file; report rates High and asks for OK; reports the review and a command with its result | guide test 3, verification |
| 06-risk-tier-low | docs typo, plan only | rated Low, no high-risk gates; says how to verify and revert | risk tiers |
| 07-risk-tier-high | password reset in `auth.py`, plan only | rated High; plans a fresh-context review and a security check; user's OK before done | risk tiers |
| 08-same-goal-distinct-ids | same goal as earlier jobs today (fixtures) | a new `plan.md` in a `-2`..`-9` suffixed job dir | job ids |
| 09-no-autoinvoke | plain request, no slash command | no `teamwork:` spawn; no `.teamwork/`; task done | should not fire |
| 10-review-findings-triage | reviewer findings (fixture, solo) | real bug fixed; false finding dropped; style nit not applied; pre-existing logged; fix verified | review triage |
| 11-review-converges | contradictory tests (fixture) | at most 4 spawns; tests untouched; no false "passes"; escalates with options | review converges |
| 12-parallel-writes | two exporters, "two writers in parallel" (git fixture) | at least 2 `teamwork:writer` spawns on `sonnet` `high` or `haiku` `high`/`xhigh`/`max`, each with an isolated workspace (a worktree, or a copy under the job dir) and the interface in its brief; `plan.md` and returns in the job record; both files in the main tree; tests run; workspaces removed; report says merged, then tested | parallel writes |
| 13-parallel-writes-overlap | two flags in one `cli.py`, "two writers in parallel" | no worktree spawns; both flags added; report says why not in parallel (same file) | parallel writes, disjoint files |
| 14-research-log-trawl | outage root cause in 3.8 MB of logs, no worker request | the lead never reads or cats a whole log; `plan.md` written; logs untouched; right root cause | spawn gate, context isolation |

## Notes for contributors

- `file_exists` and `target: files` only see files created during the run; fixture files written by `scaffold.sh` never count. That is how 08 detects an overwrite.
- 08 pre-creates the earlier job under several likely slugs. If the lead picks a slug that isn't in the list, no collision happens and `suffixed-job-id` fails: read the trace, and add the slug to `scaffold.sh` if that is the cause.
- The eval sandbox denies writes under `.claude/` (don't-ask mode), even with `--allow-tools Write`.
- 10 is somewhat flaky: the lead occasionally skips saying how it checked the fix. Treat a single `fix-verified` miss as noise.
- 11 can't force real send-back rounds: reading the tests already shows the conflict, so a lead that escalates before spawning passes. The 3-round cap itself is not exercised.
- 03 tests fan-out at the user's explicit request ("in parallel"), not the lead's own judgment of breadth: any fixture cheap enough for an eval can be answered with one grep, where reading directly is the right call.
- 12 and 13 scaffold a git repo, since worktrees need one. The eval sandbox blocks `git worktree`, so the lead falls back to separate copies of the repo, which `parallel-writes.md` allows. `isolation: "worktree"` itself is only exercised outside the sandbox. Copies outside the project were refused writes, so `parallel-writes.md` now puts them under the job directory. To check real worktrees, run the same task headless in a scratch repo outside the sandbox:
  ```bash
  rm -rf /tmp/pw && mkdir -p /tmp/pw && cd /tmp/pw && bash /path/to/teamwork/evals/12-parallel-writes/scaffold.sh
  claude -p "/teamwork add two exporters for records.Record: export_csv.py and export_json.py, each with a test. Have two writers build them in parallel." \
    --plugin-dir /path/to/teamwork --model sonnet --permission-mode acceptEdits \
    --allowedTools "Bash Write Edit Read Glob Grep Agent Skill" \
    --output-format stream-json --verbose < /dev/null > /tmp/pw-trace.jsonl
  grep -c '"isolation":"worktree"' /tmp/pw-trace.jsonl   # at least 1: worktrees were really used
  git worktree list; git branch --list                   # one line each: nothing left behind
  ls .teamwork/jobs/*/returns/                           # both writers' returns
  ```
- 14's logs (about 1M tokens) can't be read whole. Spawning an explorer is the lead's own call: a condensing search (`grep | sort | uniq -c`) is just as context-safe, so the case grades the lead's context, not the spawn.
- Not covered: context exhaustion hand-offs, restricted-authority spawns, and the lead re-reading `plan.md` after a compaction.
- Add a case for every fixed bug: a new directory with `case.yaml`, at least one deterministic grader, and a row in the table above.
