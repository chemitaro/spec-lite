# spec-lite

`spec-lite` is a portable specification workflow kit for requirement/design/plan/report driven development.

## What gets installed

Running `install.sh` installs:

- `spec-lite/` runtime assets:
  - `spec-lite/templates/`
  - `spec-lite/docs/spec-lite-guide.md`
  - `spec-lite/scripts/spec-lite-close.sh`
  - `spec-lite/spec-lite.version`
  - `spec-lite/current/` (initialized from templates)
  - `spec-lite/completed/`
- GitHub Actions workflow:
  - `.github/workflows/spec-lite-close.yml`
- Codex skill:
  - `.codex/skills/spec-driven-tdd-workflow/SKILL.md`

## Installation

You can keep the source `spec-lite/` kit anywhere on your local machine.
The installer always reads assets from its own location.

If `target_path` is omitted, install target is your current working directory.

```bash
cd /path/to/target-project
bash /path/to/spec-lite/install.sh
```

If `target_path` is provided, install target is that path:

```bash
bash /path/to/spec-lite/install.sh /path/to/target-project
```

Optional overwrite mode (`--force`):

```bash
bash /path/to/spec-lite/install.sh --force
bash /path/to/spec-lite/install.sh --force /path/to/target-project
```

Default behavior is safe-by-default:

- Existing files are not overwritten silently.
- Existing files are skipped unless `--force` is specified.
- Installer fails for invalid target paths (missing path, file path, or unsafe self-install path).

## What is not auto-modified

The installer does not edit:

- `AGENTS.md`
- `CLAUDE.md`
- your existing `Makefile`

Use the snippets below to integrate manually.

## AGENTS.md snippet example

```md
## Spec workflow
- Use `spec-lite/current/requirement.md`, `spec-lite/current/design.md`, `spec-lite/current/plan.md`, and `spec-lite/current/report.md` as the source of truth for active work.
- Follow `spec-lite/docs/spec-lite-guide.md` for process and quality gates.
```

## CLAUDE.md snippet example

```md
## spec-lite workflow
1. Clarify requirements in `spec-lite/current/requirement.md`.
2. Capture implementation design in `spec-lite/current/design.md`.
3. Break work into TDD steps in `spec-lite/current/plan.md`.
4. Record commands/results/decisions in `spec-lite/current/report.md`.
```

## Optional Makefile integration snippet

```makefile
.PHONY: spec-lite-close
spec-lite-close:
	@./spec-lite/scripts/spec-lite-close.sh
```

## Notes

- This kit intentionally excludes project-specific history, current work logs, and master/ADR documents.
- If your project uses branch protection, review `.github/workflows/spec-lite-close.yml` before enabling auto-commit behavior.
