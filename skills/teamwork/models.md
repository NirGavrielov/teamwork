# Model and effort per worker

Read this when you are about to spawn. Pass both `model` and `effort` on every spawn, and write them into the spawn's line in `plan.md` next to its gate reason. This file picks how strong a worker a spawn gets; it never makes a spawn pass the gate.

Source: https://claude-models.agensse.com/ (last checked: 2026-12-05). Score is the expected score on the site's benchmark panel; value is 100 at the going rate for that quality, and higher is better value. The rungs run from cheapest to most expensive. These are rough guides, not promises.

## The ladder

Only these rungs are worth using. Every other setting is worse value for the same or less quality.

| Rung | `model` | `effort` | Score | Value |
| --- | --- | --- | --- | --- |
| 1 | `haiku` | `low` | 52.8 % | 122 |
| 2 | `haiku` | `medium` | 56.7 % | 188 |
| 3 | `haiku` | `high` | 59.3 % | 197 |
| 4 | `haiku` | `xhigh` | 61.9 % | 180 |
| 5 | `sonnet` | `high` | 66.4 % | 99 |
| 6 | `opus` | `medium` | 70.1 % | 124 |
| 7 | `fable` | `medium` | 73.2 % | 165 |
| 8 | `fable` | `high` | 74.9 % | 137 |

Two things to notice. Rungs 1 to 4 are nearly free: four steps of effort on Haiku cost less than one step anywhere else. And the jump from 4 to 5 is the expensive one for the points it buys, so cross it for a reason, not by default.

**Rung 5 has a Haiku alternative.** Wherever this file says `sonnet` `high`, you may use `haiku` at `xhigh` or `max` instead. Try `haiku` `xhigh` first when the brief leaves no design choice open; go to `haiku` `max` or `sonnet` `high` if its return fails your spot-check.

If `fable` is not offered, rung 7 becomes `opus` `high` (71.4 %) and rung 8 becomes `opus` `xhigh`.

## Which rung for which spawn

| Spawn | Gate reason | Rung | Setting |
| --- | --- | --- | --- |
| Explorer: find, list, grep, count ("every place we read config") | Context isolation, parallel exploration | 2 | `haiku` `medium` |
| Explorer: classify or triage at volume (log trawl, tag each hit) | Context isolation | 1 | `haiku` `low` |
| Explorer: the answer needs a chain of inference across files ("which path sends twice") | Context isolation, parallel exploration | 4 | `haiku` `xhigh` |
| Explorer: web research, reading docs and comparing sources | Parallel exploration | 3 | `haiku` `high` |
| Explorer: reads untrusted input (web pages, user uploads, third-party logs) | Restricted authority | 5 | `sonnet` `high`, or `haiku` `xhigh` / `max` |
| Writer: mechanical, Low tier (rename, docs, copy, test scaffolding from a given spec) | Context exhaustion, parallel writes | 3 | `haiku` `high` |
| Writer: ordinary product code, Medium tier | Context exhaustion, parallel writes | 5 | `sonnet` `high`, or `haiku` `xhigh` / `max` |
| Writer: High tier, or the brief leaves a design choice open | Context exhaustion | 7 | `fable` `medium` |
| Reviewer: Medium tier, you wrote both code and tests | Independent verification | 6 | `opus` `medium` |
| Reviewer: High tier (auth, billing, secrets, personal data, migrations, CI, installers) | Independent verification | 8 | `fable` `high` |
| Reviewer: rounds 2 and 3 on the new diff only | Independent verification | one rung below round 1 | |

The untrusted-input row is a judgment call, not a number from the report: the report does not measure resistance to instructions planted in content. If you use Haiku there, keep the worker an explorer and treat its return as a claim.

## Rules

- **Start at the listed rung.** Don't open higher "to be safe". The brief does more for a cheap worker than effort does: a tight Done-when and Scope move a worker up further than one rung costs.
- **Climb one rung at a time, on evidence.** A return that fails your spot-check, or says it could not answer within budget, goes up one rung with a tighter brief. Two failures of the same approach is a stop-and-ask (step 6), not a third rung.
- **Fan-out multiplies.** N parallel explorers cost N times the rung. At rungs 1 to 4 that is still small: six `haiku` `high` explorers cost less than one `sonnet` `high` writer. Never fan out above rung 4.
- **The review is where the money goes.** One rung-8 review costs as much as dozens of rung-3 explorers. That is the right place to spend it, because the reviewer is the only worker whose misses nobody catches. Don't economise on the High-tier review; economise by not spawning the others.
- **Never use these:**
  - `max` on `sonnet`, `opus` or `fable` (value 57 to 92; `fable` `max` adds 1.6 points over `high` at several times the price). Only if the user asks for it by name. `haiku` `max` is allowed only as the rung-5 alternative above.
  - `fable` `xhigh` (0.6 points over `high`) unless a rung-8 review came back inconclusive on a High-tier change.
  - `haiku` with thinking off (44.3 %, value 23): it loses 8 points to save a fifth of almost nothing.
  - `sonnet` at `low` or `medium` (value 34 to 54) and `opus` at `low` (value 66): Haiku at `xhigh` is cheaper and close.
  - Any older generation (Fable 5.1, Opus 5, Sonnet 5, Haiku 4.5): value 1 to 28. Use aliases, not pinned old IDs.
- **More effort is not always more quality.** On hard tasks extra thinking eventually hurts as well as costs. If a worker at `high` is going in circles, the fix is a narrower question, not `xhigh`.
- **A user instruction wins.** "Use opus for everything" or "keep it cheap" overrides this table; record it as a decision.

## What this does not tell you

- The scores are an average over a benchmark panel. The report says task type changes how much effort pays (review, reasoning and plain coding reward it differently) and does not give per-type numbers, so the rows above are a starting point: if a rung keeps failing your spot-checks on this project, raise that row and note it in `CLAUDE.md`.
- Cache hit rate and the harness can move real cost more than the rung does. A worker that re-reads the same large files every turn can cost more at rung 3 than a tighter one at rung 5. Keep Scope small.
- Prices and models change. The maintainers recheck the source weekly (see the date at the top); also recheck when a new model ships; the rule that survives is "lowest effort of the newest generation beats top effort of the last one".
