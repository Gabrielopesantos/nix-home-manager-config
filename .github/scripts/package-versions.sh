#!/usr/bin/env bash
set -euo pipefail

# Compare the exact commits in the PR, including an existing update branch.
work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

gh api "repos/$GH_REPO/pulls/$PR" > "$work_dir/pr.json"
base=$(jq -r '.base.sha' "$work_dir/pr.json")
head=$(jq -r '.head.sha' "$work_dir/pr.json")
git fetch --no-tags origin "$base" "$head"

for side in base head; do
  mkdir "$work_dir/$side"
  commit=${!side}
  git archive "$commit" | tar -x -C "$work_dir/$side"
  nix eval --json "path:$work_dir/$side#homeConfigurations.gabriel.config.home.packages" \
    --apply 'ps: map (p: { name = p.pname or (builtins.parseDrvName p.name).name; version = p.version or (builtins.parseDrvName p.name).version; }) ps' \
    > "$work_dir/$side.json"
done

python3 - "$work_dir" <<'PY'
import json
import pathlib
import sys

work = pathlib.Path(sys.argv[1])

def packages(side):
    result = {}
    for package in json.loads((work / f"{side}.json").read_text()):
        result.setdefault(package["name"], set()).add(package["version"] or "(no version)")
    return result

before, after = packages("base"), packages("head")
lines = ["<!-- package-versions:start -->", "### Home Manager package versions", ""]
changes = [name for name in sorted(before.keys() | after.keys()) if before.get(name) != after.get(name)]
if changes:
    lines += ["| Package | Before | After |", "| --- | --- | --- |"]
    for name in changes:
        def display(versions):
            return ", ".join(sorted(versions)) if versions else "—"
        values = (name, display(before.get(name)), display(after.get(name)))
        lines.append("| " + " | ".join(value.replace("|", "&#124;").replace("\n", " ") for value in values) + " |")
else:
    lines.append("No configured package versions changed.")
lines.append("<!-- package-versions:end -->")

body = json.loads((work / "pr.json").read_text()).get("body") or ""
start, end = "<!-- package-versions:start -->", "<!-- package-versions:end -->"
if start in body and end in body:
    prefix, remainder = body.split(start, 1)
    _, suffix = remainder.split(end, 1)
    body = prefix + "\n".join(lines) + suffix
else:
    body = body.rstrip() + "\n\n" + "\n".join(lines) + "\n"
(work / "body.md").write_text(body)
PY

gh api --method PATCH "repos/$GH_REPO/pulls/$PR" -F "body=@$work_dir/body.md" > /dev/null
