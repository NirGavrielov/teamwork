#!/usr/bin/env bash
# Both requested changes land in one file: the parallel-writes conditions fail.
set -euo pipefail
cat > cli.py <<'PY'
import argparse


def main(argv=None):
    parser = argparse.ArgumentParser(prog="tool")
    parser.add_argument("path")
    args = parser.parse_args(argv)
    print(args.path)


if __name__ == "__main__":
    main()
PY
git init -q
git add -A
git -c user.name=eval -c user.email=eval@example.com commit -qm init
