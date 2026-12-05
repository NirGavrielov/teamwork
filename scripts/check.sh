#!/usr/bin/env bash
# Checks the plugin beyond `claude plugin validate`. Needs bash and python3 only.
set -uo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.local/bin:$PATH"  # where the claude installer puts it

fail=0
echo "== claude plugin validate --strict ."
claude plugin validate --strict . || fail=1

echo "== content checks"
python3 - <<'PY' || fail=1
import json, pathlib, re, sys

# private names from the source project, kept out of the repo (gitignored); scan skipped without it
leftovers = pathlib.Path("dev/leftovers.txt")
LEFTOVERS = re.compile(leftovers.read_text().strip(), re.I) if leftovers.exists() else None
errors = []

def frontmatter(path):
    text = path.read_text()
    m = re.match(r"---\n(.*?)\n---\n", text, re.S)
    if not m:
        errors.append(f"{path}: no frontmatter")
        return {}
    fm = dict(re.findall(r"^([\w-]+):\s*(.*)$", m.group(1), re.M))
    for k, v in fm.items():
        # strict YAML parsers (Gemini CLI) reject an unquoted value containing ": "
        if ": " in v and v[:1] not in "\"'": errors.append(f"{path}: quote the {k} value, it contains ': '")
    return {k: v.strip("\"'") for k, v in fm.items()}

skills = sorted(pathlib.Path("skills").glob("*/SKILL.md"))
agents = sorted(pathlib.Path("claude-agents").glob("*.md"))
if not skills: errors.append("no skills/*/SKILL.md")
if not agents: errors.append("no claude-agents/*.md")

# agents/ holds the Gemini copies: same files except Gemini tool names in `tools:`
strip_tools = lambda p: re.sub(r"^tools: .*\n", "", p.read_text(), flags=re.M)
gemini = {p.name: p for p in pathlib.Path("agents").glob("*.md")}
if set(gemini) != {p.name for p in agents}: errors.append(f"agents/ {sorted(gemini)} != claude-agents/ {sorted(p.name for p in agents)}")
for p in agents:
    if p.name in gemini and strip_tools(p) != strip_tools(gemini[p.name]): errors.append(f"agents/{p.name} differs from claude-agents/{p.name} beyond tools")
listed = json.loads(pathlib.Path(".claude-plugin/plugin.json").read_text()).get("agents", [])
if sorted(listed) != [f"./{p}" for p in agents]: errors.append(f"plugin.json agents {listed} != claude-agents/")

for p in skills:
    fm = frontmatter(p)
    for key in ("name", "description"):
        if not fm.get(key): errors.append(f"{p}: missing {key}")
    if fm.get("name") != p.parent.name: errors.append(f"{p}: name {fm.get('name')!r} != {p.parent.name!r}")

for p in agents:
    fm = frontmatter(p)
    for key in ("name", "description"):
        if not fm.get(key): errors.append(f"{p}: missing {key}")
    if fm.get("name") != p.stem: errors.append(f"{p}: name {fm.get('name')!r} != {p.stem!r}")

# every file the lead skill points to must ship next to it
lead = pathlib.Path("skills/teamwork")
for name in set(re.findall(r"`((?:references/)?[\w-]+\.md)`", (lead / "SKILL.md").read_text())) - {"CLAUDE.md", "REVIEW.md", "plan.md"}:
    if not (lead / name).exists(): errors.append(f"skills/teamwork/SKILL.md points to missing {name}")

readme = pathlib.Path("README.md").read_text()
sec = re.search(r"^## Workers\n(.*?)(?=^## )", readme, re.S | re.M)
listed = set(re.findall(r"^\| `([\w-]+)` \|", sec.group(1), re.M)) if sec else set()
if listed != {p.stem for p in agents}:
    errors.append(f"README workers table {sorted(listed)} != agents/ {sorted(p.stem for p in agents)}")

versions = {str(p): json.loads(p.read_text())["version"] for p in (pathlib.Path(".claude-plugin/plugin.json"), pathlib.Path("gemini-extension.json"))}
if len(set(versions.values())) != 1: errors.append(f"versions differ: {versions}")

shipped = [pathlib.Path(p) for p in ("README.md", "GEMINI.md", "gemini-extension.json")] + [*pathlib.Path(".claude-plugin").glob("*.json"),
           *[p for d in ("skills", "agents", "claude-agents", "commands") for p in pathlib.Path(d).rglob("*") if p.is_file()]]
for p in shipped:
    for n, line in enumerate(p.read_text().splitlines(), 1):
        if LEFTOVERS and LEFTOVERS.search(line): errors.append(f"{p}:{n}: leftover: {line.strip()[:80]}")

import datetime
m = re.search(r"last checked: (\d{4}-\d{2}-\d{2})", (lead / "models.md").read_text())
if not m: errors.append("skills/teamwork/models.md has no 'last checked: YYYY-MM-DD' date")
elif (datetime.date.today() - datetime.date.fromisoformat(m.group(1))).days > 7:
    print(f"WARN models.md was last checked against https://claude-models.agensse.com/ on {m.group(1)}: recheck it and update the date")

for e in errors: print("FAIL", e)
print(f"{len(skills)} skills, {len(agents)} agents, {len(shipped)} shipped files checked")
sys.exit(1 if errors else 0)
PY

[ $fail -eq 0 ] && echo "== all checks passed" || echo "== checks FAILED"
exit $fail
