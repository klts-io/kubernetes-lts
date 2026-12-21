#!/usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

python3 - <<'PY'
import sys
import yaml

with open("releases.yml", encoding="utf-8") as fh:
    cfg = yaml.safe_load(fh)

defined = {patch["name"] for patch in cfg.get("patches") or []}
errors = []

for release in cfg.get("releases") or []:
    name = release["name"]
    base_release = release.get("base_release") or ""
    if name.split("-")[0] != base_release.split("-")[0]:
        errors.append(f"ERROR: {name} is not a release of {base_release}")
    for patch in release.get("patches") or []:
        if patch not in defined:
            errors.append(f"ERROR: {name} references undefined patch {patch}")

if errors:
    print("\n".join(errors))
    sys.exit(1)
PY
