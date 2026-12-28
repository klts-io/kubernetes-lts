#!/usr/bin/env python3
"""Select KLTS releases that CI should verify for a given event."""

from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
from pathlib import Path
from typing import Any

try:
    import yaml
except ImportError as exc:  # pragma: no cover - environment guard
    raise SystemExit("PyYAML is required: pip3 install pyyaml") from exc


DOC_FILES = {
    "README.md",
    "LICENSE",
    "OWNERS",
    ".gitignore",
}
DOC_PREFIXES = (
    ".github/ISSUE_TEMPLATE/",
    ".github/PULL_REQUEST_TEMPLATE",
    "docs/",
)
SHARED_FILES = {
    "Makefile",
}
SHARED_PREFIXES = (
    "hack/",
    ".github/workflows/",
)
RELEASE_FIELDS = (
    "name",
    "base_release",
    "must",
    "patches",
    "test_failures_tolerated",
    "test_integration_failures_tolerated",
)
VERSION_TOKEN = re.compile(
    r"^(?:v)?(\d+)\.(\d+)(?:\.(\d+)(?:-lts\.\d+)?)?$",
    re.IGNORECASE,
)
def load_config(path: Path) -> dict[str, Any]:
    with path.open() as fh:
        data = yaml.safe_load(fh) or {}
    if not isinstance(data, dict):
        raise SystemExit(f"invalid releases config: {path}")
    return data


def must_releases(cfg: dict[str, Any]) -> list[str]:
    names: list[str] = []
    for release in cfg.get("releases") or []:
        if release.get("must") is True and release.get("name"):
            names.append(str(release["name"]))
    return names


def publishable_releases(cfg: dict[str, Any]) -> list[str]:
    """Releases with a must flag. Intermediate -ci bases have none."""
    return [
        str(release["name"])
        for release in cfg.get("releases") or []
        if "must" in release and release.get("name")
    ]


def release_map(cfg: dict[str, Any]) -> dict[str, dict[str, Any]]:
    mapping: dict[str, dict[str, Any]] = {}
    for release in cfg.get("releases") or []:
        name = release.get("name")
        if name:
            mapping[str(name)] = release
    return mapping


def patch_map(cfg: dict[str, Any]) -> dict[str, list[str]]:
    mapping: dict[str, list[str]] = {}
    for patch in cfg.get("patches") or []:
        name = patch.get("name")
        if not name:
            continue
        files = patch.get("patch") or []
        mapping[str(name)] = [str(item) for item in files]
    return mapping


def chain_names(name: str, mapping: dict[str, dict[str, Any]]) -> list[str]:
    seen: set[str] = set()
    ordered: list[str] = []
    current = name
    while current and current not in seen:
        seen.add(current)
        ordered.append(current)
        release = mapping.get(current)
        if not release:
            break
        current = str(release.get("base_release") or "")
    return ordered


def chain_patches(name: str, mapping: dict[str, dict[str, Any]]) -> set[str]:
    patches: set[str] = set()
    for item in chain_names(name, mapping):
        release = mapping.get(item) or {}
        for patch in release.get("patches") or []:
            patches.add(str(patch).strip())
    return patches


def normalize_path(path: str) -> str:
    return path.strip().lstrip("./")


def is_doc(path: str) -> bool:
    if path in DOC_FILES:
        return True
    return any(path.startswith(prefix) for prefix in DOC_PREFIXES)


def is_shared(path: str) -> bool:
    if path in SHARED_FILES:
        return True
    return any(path.startswith(prefix) for prefix in SHARED_PREFIXES)


def relevant_release(release: dict[str, Any] | None) -> dict[str, Any]:
    if not release:
        return {}
    data = {}
    for field in RELEASE_FIELDS:
        value = release.get(field)
        if isinstance(value, list):
            data[field] = [str(item).strip() for item in value]
        elif value is None:
            data[field] = None
        else:
            data[field] = value
    return data


