# Fresh-context review

Tests written in the same context as the code share its misunderstandings, so a reviewer derives its checks from the requirement, not from your reasoning.

**Spawn** `teamwork:reviewer` with a brief (`brief.md`) whose Known field holds only the user's requirement and the risk tier, and whose Scope is the change: `git diff` plus new untracked files (`git status`), or the list of changed and new files. Don't pass your plan, your reasoning, or your opinion of the change, and tell the reviewer not to read `plan.md`.

**The reviewer** reads the requirement and the diff, runs the checks it can, and reports findings without fixing them. Each finding has a concrete failure scenario (input or state, then the wrong result) and a tag:
- **Important:** a real defect the change introduced.
- **Nit:** a small real issue. Style-only remarks are dropped.
- **Pre-existing:** a defect the change did not introduce: record it, don't block on it.

**You** verify each finding against the code before acting, drop the ones that don't hold up, and fix every Important finding (or record why not). Fix the whole class of bug, not one line.

**Converge:** after the first round, re-review only the new diff and never repeat a finding. At most 3 review rounds per change; if it still fails, stop and rethink the approach or ask the user with options.
