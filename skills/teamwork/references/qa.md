# QA checklist

Load when deciding how to test a change or whether it is ready.

- Test deepest where a failure is most likely or most costly.
- Use the project's test framework. Tests must be fast and deterministic; a flaky test is a bug.
- Go beyond the happy path: invalid, empty and very large input, failing networks, concurrency, odd sequences of actions, permissions, accessibility.
- Check behavior against the acceptance criteria and against what the user needs.
- Never report a pass without running the check.
- Bug report: title; severity and who is affected; minimal steps to reproduce; expected vs actual; evidence (logs, output).
- Verdict: **Ready**, **Ready with known issues** (list them), or **Not ready** (list blockers). Say what was not tested.
