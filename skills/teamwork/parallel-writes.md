# Parallel writes

Parallel writing breaks most multi-agent work, so it is allowed only when all four conditions hold:
1. **Disjoint files:** each worker's file set shares nothing with another's. Write the sets into `plan.md`.
2. **Agreed interface:** the interface between the parts (function signatures, schemas, file formats) is written into `plan.md` before any worker starts.
3. **Isolated workspaces:** each writer runs in its own workspace (`isolation: "worktree"` on the Agent call; if that is unavailable, a copy of the project in `.teamwork/jobs/<job-id>/ws-<name>/`, inside the project, where writers already have permission). Give each writer the absolute path of the job's `returns/` directory, so its return lands in the main record and not in its workspace.
4. **You merge:** you merge the results yourself and run the full check suite before anything else builds on them.

If any condition fails, run the writers one after another. Merge procedure: bring in one worker's changes at a time, run the checks after each, and stop at the first failure to find which part broke the interface.
