---
description: Convert commands/scripts to TTPForge YAML format (outputs .yaml + README.md)
argument-hint: <commands or @file.md> [--no-utils] [--no-readme] [--repo <name>]
allowed-tools: [Task, Bash, Read, Write, Edit, Glob, Grep]
---

# TTP Automation

Input: $ARGUMENTS

## Instructions

Use the automation agent to convert the provided commands or ideation file to TTPForge YAML format.

### Input Types
1. Raw commands (bash, PowerShell, etc.)
2. Reference to an ideation .md file using `@filename.md`
3. Script content

### Output
- TTPForge YAML file (validated automatically via hook)
- README.md for the TTP (unless --no-readme specified)

### Flags
- `--no-utils`: Skip utility sub-TTP suggestions
- `--no-readme`: Skip README generation
- `--repo <name>`: Save to specific repository

### Input Escaping

When passing commands with special characters:

| Method | Example |
|--------|---------|
| Quote the input | `/ttp-automate "echo 'hello' \| grep h"` |
| Use @file reference | `/ttp-automate @commands.txt` |
| Multi-line (paste directly) | Claude will prompt for input |

**Characters requiring attention:**
- Quotes: `"` and `'` - nest carefully or use @file
- Pipes: `|` - escape as `\|` or use @file
- Variables: `$VAR` - will be shell-interpreted unless quoted
- Semicolons: `;` - separates commands, quote if literal

**Recommendation:** For complex commands, save to a file and use `@filename`.

## Pre-flight Check

!`which ttpforge 2>/dev/null || echo "WARNING: ttpforge binary not found in PATH"`

## Available Repositories

!`ttpforge list repos 2>/dev/null || echo "Note: No TTP repositories configured. Run 'ttpforge init' first."`

## Workflow

1. Parse input commands or read ideation file
2. Use `ttpforge create ttp <path>` to scaffold
3. Fill in the scaffold with converted content
4. PostToolUse hook validates automatically
5. Generate README.md (unless --no-readme)
