# Publish & Install Guide: B4XDaisyUIKit-Skills

`dist/` is the canonical, self-contained Claude Code plugin package. Publish the contents of this directory to the GitHub repository.

## Package contents

| Component | Role |
|---|---|
| `.claude-plugin/marketplace.json` | Marketplace discovery metadata. |
| `.claude-plugin/plugin.json` and `plugin.json` | Plugin metadata. Skills are discovered from `skills/<name>/SKILL.md`. |
| `skills/` | The nine production skills and their runtime references. |
| `docs/`, `ENGINEERING-CONSTITUTION.md`, `CONSTRAINTS.md` | Runtime documentation and quality constraints. |
| `README.md`, `LICENSE` | Repository documentation and license. |

## Install

```bash
claude plugin marketplace add https://github.com/Mashiane/B4XDaisyUIKit-Skills
claude plugin install b4xdaisyuikit-skills
```

## Release checklist

- [ ] JSON parses: `.claude-plugin/marketplace.json`, `.claude-plugin/plugin.json`, `plugin.json`, and `skills-registry.json`.
- [ ] `plugin.json` and marketplace plugin version match the release version.
- [ ] All nine production `SKILL.md` files have valid frontmatter.
- [ ] `skills/` contains no development-only files or generated artifacts.
- [ ] README inventory, version, changelog, and related links describe this package.
