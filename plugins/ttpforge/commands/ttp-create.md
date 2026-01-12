---
description: Full pipeline - ideate, automate, and document a TTP from a goal
argument-hint: <goal> [--interactive] [--auto] [--no-utils] [--no-readme] [--repo <name>]
allowed-tools: [Task, Bash, Read, Write, Edit, Glob, Grep]
---

# TTP Create (Full Pipeline)

Goal: $ARGUMENTS

## Instructions

This command runs the full TTP creation pipeline:
1. **Ideation**: Design attack procedure (outputs .md)
2. **Automation**: Convert to TTPForge YAML (outputs .yaml)
3. **Documentation**: Generate README.md

### Modes

- `--interactive`: Pause for approval after each phase (default)
- `--auto`: Run end-to-end without pauses

### Flags

- `--no-utils`: Skip utility sub-TTP suggestions
- `--no-readme`: Skip README generation
- `--repo <name>`: Save to specific repository

## Workflow

### Phase 1: Ideation
Use the ideation agent to design the attack procedure.
Output: `ttp-ideate-<shortname>-<date>.md`

If `--interactive`: Show design and ask for approval before continuing.

### Phase 2: Automation
Use the automation agent to convert the design to YAML.
Output: `<name>.yaml`

If `--interactive`: Show YAML and ask for approval before continuing.

### Phase 3: Documentation
Use the doc-generator agent to create README.md.
Output: `README.md`

## Failure Handling

If a phase fails:

| Phase | Failure Behavior | Recovery |
|-------|------------------|----------|
| **Phase 1 (Ideation)** | No files created | Retry with refined goal |
| **Phase 2 (Automation)** | Ideation .md preserved | Fix issues, run `/ttp-automate @<ideation-file>.md` |
| **Phase 3 (Documentation)** | YAML preserved | Re-run doc-generator or write README manually |

In `--interactive` mode, you can abort at any checkpoint without losing prior phase outputs.

## Pre-flight Check

!`which ttpforge 2>/dev/null || echo "WARNING: ttpforge binary not found in PATH"`

## Available Repositories

!`ttpforge list repos 2>/dev/null || echo "Note: No TTP repositories configured. Run 'ttpforge init' first."`
