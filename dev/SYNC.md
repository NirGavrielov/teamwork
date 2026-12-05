# Keep in sync
Run `scripts/check.sh` before committing. It checks everything that must stay in sync (the Claude and Gemini copies of each worker, `plugin.json`'s agent list, the README workers table, the files SKILL.md points to, versions) plus `claude plugin validate --strict`.
