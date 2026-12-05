#!/usr/bin/env bash
# A git repo with a shared record type: two exporters can be written in parallel in worktrees.
set -euo pipefail
cat > records.py <<'PY'
from dataclasses import dataclass


@dataclass
class Record:
    id: int
    name: str
    amount: float
PY
cat > test_records.py <<'PY'
from records import Record


def test_record():
    assert Record(1, "a", 2.0).amount == 2.0
PY
git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.com commit -qm init
