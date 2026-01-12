---
description: Design attack scenarios from natural language goals (outputs .md file)
argument-hint: <attack-objective>
allowed-tools: [Task, Bash, Read, Write, Edit, Glob, Grep]
---

# TTP Ideation

Attack objective: $ARGUMENTS

## Instructions

Use the ideation agent to design a comprehensive attack procedure based on the provided objective.

The output should be a markdown file following the "Attack Design Output Format":
- File name: `ttp-ideate-<auto-shortname>-<date>.md`
- Example: `ttp-ideate-windows-registry-persistence-2026-01-11.md`

After completing the design, present the user with options:
1. Automate this to YAML (run /ttp-automate on the design)
2. Save and exit
3. Refine further

## Pre-flight Check

!`which ttpforge 2>/dev/null || echo "WARNING: ttpforge binary not found in PATH"`

## Available Repositories

!`ttpforge list repos 2>/dev/null || echo "Note: No TTP repositories configured. Run 'ttpforge init' first."`