def release_definition(release: dict[str, Any] | None) -> dict[str, Any]:
    """The release content, so that only flipping must is not a change."""
    data = relevant_release(release)
    data.pop("must", None)
    return data


def releases_for_patch_names(
    patch_names: set[str],
    must: list[str],
    mapping: dict[str, dict[str, Any]],
) -> set[str]:
    selected: set[str] = set()
    if not patch_names:
        return selected
    for release in must:
        if chain_patches(release, mapping) & patch_names:
            selected.add(release)
    return selected


def releases_for_chain_member(
    changed_names: set[str],
    must: list[str],
    mapping: dict[str, dict[str, Any]],
) -> set[str]:
    selected: set[str] = set()
    for release in must:
        if set(chain_names(release, mapping)) & changed_names:
            selected.add(release)
    return selected


def parse_selector(selector: str, must: list[str], publishable: list[str]) -> list[str]:
    """Resolve selector tokens to releases.

    all and minor versions stay within the must set. An exact name or a patch
    version also reaches must: false releases, such as special versions.
    """
    tokens = [token for token in re.split(r"[\s,]+", selector.strip()) if token]
    if not tokens:
        return []
    if any(token.lower() == "all" for token in tokens):
        return list(must)

    selected: list[str] = []
    unknown: list[str] = []
    by_name = {name.lower(): name for name in publishable}

    for token in tokens:
        raw = token.strip()
        lower = raw.lower()
        if lower in by_name:
            name = by_name[lower]
            if name not in selected:
                selected.append(name)
            continue

        match = VERSION_TOKEN.match(raw)
        if not match:
            unknown.append(raw)
            continue

        major, minor, patch = match.group(1), match.group(2), match.group(3)
        if patch and "-lts." in lower:
            unknown.append(raw)
            continue

        if patch:
            prefix = f"v{major}.{minor}.{patch}-lts."
            hits = [name for name in publishable if name.lower().startswith(prefix)]
        else:
            prefix = f"v{major}.{minor}."
            hits = [name for name in must if name.lower().startswith(prefix)]

        if not hits:
            unknown.append(raw)
            continue
        for name in hits:
            if name not in selected:
                selected.append(name)

    if unknown:
        raise SystemExit(
            "unknown release selector: "
            + ", ".join(unknown)
            + "; use a release name, a patch version like 1.28.15, "
            "a minor with a must release like 1.28, or all"
        )
    return selected


def git_changed_files(base_sha: str, head_sha: str) -> list[str]:
    if not base_sha or set(base_sha) == {"0"}:
        return ["*"]
    # Two-dot diff compares the two trees directly, so a shallow fetch of
    # the base and head commits is enough. Three-dot diff would need history.
    result = subprocess.run(
        ["git", "diff", "--name-only", base_sha, head_sha],
        check=True,
        capture_output=True,
        text=True,
    )
    return [line.strip() for line in result.stdout.splitlines() if line.strip()]


def git_show_file(sha: str, path: str) -> str | None:
    result = subprocess.run(
        ["git", "show", f"{sha}:{path}"],
        check=False,
        capture_output=True,
        text=True,
    )
    if result.returncode != 0:
        return None
    return result.stdout


def read_changed_files(args: argparse.Namespace) -> list[str]:
    files: list[str] = []
    if args.changed_files_file:
        files.extend(
            line.strip()
            for line in Path(args.changed_files_file).read_text().splitlines()
            if line.strip()
        )
    if args.changed_file:
        files.extend(args.changed_file)
    if not files and args.base_sha and args.head_sha:
        files.extend(git_changed_files(args.base_sha, args.head_sha))
    return [normalize_path(path) for path in files]


