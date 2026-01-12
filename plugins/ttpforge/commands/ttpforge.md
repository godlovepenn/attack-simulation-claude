---
description: TTPForge plugin - automate TTP creation, validation, and management
argument-hint: [command]
allowed-tools: [Task, Bash, Read, Write, Edit, Glob, Grep]
---

# TTPForge Plugin Menu

When invoked without arguments, present this interactive menu:

```
TTPForge Plugin Menu:

1) ideate    - Design attack scenarios (outputs .md file)
2) automate  - Convert commands to TTP (outputs .yaml + README.md)
3) create    - Full pipeline: ideate -> automate -> doc
4) chain     - Multi-phase attack campaigns
5) convert   - Framework conversion (Atomic RT -> TTPForge)
6) search    - Search TTP repositories
7) repos     - Manage TTP repositories

Enter a number or command name:
```

If `$ARGUMENTS` is provided, route to the appropriate command:

- `ideate` or `1` -> Run /ttp-ideate workflow
- `automate` or `2` -> Run /ttp-automate workflow
- `create` or `3` -> Run /ttp-create workflow
- `chain` or `4` -> Run /ttp-chain workflow
- `convert` or `5` -> Run /ttp-convert workflow
- `search` or `6` -> Run /ttp-search workflow
- `repos` or `7` -> Run /ttp-repos workflow

## Invalid Input Handling

If input doesn't match options 1-7 or a valid command name:
- Show error: "Invalid selection '[input]'. Please enter 1-7 or a command name (ideate, automate, create, chain, convert, search, repos)."
- Re-display the menu

## Pre-flight Check

!`which ttpforge 2>/dev/null || echo "WARNING: ttpforge binary not found in PATH"`

## Available Repositories

!`ttpforge list repos 2>/dev/null || echo "No repositories configured. Run 'ttpforge init' first."`
