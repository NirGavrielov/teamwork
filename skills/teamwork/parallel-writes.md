# Parallel writes

Parallel writing breaks most multi-agent work, so it is allowed only when all four conditions hold:
1. **Disjoint files:** each worker's file set shares nothing with another's. Write the sets into `plan.md`.
2. **Agreed interface:** the interface between the parts (function signatures, schemas, file formats) is written into `plan.md` before any worker starts.
3. **Isolated workspaces:** each writer runs in its own workspace (see below).
4. **You merge:** you merge the results yourself and run the full check suite before anything else builds on them.

If any condition fails, run the writers one after another.

## Workspaces
- Use `isolation: "worktree"` on the Agent call. A worktree starts from the last commit, so first run `git status` in the main tree: if files the writers need or own have uncommitted changes (yours from this job, or the user's), a worktree will not have them. Then, or if worktrees are unavailable or the project is not a git repo, use a copy of the project in `.teamwork/jobs/<job-id>/ws-<name>/`, inside the project, where writers already have permission.
- A writer cannot write outside its workspace, and `.teamwork/` is not in a fresh worktree. So each brief gives:
  - the absolute paths of `plan.md` and of every earlier return the writer should read;
  - for a copy, the workspace root (a worktree writer already starts in its own);
  - the return file: `teamwork-return.md` at the workspace root, with the list of every file it created, changed, renamed or deleted. The writer reports that file's absolute path.

## Merge
1. As each writer finishes, copy its `teamwork-return.md` into the job's `returns/<nn>-<slug>.md` at once, whether or not you will merge its work. A failure report is part of the record too.
2. Bring in one writer's changes at a time and run the checks after each. Stop at the first failure to find which part broke the interface.
   - Take the change list from the return, and confirm it: `git -C <workspace> status --ignored` in a worktree (and `git -C <workspace> log <base>..HEAD` in case the writer committed), or `diff -rq <workspace> <project>` for a copy, leaving out `.git` and `.teamwork`.
   - Apply every entry, not only new and changed files: deletions, both sides of a rename, and ignored files the change needs.
   - Bring in only files inside the writer's granted set. Never overwrite a file in the main tree that has uncommitted changes the writer did not have; stop and ask.
3. After the last merge passes the full checks, and you have confirmed nothing in a workspace is left unmerged, remove the workspaces: `git worktree remove --force <path>` and `git branch -d <its branch>` for a worktree (`-d` refuses if the branch holds unmerged commits; look at them, don't force it), or delete the `ws-<name>/` copy. Say in the report that you removed them.
4. If you stop before that (a failed merge, an escalation, a refused command), keep the workspaces and list their paths and branches in the report under what needs the user.
