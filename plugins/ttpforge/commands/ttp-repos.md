---
description: List, add, or manage TTP repositories
argument-hint: [list | add <name> <url> | remove <name>]
allowed-tools: [Bash]
---

# TTP Repository Management

Action: $ARGUMENTS

## Pre-flight Check

!`which ttpforge 2>/dev/null || echo "WARNING: ttpforge binary not found in PATH"`

## Current Repositories

!`ttpforge list repos 2>/dev/null || echo "Note: No TTP repositories configured. Run 'ttpforge init' first."`

## Available Actions

### List Repositories (default)
```
/ttp-repos
/ttp-repos list
```

### Add Repository
```
/ttp-repos add mycompany https://github.com/company/ttps
```
Runs: `ttpforge install repo --name <name> <url>`

### Remove Repository
```
/ttp-repos remove mycompany
```
Runs: `ttpforge remove repo <name>`

## Notes

- Repositories are stored in `~/.ttpforge/repos/`
- The `forgearmory` and `examples` repos are installed by default via `ttpforge init`
- Custom repositories must follow TTPForge directory structure (see below)

## Repository Structure Discovery

When saving TTPs to a repository, the structure is discovered as follows:

### Step 1: Read README.md

Check the repo's root `README.md` for a "Repository Structure" section that defines where TTPs are stored.

### Step 2: Scan to Confirm

After reading README, scan the directory to confirm paths exist (ignoring directories starting with `.`).

### Step 3: Fallback

If README doesn't specify structure, look for standard directories:
- `ttps/` - Main TTP directory
- `ttps/chains/` - Multi-phase attack chains
- `ttps/utils/` - Utility sub-TTPs

## Expected Directory Structure

The canonical TTPForge repository structure (based on ForgeArmory):

```
my-ttp-repo/
├── ttpforge-repo-config.yaml    # Required: TTPForge repo manifest
├── README.md                     # Should document structure
├── ttps/
│   ├── persistence/             # TTPs organized by MITRE tactic
│   │   └── cron-backdoor/
│   │       ├── ttp.yaml         # TTP definition (required)
│   │       ├── README.md        # Documentation
│   │       └── [helper files]
│   ├── credential-access/
│   │   └── dump-lsass/
│   │       └── ttp.yaml
│   ├── utils/                   # Utility sub-TTPs
│   │   └── validate-aws-env/
│   │       └── ttp.yaml
│   └── chains/                  # Multi-tactic attack chains
│       └── apt-simulation/
│           └── ttp.yaml
```

### Required Files

| File | Purpose |
|------|---------|
| `ttpforge-repo-config.yaml` | Tells TTPForge which directories contain TTPs |
| `ttps/<tactic>/<name>/ttp.yaml` | TTP definition file |

### ttpforge-repo-config.yaml Example

```yaml
---
ttp_search_paths:
  - ttps
```

### MITRE Tactic Directory Names

| Tactic | Directory |
|--------|-----------|
| TA0001 Initial Access | `initial-access/` |
| TA0002 Execution | `execution/` |
| TA0003 Persistence | `persistence/` |
| TA0004 Privilege Escalation | `privilege-escalation/` |
| TA0005 Defense Evasion | `defense-evasion/` |
| TA0006 Credential Access | `credential-access/` |
| TA0007 Discovery | `discovery/` |
| TA0008 Lateral Movement | `lateral-movement/` |
| TA0009 Collection | `collection/` |
| TA0010 Exfiltration | `exfiltration/` |
| TA0011 Command and Control | `command-and-control/` |
| TA0040 Impact | `impact/` |

## Creating a Custom Repository

1. Create a Git repository
2. Add `ttpforge-repo-config.yaml` at the root
3. Create `ttps/` directory with tactic subdirectories
4. Add TTPs following the structure above
5. Install with: `ttpforge install repo --name <name> <url>`

See [TTPForge documentation](https://github.com/facebookincubator/TTPForge) for complete reference.
