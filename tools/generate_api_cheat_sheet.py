#!/usr/bin/env python3
"""Generate skills/b4xdaisyuikit/references/api-cheat-sheet.md from Android JSON corpora.

Reads component-api.json, component-events.json, and component-properties.json so the
cheat sheet stays synchronized with the extracted B4XDaisyUIKit library declarations.
"""

from __future__ import annotations

import json
import os
import re
from datetime import datetime, timezone

HERE = os.path.dirname(os.path.abspath(__file__))
REPO_ROOT = os.path.dirname(HERE)
REFS_DIR = os.path.join(REPO_ROOT, "skills", "b4xdaisyuikit", "references")
OUT_PATH = os.path.join(REFS_DIR, "api-cheat-sheet.md")


def load_json(name: str) -> dict:
    with open(os.path.join(REFS_DIR, name), "r", encoding="utf-8-sig") as handle:
        return json.load(handle)


def anchor_slug(name: str) -> str:
    slug = re.sub(r"[^a-z0-9\s-]", "", name.lower())
    return re.sub(r"\s+", "-", slug.strip())


def clean_cell(value: object) -> str:
    text = str(value or "").replace("\r", " ").replace("\n", " ").replace("|", "\\|").strip()
    return text if text else "-"


def main() -> int:
    api_doc = load_json("component-api.json")
    events_doc = load_json("component-events.json")
    props_doc = load_json("component-properties.json")

    api_map = api_doc.get("components", {})
    events_map = events_doc.get("components", {})
    props_map = props_doc.get("components", {})

    modules = sorted(set(api_map.keys()) | set(events_map.keys()) | set(props_map.keys()))
    generated_at = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")

    lines: list[str] = [
        "# SithasoDaisyUIKit B4X Component API Cheat Sheet",
        "",
        "This document lists all available custom views, their event hooks, designer properties, and public methods. Use this reference when building user interfaces dynamically.",
        "",
        f"Auto-generated from `component-api.json`, `component-events.json`, and `component-properties.json` across **{len(modules)} library modules** on {generated_at}. Do not edit by hand — regenerate with `python tools/generate_api_cheat_sheet.py`.",
        "",
        "## Table of Contents",
        "",
    ]

    for mod in modules:
        lines.append(f"- [{mod}](#{anchor_slug(mod)})")
    lines.append("")

    for mod in modules:
        lines.append(f"## {mod}")
        lines.append("")

        mod_events = events_map.get(mod, [])
        lines.append("### Events")
        lines.append("")
        if mod_events:
            for ev in mod_events:
                lines.append(f"- `{clean_cell(ev.get('signature', ''))}`")
        else:
            lines.append("_None declared._")
        lines.append("")

        mod_props = props_map.get(mod, {})
        designer_props = mod_props.get("designer", []) if isinstance(mod_props, dict) else []
        lines.append("### Designer Properties")
        lines.append("")
        if designer_props:
            lines.append("| Property | Type | Default | Description |")
            lines.append("|---|---|---|---|")
            for prop in designer_props:
                key = clean_cell(prop.get("key", ""))
                ptype = clean_cell(prop.get("type", ""))
                default = clean_cell(prop.get("default", ""))
                desc = clean_cell(prop.get("description", ""))
                lines.append(f"| `{key}` | `{ptype}` | `{default}` | {desc} |")
        else:
            lines.append("_None declared._")
        lines.append("")

        mod_methods = api_map.get(mod, [])
        lines.append("### Public Methods & Properties")
        lines.append("")
        if mod_methods:
            for item in mod_methods:
                lines.append(f"- `{clean_cell(item.get('signature', ''))}`")
        else:
            lines.append("_None declared._")
        lines.append("")

    with open(OUT_PATH, "w", encoding="utf-8", newline="\n") as handle:
        handle.write("\n".join(lines).rstrip() + "\n")

    print(f"Generated {OUT_PATH} covering {len(modules)} modules ({len(lines)} lines).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
