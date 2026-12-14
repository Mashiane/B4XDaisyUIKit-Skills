#!/usr/bin/env python3
"""Validate a B4XDaisyUIKit visual-evidence receipt.

Checks integrity and declared coverage only. It does not judge aesthetics, execute the
B4A app, or prove that anyone inspected the screenshots.

Exit codes:
  0 = valid and every required check passed
  1 = valid but blocked or failing checks remain
  2 = bad arguments or unreadable receipt
  3 = integrity failure (missing artifact, stale hash, malformed receipt)
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import sys

SCHEMA = "sithaso.visual-evidence.v1"
EXIT_OK = 0
EXIT_BLOCKED = 1
EXIT_ARGS = 2
EXIT_INTEGRITY = 3
VALID_STATUS = ("pass", "fail", "blocked")


def sha256_file(path: str) -> str:
    digest = hashlib.sha256()
    with open(path, "rb") as handle:
        for chunk in iter(lambda: handle.read(65536), b""):
            digest.update(chunk)
    return digest.hexdigest()


class Report:
    def __init__(self) -> None:
        self.errors: list[str] = []
        self.blocked: list[str] = []

    def error(self, message: str) -> None:
        self.errors.append(message)

    def block(self, message: str) -> None:
        self.blocked.append(message)


def resolve(base: str, path: str) -> str:
    return path if os.path.isabs(path) else os.path.normpath(os.path.join(base, path))


def check_hashed_file(entry, base: str, report: Report, where: str, require_kind: bool):
    if not isinstance(entry, dict):
        report.error(f"{where}: entry is not an object")
        return None
    path = entry.get("path")
    if not path:
        report.error(f"{where}: missing path")
        return None
    if require_kind:
        kind = entry.get("kind")
        if kind not in ("image", "video"):
            report.error(f"{where}: artifact kind must be image|video")
            return None
    expected = (entry.get("sha256") or "").lower()
    if len(expected) != 64:
        report.error(f"{where}: sha256 must be 64 hex characters ({path})")
        return None
    full = resolve(base, path)
    if not os.path.isfile(full):
        report.error(f"{where}: file not found: {path}")
        return None
    actual = sha256_file(full)
    if actual != expected:
        report.error(f"{where}: stale sha256 for {path} (receipt {expected[:12]}..., actual {actual[:12]}...)")
        return None
    return entry


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description="Validate a B4XDaisyUIKit visual-evidence receipt.")
    parser.add_argument("receipt", help="path to visual-evidence.json")
    args = parser.parse_args(argv)

    try:
        with open(args.receipt, "r", encoding="utf-8-sig") as handle:
            data = json.load(handle)
    except Exception as exc:  # noqa: BLE001
        print(f"ERROR: cannot read receipt: {exc}")
        return EXIT_ARGS

    base = os.path.dirname(os.path.abspath(args.receipt))
    report = Report()

    if not isinstance(data, dict):
        print("ERROR: receipt root must be a JSON object")
        return EXIT_INTEGRITY

    if data.get("schemaVersion") != SCHEMA:
        report.error(f"schemaVersion must be {SCHEMA}")
    if not (data.get("scope") or "").strip():
        report.error("scope is empty")
    if data.get("platform") not in ("android", "web", "ios"):
        report.error("platform must be android, web, or ios")

    sources = data.get("sources")
    if not isinstance(sources, list) or not sources:
        report.error("sources must be a non-empty list")
    else:
        for index, source in enumerate(sources):
            check_hashed_file(source, base, report, f"sources[{index}]", False)

    comparison = data.get("comparison")
    if comparison not in ("existing-system", "target"):
        report.error("comparison must be existing-system or target")
    elif comparison == "target":
        check_hashed_file(data.get("target"), base, report, "target", False)

    required = data.get("requiredChecks")
    required_ids: list[str] = []
    if not isinstance(required, list) or not required:
        report.error("requiredChecks must be a non-empty list")
    else:
        for index, item in enumerate(required):
            if not isinstance(item, dict) or not item.get("id"):
                report.error(f"requiredChecks[{index}]: missing id")
                continue
            required_ids.append(item["id"])

    checks = data.get("checks")
    status_by_id: dict[str, str] = {}
    if not isinstance(checks, list) or not checks:
        report.error("checks must be a non-empty list")
    else:
        for index, check in enumerate(checks):
            where = f"checks[{index}]"
            if not isinstance(check, dict):
                report.error(f"{where}: entry is not an object")
                continue
            check_id = check.get("id")
            if not check_id:
                report.error(f"{where}: missing id")
                continue
            if check_id in status_by_id:
                report.error(f"{where}: duplicate check id {check_id}")
            status = check.get("status")
            if status not in VALID_STATUS:
                report.error(f"{where}: status must be pass|fail|blocked")
                continue
            status_by_id[check_id] = status

            if not (check.get("state") or "").strip():
                report.error(f"{where}: state is empty")
            if check.get("observed") is not None and not isinstance(check.get("observed"), str):
                report.error(f"{where}: observed must be a string")

            artifacts = check.get("artifacts")
            if not isinstance(artifacts, list):
                report.error(f"{where}: artifacts must be a list")
                artifacts = []
            for art_index, artifact in enumerate(artifacts):
                check_hashed_file(artifact, base, report, f"{where}.artifacts[{art_index}]", True)

            kind = check.get("kind")
            steps = check.get("steps")
            if kind == "motion":
                if not steps:
                    report.error(f"{where}: motion check needs steps")
                if not any(isinstance(a, dict) and a.get("kind") == "video" for a in artifacts):
                    report.error(f"{where}: motion check needs a video artifact; a still cannot prove motion")
            if kind == "interaction":
                if not steps:
                    report.error(f"{where}: interaction check needs steps")
                if not any(isinstance(a, dict) and a.get("kind") == "image" for a in artifacts):
                    report.error(f"{where}: interaction check needs an image artifact")

            if status == "pass":
                environment = check.get("environment")
                if not isinstance(environment, dict):
                    report.error(f"{where}: a passing check needs an environment object")
                else:
                    for dim in ("width", "height"):
                        value = environment.get(dim)
                        if not isinstance(value, int) or value <= 0:
                            report.error(f"{where}: environment.{dim} must be a positive integer")
                if not artifacts:
                    report.error(f"{where}: a passing check needs at least one artifact")
            else:
                report.block(f"{check_id}: {status}")

    for required_id in required_ids:
        if required_id not in status_by_id:
            report.error(f"required check not recorded: {required_id}")

    unresolved = data.get("unresolved")
    unresolved_ids: set[str] = set()
    if not isinstance(unresolved, list):
        report.error("unresolved must be a list")
    else:
        for index, item in enumerate(unresolved):
            if not isinstance(item, dict) or not item.get("id"):
                report.error(f"unresolved[{index}]: missing id")
                continue
            unresolved_ids.add(item["id"])
            if not (item.get("reason") or "").strip():
                report.error(f"unresolved[{index}]: missing reason")
        for check_id, status in status_by_id.items():
            if status != "pass" and check_id not in unresolved_ids:
                report.error(f"non-passing check not listed in unresolved: {check_id}")
        for check_id in sorted(unresolved_ids):
            if check_id not in status_by_id:
                report.error(f"unresolved references unknown check: {check_id}")

    if report.errors:
        for message in report.errors:
            print(f"[FAIL] {message}")
        print("")
        print(f"RESULT: INTEGRITY FAIL ({len(report.errors)} error(s))")
        return EXIT_INTEGRITY

    if report.blocked:
        for message in report.blocked:
            print(f"[BLOCKED] {message}")
        print("")
        print(f"RESULT: BLOCKED ({len(report.blocked)} check(s) not passing)")
        return EXIT_BLOCKED

    print(f"RESULT: PASS ({len(required_ids)} required check(s) verified)")
    return EXIT_OK


if __name__ == "__main__":
    sys.exit(main())
