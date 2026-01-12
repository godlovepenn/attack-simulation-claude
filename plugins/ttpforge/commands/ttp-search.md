---
description: Search TTP repositories for techniques, tactics, or keywords
argument-hint: <query> [--repo <name>] [--tactic TA####] [--technique T####] [--platform <os>]
allowed-tools: [Bash, Read]
---

# TTP Search

Query: $ARGUMENTS

## Pre-flight Check

!`which ttpforge 2>/dev/null || echo "ttpforge not found"`

## Available Repositories

!`ttpforge list repos 2>&1`

## Instructions

Parse the query arguments and execute the appropriate search:

### Flag-Based Search

Build and execute the `ttpforge enum ttps` command with applicable flags:

| Flag | TTPForge Option |
|------|-----------------|
| `--tactic TA0003` | `--tactic TA0003` |
| `--technique T1053` | `--technique T1053` |
| `--platform linux` | `--platform linux` |
| `--repo forgearmory` | `--repo forgearmory` |

**Execute the search command using Bash tool:**

```bash
ttpforge enum ttps [flags] --verbose 2>&1
```

### Keyword Search (no flags)

If only a keyword is provided without flags, search TTP names:

```bash
ttpforge enum ttps --verbose 2>&1 | grep -i "<keyword>"
```

### Combined Filters

Multiple flags combine with AND logic:
```bash
ttpforge enum ttps --tactic TA0003 --platform linux --verbose 2>&1
```

## IMPORTANT

You MUST execute the search using the Bash tool based on the parsed arguments.
Do not just display instructions - actually run the search and show results.

## Available Filters

| Filter | Description | Example Values |
|--------|-------------|----------------|
| `--platform` | Operating system | `linux`, `darwin`, `windows`, `any` |
| `--repo` | Specific repository | `forgearmory`, `examples` |
| `--tactic` | MITRE ATT&CK tactic | `TA0003` (Persistence), `TA0006` (Credential Access) |
| `--technique` | MITRE ATT&CK technique | `T1053` (Scheduled Task), `T1555` (Credentials) |

## Usage Examples

```
/ttp-search cron                              # Keyword search
/ttp-search --tactic TA0003                   # All Persistence TTPs
/ttp-search --technique T1053                 # Scheduled Task TTPs
/ttp-search --platform linux                  # Linux-only TTPs
/ttp-search --tactic TA0003 --platform linux  # Combined filters
/ttp-search --repo forgearmory                # Specific repo only
```