def select_from_files(
    files: list[str],
    cfg: dict[str, Any],
    base_cfg: dict[str, Any] | None,
) -> tuple[list[str], str, bool]:
    must = must_releases(cfg)
    publishable = publishable_releases(cfg)
    mapping = release_map(cfg)
    patches = patch_map(cfg)
    selected: set[str] = set()
    reasons: list[str] = []
    unknown: list[str] = []
    shared = False

    if "*" in files:
        return must, "changed files unavailable; selecting all must releases", True

    file_to_patches: dict[str, set[str]] = {}
    for patch_name, patch_files in patches.items():
        for patch_file in patch_files:
            file_to_patches.setdefault(normalize_path(patch_file), set()).add(patch_name)

    base_mapping = release_map(base_cfg) if base_cfg else {}
    base_patches = patch_map(base_cfg) if base_cfg else {}
    base_must = must_releases(base_cfg) if base_cfg else []

    for path in files:
        if is_shared(path):
            shared = True
            reasons.append(f"shared path changed: {path}")
            continue
        if is_doc(path):
            continue
        if path == "releases.yml":
            if base_cfg is None:
                shared = True
                reasons.append("releases.yml changed without a base config")
                continue
            if (cfg.get("base") or "") != (base_cfg.get("base") or ""):
                shared = True
                reasons.append("releases.yml base repository changed")
                continue

            changed_release_names: set[str] = set()
            all_names = set(mapping) | set(base_mapping)
            for name in all_names:
                if relevant_release(mapping.get(name)) != relevant_release(base_mapping.get(name)):
                    changed_release_names.add(name)
            selected.update(releases_for_chain_member(changed_release_names, must, mapping))

            on_demand = [name for name in publishable if name not in must]
            changed_on_demand = {
                name
                for name in on_demand
                if release_definition(mapping.get(name)) != release_definition(base_mapping.get(name))
            }
            selected.update(changed_on_demand)
            # Base-only edits do not select must: false releases, so a bulk
            # bump of ended lines does not start their full test matrix.
            untested = releases_for_chain_member(
                changed_release_names - set(on_demand), on_demand, mapping
            ) - changed_on_demand
            if untested:
                reasons.append(
                    "not tested by default (must: false), use /test <release>: "
                    + ", ".join(name for name in on_demand if name in untested)
                )

            # A release that is no longer must should still be noticed if it used to be tested.
            removed_must = [name for name in base_must if name not in must]
            if removed_must:
                reasons.append("must releases removed: " + ", ".join(removed_must))

            changed_patch_names: set[str] = set()
            all_patch_names = set(patches) | set(base_patches)
            for name in all_patch_names:
                if patches.get(name) != base_patches.get(name):
                    changed_patch_names.add(name)
            selected.update(releases_for_patch_names(changed_patch_names, must, mapping))
            if changed_release_names or changed_patch_names:
                reasons.append("releases.yml entries changed")
            continue
        if path.startswith("patches/"):
            patch_names = set(file_to_patches.get(path, set()))
            if base_cfg:
                for patch_name, patch_files in base_patches.items():
                    if path in {normalize_path(item) for item in patch_files}:
                        patch_names.add(patch_name)
            hits = releases_for_patch_names(patch_names, must, mapping)
            if hits:
                selected.update(hits)
                reasons.append(f"patch changed: {path}")
            else:
                unknown.append(path)
            continue
        unknown.append(path)

    if shared:
        selected.update(must)

    ordered = [name for name in publishable if name in selected]
    if shared:
        return ordered, "; ".join(reasons) or "shared files changed", True
    if ordered:
        reason = "; ".join(reasons) or "matched changed releases"
        if unknown:
            reason += "; ignored unmatched files: " + ", ".join(unknown)
        return ordered, reason, False

    if unknown:
        return [], "unable to map changed files to releases: " + ", ".join(unknown), False
    return [], "; ".join(reasons) or "documentation-only change", False


