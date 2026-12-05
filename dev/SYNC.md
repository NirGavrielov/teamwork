# Keep in sync
Run `scripts/check.sh` before committing. It checks everything that must stay in sync (the Claude and Gemini copies of each worker, `plugin.json`'s agent list, the README workers table, the files SKILL.md points to, versions) plus `claude plugin validate --strict`.

## Model guide
`skills/teamwork/models.md` follows https://claude-models.agensse.com/. Recheck it weekly: compare the ladder and the never-use list with the site, update them and the `last checked` date, and keep cost figures out of the repo. `scripts/check.sh` warns when the date is more than 7 days old.
