# Brief template

Every brief has these six fields. Point to files and line numbers; don't paste their content. Leave out your own reasoning when it would bias the worker (always for a reviewer).

1. **Goal and need:** the user's request as written, and the need behind it.
2. **Done when:** what the worker must deliver, concretely.
3. **Known:** what is already established or ruled out, with paths (the job's `plan.md`, earlier returns).
4. **Scope:** the files or sources to look at, and what not to touch.
5. **Authority:** what it may change, if anything. Default: nothing. Never commit or push.
6. **Return and budget:** write the full return to `<job-dir>/returns/<nn>-<slug>.md` in the format below, and send the lead only the short form: the answer and the return file's path, in at most 10 lines, because the lead's context is scarce. Stop after about <N> tool calls and return what you have.

Return format: (1) the answer first; (2) evidence: file paths with lines, commands run and their output; (3) what was verified and what was inferred, kept apart; (4) what was not checked.

## Example

> **Goal and need:** the user asked "why do some webhooks arrive twice?". They need the cause, not a fix yet.
> **Done when:** you name the code path that sends a webhook twice, or show that none does.
> **Known:** retries are in `src/webhooks/retry.py`; the queue is not the cause (`.teamwork/jobs/2026-12-04-double-webhooks/returns/01-queue.md`).
> **Scope:** `src/webhooks/`, `src/jobs/`, and `logs/webhooks-2026-12-03.log`. Don't read other services.
> **Authority:** read only.
> **Return and budget:** write the full return to `.teamwork/jobs/2026-12-04-double-webhooks/returns/02-send-path.md`; send the lead the answer and that path in at most 10 lines. Stop after about 30 tool calls.