def emit(result: dict[str, Any]) -> None:
    print(json.dumps(result, indent=2, sort_keys=True))
    output_path = os.environ.get("GITHUB_OUTPUT")
    if not output_path:
        return
    releases_json = json.dumps(result["releases"])
    with open(output_path, "a", encoding="utf-8") as fh:
        fh.write(f"releases={releases_json}\n")
        fh.write(f"run_format={'true' if result['run_format'] else 'false'}\n")
        fh.write(f"run_patch={'true' if result['run_patch'] else 'false'}\n")
        fh.write(f"run_tests={'true' if result['run_tests'] else 'false'}\n")
        fh.write(f"checkout_ref={result['checkout_ref']}\n")
        fh.write(f"reason={result['reason']}\n")


def build_result(
    releases: list[str],
    reason: str,
    checkout_ref: str,
    run_format: bool,
    run_patch: bool,
    run_tests: bool,
) -> dict[str, Any]:
    return {
        "releases": releases,
        "reason": reason,
        "checkout_ref": checkout_ref,
        "run_format": run_format,
        "run_patch": run_patch,
        "run_tests": run_tests,
    }


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--event", required=True)
    parser.add_argument("--releases-yml", default="releases.yml")
    parser.add_argument("--base-releases-yml")
    parser.add_argument("--changed-files-file")
    parser.add_argument("--changed-file", action="append", default=[])
    parser.add_argument("--base-sha", default="")
    parser.add_argument("--head-sha", default="")
    parser.add_argument("--selector", default="")
    parser.add_argument("--comment-body", default="")
    parser.add_argument("--tag", default="")
    parser.add_argument("--dispatch-release", default="")
    parser.add_argument("--checkout-ref", default="")
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    cfg = load_config(Path(args.releases_yml))
    must = must_releases(cfg)
    publishable = publishable_releases(cfg)
    checkout_ref = args.checkout_ref or args.head_sha or os.environ.get("GITHUB_SHA", "")
    event = args.event

    if event == "issue_comment":
        body = (args.comment_body or "").strip()
        if not re.match(r"^/test(\s|$)", body):
            emit(
                build_result(
                    [],
                    "comment is not a /test request",
                    checkout_ref,
                    False,
                    False,
                    False,
                )
            )
            return 0
        selector = re.sub(r"^/test\s*", "", body).strip()
        if selector:
            releases = parse_selector(selector, must, publishable)
            emit(
                build_result(
                    releases,
                    f"/test selector: {selector}",
                    checkout_ref,
                    True,
                    bool(releases),
                    bool(releases),
                )
            )
            return 0
        # Bare /test falls through to changed-file selection.

    if event == "schedule":
        emit(build_result(must, "scheduled full verify", checkout_ref, True, True, True))
        return 0

    if event == "workflow_dispatch":
        selector = (args.dispatch_release or args.selector or "all").strip() or "all"
        releases = parse_selector(selector, must, publishable)
        emit(
            build_result(
                releases,
                f"workflow_dispatch selector: {selector}",
                checkout_ref,
                True,
                bool(releases),
                bool(releases),
            )
        )
        return 0

    if event == "push" and args.tag:
        tag = args.tag.strip()
        if tag not in publishable:
            raise SystemExit(
                f"tag {tag} is not a release in {args.releases_yml}"
            )
        emit(build_result([tag], f"release tag {tag}", checkout_ref, True, True, True))
        return 0

    selector = (args.selector or "").strip()
    if selector:
        releases = parse_selector(selector, must, publishable)
        emit(
            build_result(
                releases,
                f"explicit selector: {selector}",
                checkout_ref,
                True,
                bool(releases),
                bool(releases),
            )
        )
        return 0

    files = read_changed_files(args)
    base_cfg = None
    if args.base_releases_yml:
        base_cfg = load_config(Path(args.base_releases_yml))
    elif args.base_sha and "releases.yml" in files:
        raw = git_show_file(args.base_sha, "releases.yml")
        if raw is not None:
            base_cfg = yaml.safe_load(raw) or {}

    releases, reason, _shared = select_from_files(files, cfg, base_cfg)
    emit(
        build_result(
            releases,
            reason,
            checkout_ref,
            True,
            bool(releases),
            bool(releases),
        )
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
